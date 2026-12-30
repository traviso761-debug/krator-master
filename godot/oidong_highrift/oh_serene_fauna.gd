extends RefCounted
## Peaceful, Mostly Earth-Based Terrestrial Fauna Guild & Trailside Shrine Helper
## Shared Across Oidong, High Rift, and Xanadu (`godot/oidong_highrift/oh_serene_fauna.gd`).
##
## Sculpted multi-part articulated 1K-PBR peaceful wildlife with 3D glossy corneal gaze eyes
## (`roughness <= 0.04` + clearcoat + distinct iris & dark pupil) and calm foraging, wading,
## grazing, head-turning, and tail-swaying motion:
##   1. `red_panda`       : Cloud-Bamboo Red Panda (russet-cinnamon fur, cream cheek masks, 7-ring plush tail)
##   2. `shangri_crane`   : Black-Necked / Red-Crowned Shangri-La Crane (1.48 m pearl & slate wading/meadow crane)
##   3. `golden_takin`    : Golden Cloud-Takin (stocky golden-ochre Himalayan mountain browser with crescent horns)
##   4. `cloud_musk_deer` : Tufted Cloud Musk-Deer (delicate dappled olive-chestnut glade browser with liquid-dark eyes)
##   5. `eared_pheasant`  : Imperial White-Eared Cloud-Pheasant (crimson wattles, white ear-tufts & sweeping plume tail)
## Plus peaceful rigged `KratorCaravanSpawner` herbivores (`yak`, `plateau-kiang`, `mule-deer`,
## `marsh-deer`, `chamois`, `argali`, `plateau-viscacha`, `giant-oasis-terrapin`), Oidong Chortens
## with animated 5-color catenary prayer flags (`ov_shrine.gd`), and `xanadu_oidong_trailside_kit.glb` setpieces.

const OvShrine := preload("res://oidong/ov_shrine.gd")
const FALL_SHADER := preload("res://shaders/water_fall.gdshader")
const PLUNGE_SHADER := preload("res://shaders/water_plunge.gdshader")

const TRAILSIDE_GLBS := [
	"res://data/xanadu/xanadu_oidong_trailside_kit.glb",
	"res://data/xanadu/theodiga_great_prayer_wheel.glb",
]

static var _trail_cache: Dictionary = {}
static var _trail_loaded := false
static var _mist_tex: Texture2D = null

var _mats: Dictionary = {}
var _spawner: KratorCaravanSpawner = null
var _articulated: Array = []
var _rigged_herbivores: Array = []
var _plumes: Array = []
var _clock := 0.0
var species_counts: Dictionary = {}


func clear_all() -> void:
	_articulated.clear()
	_rigged_herbivores.clear()
	_plumes.clear()
	species_counts.clear()
	if _spawner != null and is_instance_valid(_spawner):
		if _spawner.get_parent() != null:
			_spawner.get_parent().remove_child(_spawner)
		_spawner.free()
	_spawner = null


static func ensure_mist_tex() -> Texture2D:
	if _mist_tex != null:
		return _mist_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y: int in range(sz):
		var ny := (float(y) / float(sz - 1)) * 2.0 - 1.0
		for x: int in range(sz):
			var nx := (float(x) / float(sz - 1)) * 2.0 - 1.0
			var r2 := nx * nx + ny * ny
			var env := pow(clampf(1.0 - r2, 0.0, 1.0), 2.35)
			var wisp := 0.62 + 0.24 * sin(nx * 5.3 + ny * 3.7) * cos(ny * 4.9 - nx * 2.8) + 0.14 * sin(nx * 10.7 - ny * 8.1)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, clampf(env * wisp, 0.0, 1.0)))
	_mist_tex = ImageTexture.create_from_image(img)
	return _mist_tex


static var _fallback_grain_alb: Texture2D = null
static var _fallback_grain_nrm: Texture2D = null


static func _ensure_fallback_grain() -> void:
	if _fallback_grain_alb != null:
		return
	var sz := 64
	var ia := Image.create(sz, sz, false, Image.FORMAT_RGB8)
	var inrm := Image.create(sz, sz, false, Image.FORMAT_RGB8)
	for y: int in range(sz):
		for x: int in range(sz):
			var g := 0.84 + 0.12 * sin(float(x) * 0.65 + float(y) * 0.22) + 0.04 * cos(float(x) * 1.9 - float(y) * 1.3)
			var c := clampf(g, 0.68, 1.0)
			ia.set_pixel(x, y, Color(c, c, c))
			var nx := 0.5 + 0.08 * cos(float(x) * 0.65 + float(y) * 0.22)
			var ny := 0.5 + 0.06 * sin(float(y) * 1.3)
			inrm.set_pixel(x, y, Color(nx, ny, 1.0))
	ia.generate_mipmaps()
	inrm.generate_mipmaps()
	_fallback_grain_alb = ImageTexture.create_from_image(ia)
	_fallback_grain_nrm = ImageTexture.create_from_image(inrm)


static func make_pbr(
	folder: String,
	tex_fn: Callable,
	tint: Color,
	rough: float,
	metal: float = 0.0,
	uv_sc: Vector3 = Vector3.ONE,
	triplanar: bool = false
) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	m.metallic_specular = 0.22
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for cand: String in ["/albedo.png", "/albedo.jpg", "/albedo.webp", "/color.jpg", "/color.png"]:
		if FileAccess.file_exists(folder + cand):
			var alb: Texture2D = tex_fn.call(folder + cand, "albedo")
			if alb != null:
				m.albedo_texture = alb
				break
	for ncand: String in ["/normal.png", "/normal.jpg", "/normal.webp"]:
		if FileAccess.file_exists(folder + ncand):
			var ntex: Texture2D = tex_fn.call(folder + ncand, "normal")
			if ntex != null:
				m.normal_enabled = true
				m.normal_texture = ntex
				m.normal_scale = 0.85
				break
	if m.albedo_texture == null:
		# Unhydrated Git LFS worktree fallback: guarantee micro-grain PBR maps rather than flat untextured surfaces
		_ensure_fallback_grain()
		m.albedo_texture = _fallback_grain_alb
		if not m.normal_enabled:
			m.normal_enabled = true
			m.normal_texture = _fallback_grain_nrm
			m.normal_scale = 0.65
	for rcand: String in ["/roughness.png", "/roughness.jpg", "/roughness.webp"]:
		if FileAccess.file_exists(folder + rcand):
			var rtex: Texture2D = tex_fn.call(folder + rcand, "data")
			if rtex != null:
				m.roughness_texture = rtex
				break
	for acand: String in ["/ao.png", "/ao.jpg", "/ao.webp"]:
		if FileAccess.file_exists(folder + acand):
			var atex: Texture2D = tex_fn.call(folder + acand, "data")
			if atex != null:
				m.ao_enabled = true
				m.ao_texture = atex
				m.ao_light_affect = 0.42
				break
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_triplanar_sharpness = 4.0
	m.uv1_scale = uv_sc
	return m


func ensure_materials(lib_dir: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	var fur_dir := lib_dir + ("wool.fleece.soft" if DirAccess.dir_exists_absolute(lib_dir + "wool.fleece.soft") else "surface.fleece")
	var fleece_dir := lib_dir + ("surface.fleece" if DirAccess.dir_exists_absolute(lib_dir + "surface.fleece") else "wool.fleece.soft")
	var horn_dir := lib_dir + "bone.horn"
	var silk_dir := lib_dir + "cloth.silk"

	# Red Panda 1K PBR coats
	_mats["panda_russet"] = make_pbr(fur_dir, tex_fn, Color(0.76, 0.31, 0.14), 0.84, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["panda_ring_ochre"] = make_pbr(fur_dir, tex_fn, Color(0.88, 0.58, 0.34), 0.84, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["panda_cream"] = make_pbr(fur_dir, tex_fn, Color(0.95, 0.92, 0.86), 0.82, 0.0, Vector3(2.6, 2.6, 2.6), false)
	_mats["panda_espresso"] = make_pbr(fur_dir, tex_fn, Color(0.14, 0.09, 0.07), 0.88, 0.0, Vector3(2.4, 2.4, 2.4), false)

	# Shangri-La Crane & Imperial Eared Pheasant 1K PBR plumage
	_mats["plumage_pearl"] = make_pbr(fleece_dir, tex_fn, Color(0.95, 0.95, 0.93), 0.72, 0.0, Vector3(2.8, 2.8, 2.8), false)
	_mats["plumage_slate"] = make_pbr(fleece_dir, tex_fn, Color(0.16, 0.18, 0.22), 0.74, 0.02, Vector3(2.8, 2.8, 2.8), false)
	_mats["plumage_silver_blue"] = make_pbr(fleece_dir, tex_fn, Color(0.56, 0.62, 0.70), 0.70, 0.04, Vector3(2.8, 2.8, 2.8), false)
	_mats["plumage_copper"] = make_pbr(fleece_dir, tex_fn, Color(0.68, 0.42, 0.24), 0.68, 0.05, Vector3(2.6, 2.6, 2.6), false)
	_mats["crimson_crown"] = make_pbr(silk_dir, tex_fn, Color(0.80, 0.13, 0.14), 0.56, 0.02, Vector3(2.2, 2.2, 2.2), false)

	# Golden Cloud-Takin & Tufted Cloud Musk-Deer 1K PBR coats
	_mats["takin_gold"] = make_pbr(fur_dir, tex_fn, Color(0.84, 0.66, 0.30), 0.84, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["takin_saddle"] = make_pbr(fur_dir, tex_fn, Color(0.72, 0.52, 0.22), 0.86, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["takin_muzzle"] = make_pbr(fleece_dir, tex_fn, Color(0.22, 0.19, 0.17), 0.84, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["deer_chestnut"] = make_pbr(fleece_dir, tex_fn, Color(0.48, 0.36, 0.24), 0.80, 0.0, Vector3(2.6, 2.6, 2.6), false)
	_mats["deer_fawn"] = make_pbr(fleece_dir, tex_fn, Color(0.84, 0.78, 0.68), 0.80, 0.0, Vector3(2.6, 2.6, 2.6), false)

	# Keratin horns, hooves, bills & legs
	_mats["horn_dark"] = make_pbr(horn_dir, tex_fn, Color(0.30, 0.27, 0.24), 0.48, 0.05, Vector3(1.8, 1.8, 1.8), false)
	_mats["bill_olive"] = make_pbr(horn_dir, tex_fn, Color(0.62, 0.60, 0.46), 0.42, 0.04, Vector3(1.8, 1.8, 1.8), false)
	_mats["leg_coral"] = make_pbr(horn_dir, tex_fn, Color(0.76, 0.34, 0.30), 0.52, 0.02, Vector3(1.8, 1.8, 1.8), false)
	_mats["ivory_tusk"] = make_pbr(horn_dir, tex_fn, Color(0.94, 0.91, 0.83), 0.34, 0.04, Vector3(1.6, 1.6, 1.6), false)

	# 3D Glossy Corneal Gaze Eyes (`roughness <= 0.04` + clearcoat -> lifelike specular highlight!)
	var eye_amber := StandardMaterial3D.new()
	eye_amber.albedo_color = Color(0.48, 0.28, 0.10)
	eye_amber.roughness = 0.035
	eye_amber.metallic = 0.06
	eye_amber.clearcoat_enabled = true
	eye_amber.clearcoat_roughness = 0.025
	_mats["eye_amber"] = eye_amber

	var eye_gold := StandardMaterial3D.new()
	eye_gold.albedo_color = Color(0.82, 0.60, 0.14)
	eye_gold.roughness = 0.035
	eye_gold.metallic = 0.08
	eye_gold.clearcoat_enabled = true
	eye_gold.clearcoat_roughness = 0.025
	_mats["eye_gold"] = eye_gold

	var eye_liquid_dark := StandardMaterial3D.new()
	eye_liquid_dark.albedo_color = Color(0.14, 0.09, 0.06)
	eye_liquid_dark.roughness = 0.03
	eye_liquid_dark.metallic = 0.06
	eye_liquid_dark.clearcoat_enabled = true
	eye_liquid_dark.clearcoat_roughness = 0.02
	_mats["eye_dark"] = eye_liquid_dark

	var eye_pupil := StandardMaterial3D.new()
	eye_pupil.albedo_color = Color(0.02, 0.02, 0.03)
	eye_pupil.roughness = 0.02
	eye_pupil.clearcoat_enabled = true
	eye_pupil.clearcoat_roughness = 0.015
	_mats["eye_pupil"] = eye_pupil

	# Non-emissive wispy thermal steam cards (strictly zero night glow)
	var steam_m := StandardMaterial3D.new()
	steam_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	steam_m.albedo_texture = ensure_mist_tex()
	steam_m.albedo_color = Color(0.95, 0.97, 0.99, 0.32)
	steam_m.roughness = 1.0
	steam_m.metallic_specular = 0.0
	steam_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	steam_m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	steam_m.proximity_fade_enabled = true
	steam_m.proximity_fade_distance = 1.35
	_mats["steam_wisp"] = steam_m


func ensure_spawner(parent: Node3D) -> KratorCaravanSpawner:
	if _spawner == null or not is_instance_valid(_spawner):
		_spawner = KratorCaravanSpawner.make()
		_spawner.name = "SereneHerbivoreSpawner"
	if _spawner.get_parent() != parent and parent != null:
		if _spawner.get_parent() != null:
			_spawner.get_parent().remove_child(_spawner)
		parent.add_child(_spawner)
	return _spawner


# ==============================================================================
# 1. GEOMETRY PRIMITIVES & 3D GLOSSY CORNEAL GAZE EYES
# ==============================================================================

static func _add_ellipsoid(
	parent: Node3D,
	radii: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	segs: int = 16
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = segs
	sm.rings = maxi(8, segs / 2)
	mi.mesh = sm
	mi.scale = radii
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _add_taper(
	parent: Node3D,
	r_bot: float,
	r_top: float,
	h: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	segs: int = 12
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.bottom_radius = r_bot
	cm.top_radius = r_top
	cm.height = h
	cm.radial_segments = segs
	cm.rings = 1
	mi.mesh = cm
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_gaze_eye_pair(
	head: Node3D,
	x_off: float,
	y_off: float,
	z_fwd: float,
	radius: float,
	iris_key: String
) -> void:
	var iris_mat: Material = _mats.get(iris_key, _mats["eye_amber"])
	var pupil_mat: Material = _mats["eye_pupil"]
	for sgn: float in [-1.0, 1.0]:
		var eye_pos := Vector3(sgn * x_off, y_off, z_fwd)
		_add_ellipsoid(head, Vector3.ONE * radius, eye_pos, iris_mat, Vector3.ZERO, 14)
		var gaze_dir := Vector3(sgn * 0.62, 0.08, 0.78).normalized()
		_add_ellipsoid(head, Vector3.ONE * (radius * 0.58), eye_pos + gaze_dir * (radius * 0.54), pupil_mat, Vector3.ZERO, 12)


# ==============================================================================
# 2. FIVE SCULPTED ARTICULATED PEACEFUL TERRESTRIAL SPECIES (+Z FORWARD)
# ==============================================================================

func _build_red_panda() -> Dictionary:
	var root := Node3D.new()
	root.name = "CloudBambooRedPanda"
	# Plump russet-cinnamon torso + dark espresso belly (+Z forward)
	_add_ellipsoid(root, Vector3(0.135, 0.125, 0.255), Vector3(0.0, 0.23, 0.0), _mats["panda_russet"])
	_add_ellipsoid(root, Vector3(0.122, 0.085, 0.22), Vector3(0.0, 0.175, 0.01), _mats["panda_espresso"])
	_add_ellipsoid(root, Vector3(0.125, 0.118, 0.13), Vector3(0.0, 0.245, 0.17), _mats["panda_russet"])

	# Stocky plantigrade legs with dark fur & cream paw tips
	var legs: Array = []
	var lcoords := [
		Vector3(-0.088, 0.16, 0.16),
		Vector3(0.088, 0.16, 0.16),
		Vector3(-0.092, 0.165, -0.16),
		Vector3(0.092, 0.165, -0.16),
	]
	for li: int in range(4):
		var lp := Node3D.new()
		lp.position = lcoords[li]
		root.add_child(lp)
		_add_taper(lp, 0.038, 0.046, 0.15, Vector3(0.0, -0.075, 0.0), _mats["panda_espresso"])
		_add_ellipsoid(lp, Vector3(0.042, 0.024, 0.055), Vector3(0.0, -0.15, 0.018), _mats["panda_espresso"])
		legs.append(lp)

	# Neck & masked head
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.265, 0.23)
	root.add_child(neck)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.03, 0.065)
	neck.add_child(head)
	_add_ellipsoid(head, Vector3(0.105, 0.095, 0.105), Vector3.ZERO, _mats["panda_russet"])
	# Cream cheek badges, brow spots & white muzzle
	for sgn: float in [-1.0, 1.0]:
		_add_ellipsoid(head, Vector3(0.044, 0.038, 0.048), Vector3(sgn * 0.068, -0.012, 0.056), _mats["panda_cream"])
		_add_ellipsoid(head, Vector3(0.022, 0.018, 0.024), Vector3(sgn * 0.038, 0.044, 0.078), _mats["panda_cream"])
		# Pointed white-rimmed ears
		var ear := Node3D.new()
		ear.position = Vector3(sgn * 0.078, 0.075, -0.01)
		ear.rotation_degrees = Vector3(8.0, 0.0, -sgn * 26.0)
		head.add_child(ear)
		_add_taper(ear, 0.040, 0.008, 0.072, Vector3(0.0, 0.032, 0.0), _mats["panda_cream"], Vector3.ZERO, 10)
		_add_taper(ear, 0.026, 0.005, 0.055, Vector3(0.0, 0.028, 0.006), _mats["panda_espresso"], Vector3.ZERO, 10)
	_add_ellipsoid(head, Vector3(0.052, 0.042, 0.062), Vector3(0.0, -0.022, 0.092), _mats["panda_cream"])
	_add_ellipsoid(head, Vector3(0.018, 0.015, 0.018), Vector3(0.0, -0.010, 0.146), _mats["eye_pupil"])
	_add_gaze_eye_pair(head, 0.052, 0.018, 0.084, 0.017, "eye_amber")

	# Lush 7-ring alternating russet & pale-ochre plush tail
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.24, -0.23)
	root.add_child(tail)
	for ti: int in range(7):
		var zt := -0.045 - float(ti) * 0.062
		var yt := -0.012 * float(ti) + 0.003 * float(ti * ti)
		var rt := lerpf(0.064, 0.044, float(ti) / 6.0)
		var rmat: Material = _mats["panda_russet"] if (ti % 2 == 0) else _mats["panda_ring_ochre"]
		_add_ellipsoid(tail, Vector3(rt, rt * 0.92, 0.048), Vector3(0.0, yt, zt), rmat, Vector3.ZERO, 12)

	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad_small", "stride_hz": 2.4}


func _build_shangri_crane() -> Dictionary:
	var root := Node3D.new()
	root.name = "ShangriLaCrane"
	# Graceful pearl-white teardrop body at wading hip height ~0.82 m
	_add_ellipsoid(root, Vector3(0.155, 0.165, 0.30), Vector3(0.0, 0.84, 0.0), _mats["plumage_pearl"], Vector3(-8.0, 0.0, 0.0))
	# Slate-black bustling tertiary tail plume cascade
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.82, -0.24)
	root.add_child(tail)
	_add_ellipsoid(tail, Vector3(0.145, 0.125, 0.18), Vector3(0.0, -0.04, -0.08), _mats["plumage_slate"], Vector3(24.0, 0.0, 0.0))
	for pi: int in range(5):
		var off_x := (float(pi) - 2.0) * 0.038
		_add_ellipsoid(tail, Vector3(0.034, 0.024, 0.14), Vector3(off_x, -0.10, -0.16), _mats["plumage_slate"], Vector3(36.0, off_x * 95.0, 0.0), 10)

	# Folded pearl wings with slate-black primary tips
	for sgn: float in [-1.0, 1.0]:
		_add_ellipsoid(root, Vector3(0.052, 0.135, 0.25), Vector3(sgn * 0.142, 0.85, -0.02), _mats["plumage_pearl"], Vector3(-10.0, sgn * 4.0, 0.0))
		_add_ellipsoid(root, Vector3(0.038, 0.075, 0.16), Vector3(sgn * 0.132, 0.79, -0.19), _mats["plumage_slate"], Vector3(16.0, -sgn * 5.0, 0.0))

	# Long jointed charcoal wading legs
	var legs: Array = []
	for sgn: float in [-1.0, 1.0]:
		var lp := Node3D.new()
		lp.position = Vector3(sgn * 0.072, 0.72, 0.02)
		root.add_child(lp)
		_add_taper(lp, 0.017, 0.026, 0.36, Vector3(0.0, -0.18, -0.02), _mats["horn_dark"], Vector3(6.0, 0.0, 0.0), 10)
		_add_ellipsoid(lp, Vector3(0.021, 0.021, 0.021), Vector3(0.0, -0.36, -0.04), _mats["horn_dark"], Vector3.ZERO, 10)
		_add_taper(lp, 0.012, 0.016, 0.36, Vector3(0.0, -0.54, -0.01), _mats["horn_dark"], Vector3(-5.0, 0.0, 0.0), 10)
		for ti: int in range(-1, 2):
			_add_taper(lp, 0.004, 0.009, 0.095, Vector3(float(ti) * 0.018, -0.715, 0.042), _mats["horn_dark"], Vector3(86.0, float(ti) * 22.0, 0.0), 8)
		legs.append(lp)

	# S-curved slate-black & pearl neck + crimson-crowned head
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.93, 0.22)
	root.add_child(neck)
	_add_taper(neck, 0.046, 0.062, 0.24, Vector3(0.0, 0.11, 0.04), _mats["plumage_pearl"], Vector3(-16.0, 0.0, 0.0), 12)
	_add_taper(neck, 0.036, 0.046, 0.28, Vector3(0.0, 0.34, 0.07), _mats["plumage_slate"], Vector3(6.0, 0.0, 0.0), 12)

	var head := Node3D.new()
	head.position = Vector3(0.0, 0.49, 0.075)
	neck.add_child(head)
	_add_ellipsoid(head, Vector3(0.048, 0.046, 0.064), Vector3.ZERO, _mats["plumage_slate"], Vector3.ZERO, 14)
	# Iconic velvety scarlet-crimson crown cap
	_add_ellipsoid(head, Vector3(0.040, 0.026, 0.046), Vector3(0.0, 0.034, 0.008), _mats["crimson_crown"], Vector3.ZERO, 12)
	# Tapered olive-ivory spear bill
	_add_taper(head, 0.020, 0.003, 0.175, Vector3(0.0, -0.006, 0.135), _mats["bill_olive"], Vector3(92.0, 0.0, 0.0), 10)
	_add_gaze_eye_pair(head, 0.038, 0.008, 0.032, 0.012, "eye_gold")

	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "biped_wader", "stride_hz": 1.35}


func _build_golden_takin() -> Dictionary:
	var root := Node3D.new()
	root.name = "GoldenCloudTakin"
	# Deep-chested stocky golden-ochre Himalayan torso with high hump-withers (~1.30 m shoulder)
	_add_ellipsoid(root, Vector3(0.32, 0.36, 0.56), Vector3(0.0, 0.90, 0.04), _mats["takin_gold"], Vector3(-5.0, 0.0, 0.0), 20)
	_add_ellipsoid(root, Vector3(0.30, 0.35, 0.32), Vector3(0.0, 1.03, 0.28), _mats["takin_gold"], Vector3.ZERO, 18)
	_add_ellipsoid(root, Vector3(0.28, 0.31, 0.33), Vector3(0.0, 0.85, -0.34), _mats["takin_saddle"], Vector3.ZERO, 18)
	# Shaggy golden chest brisket & flank skirt blending torso into upper legs
	_add_ellipsoid(root, Vector3(0.23, 0.21, 0.24), Vector3(0.0, 0.70, 0.34), _mats["takin_saddle"], Vector3.ZERO, 16)
	for sgn_m: float in [-1.0, 1.0]:
		_add_ellipsoid(root, Vector3(0.12, 0.19, 0.16), Vector3(sgn_m * 0.18, 0.74, 0.31), _mats["takin_gold"], Vector3.ZERO, 14)
		_add_ellipsoid(root, Vector3(0.12, 0.20, 0.17), Vector3(sgn_m * 0.17, 0.73, -0.33), _mats["takin_saddle"], Vector3.ZERO, 14)

	# Sturdy mountain legs + hock/knee joints + cloven dark hooves
	var legs: Array = []
	var lcoords := [
		Vector3(-0.185, 0.64, 0.32),
		Vector3(0.185, 0.64, 0.32),
		Vector3(-0.175, 0.62, -0.34),
		Vector3(0.175, 0.62, -0.34),
	]
	for li: int in range(4):
		var lp := Node3D.new()
		lp.position = lcoords[li]
		root.add_child(lp)
		_add_taper(lp, 0.068, 0.105, 0.34, Vector3(0.0, -0.17, 0.0), _mats["takin_saddle"], Vector3.ZERO, 12)
		_add_ellipsoid(lp, Vector3(0.066, 0.062, 0.068), Vector3(0.0, -0.33, 0.0), _mats["takin_saddle"], Vector3.ZERO, 10)
		_add_taper(lp, 0.052, 0.066, 0.26, Vector3(0.0, -0.45, 0.0), _mats["takin_muzzle"], Vector3.ZERO, 12)
		_add_taper(lp, 0.064, 0.054, 0.08, Vector3(0.0, -0.60, 0.015), _mats["horn_dark"], Vector3.ZERO, 10)
		legs.append(lp)

	# Heavy muscular neck, convex Roman-nosed dark face & 4-segment swept crescent horns
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 1.00, 0.46)
	root.add_child(neck)
	_add_ellipsoid(neck, Vector3(0.21, 0.23, 0.24), Vector3(0.0, 0.02, 0.09), _mats["takin_gold"], Vector3(12.0, 0.0, 0.0), 16)
	_add_ellipsoid(neck, Vector3(0.16, 0.16, 0.18), Vector3(0.0, -0.09, 0.12), _mats["takin_saddle"], Vector3.ZERO, 14)

	var head := Node3D.new()
	head.position = Vector3(0.0, 0.05, 0.22)
	neck.add_child(head)
	_add_ellipsoid(head, Vector3(0.142, 0.152, 0.185), Vector3.ZERO, _mats["takin_gold"], Vector3.ZERO, 16)
	# Characteristic convex Roman-nosed dark charcoal bridge + lower jaw
	_add_ellipsoid(head, Vector3(0.108, 0.118, 0.165), Vector3(0.0, -0.015, 0.145), _mats["takin_muzzle"], Vector3(16.0, 0.0, 0.0), 16)
	_add_ellipsoid(head, Vector3(0.082, 0.068, 0.135), Vector3(0.0, -0.075, 0.125), _mats["takin_muzzle"], Vector3(8.0, 0.0, 0.0), 12)
	_add_gaze_eye_pair(head, 0.118, 0.042, 0.062, 0.024, "eye_dark")
	for sgn: float in [-1.0, 1.0]:
		# Rounded mountain ears
		_add_ellipsoid(head, Vector3(0.040, 0.026, 0.082), Vector3(sgn * 0.142, 0.058, -0.03), _mats["takin_muzzle"], Vector3(0.0, sgn * 56.0, sgn * 12.0), 10)
		# Multi-segment out-back-up ribbed crescent horns (gnu/takin hook)
		var h_base := Node3D.new()
		h_base.position = Vector3(sgn * 0.048, 0.132, 0.005)
		head.add_child(h_base)
		_add_ellipsoid(h_base, Vector3(0.056, 0.048, 0.054), Vector3.ZERO, _mats["horn_dark"], Vector3.ZERO, 10)
		_add_taper(h_base, 0.048, 0.038, 0.11, Vector3(sgn * 0.048, 0.008, -0.01), _mats["horn_dark"], Vector3(-8.0, 0.0, -sgn * 78.0), 10)
		_add_taper(h_base, 0.038, 0.024, 0.12, Vector3(sgn * 0.105, 0.034, -0.055), _mats["horn_dark"], Vector3(-48.0, -sgn * 22.0, -sgn * 32.0), 10)
		_add_taper(h_base, 0.024, 0.007, 0.12, Vector3(sgn * 0.118, 0.105, -0.125), _mats["horn_dark"], Vector3(-22.0, -sgn * 8.0, sgn * 8.0), 10)

	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.88, -0.60)
	root.add_child(tail)
	_add_taper(tail, 0.035, 0.052, 0.18, Vector3(0.0, -0.08, -0.03), _mats["takin_muzzle"], Vector3(18.0, 0.0, 0.0), 10)

	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad_heavy", "stride_hz": 1.45}


func _build_cloud_musk_deer() -> Dictionary:
	var root := Node3D.new()
	root.name = "TuftedCloudMuskDeer"
	# Arched delicate torso (higher hindquarters ~0.72 m, dainty forequarters ~0.65 m)
	_add_ellipsoid(root, Vector3(0.135, 0.155, 0.31), Vector3(0.0, 0.56, 0.0), _mats["deer_chestnut"], Vector3(5.0, 0.0, 0.0))
	_add_ellipsoid(root, Vector3(0.115, 0.095, 0.26), Vector3(0.0, 0.47, 0.02), _mats["deer_fawn"])
	# Subtle dappled fawn flank spots
	for sgn: float in [-1.0, 1.0]:
		for si: int in range(3):
			_add_ellipsoid(root, Vector3(0.018, 0.018, 0.028), Vector3(sgn * 0.128, 0.57 + float(si % 2) * 0.035, -0.12 + float(si) * 0.11), _mats["deer_fawn"], Vector3.ZERO, 8)

	var legs: Array = []
	var lcoords := [
		Vector3(-0.085, 0.47, 0.20),
		Vector3(0.085, 0.47, 0.20),
		Vector3(-0.092, 0.51, -0.21),
		Vector3(0.092, 0.51, -0.21),
	]
	for li: int in range(4):
		var lp := Node3D.new()
		lp.position = lcoords[li]
		var lh := 0.47 if li < 2 else 0.51
		root.add_child(lp)
		_add_taper(lp, 0.022, 0.038, lh * 0.52, Vector3(0.0, -lh * 0.25, 0.0), _mats["deer_chestnut"], Vector3.ZERO, 10)
		_add_taper(lp, 0.015, 0.022, lh * 0.46, Vector3(0.0, -lh * 0.72, 0.0), _mats["deer_chestnut"], Vector3.ZERO, 10)
		_add_taper(lp, 0.020, 0.016, 0.04, Vector3(0.0, -lh + 0.02, 0.008), _mats["horn_dark"], Vector3.ZERO, 8)
		legs.append(lp)

	# Slender upright neck with pale cream throat chevron + large-eared fawn head
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.62, 0.24)
	root.add_child(neck)
	_add_taper(neck, 0.052, 0.068, 0.22, Vector3(0.0, 0.095, 0.045), _mats["deer_chestnut"], Vector3(-20.0, 0.0, 0.0), 12)
	_add_taper(neck, 0.034, 0.046, 0.19, Vector3(0.0, 0.092, 0.068), _mats["deer_fawn"], Vector3(-20.0, 0.0, 0.0), 10)

	var head := Node3D.new()
	head.position = Vector3(0.0, 0.21, 0.09)
	neck.add_child(head)
	_add_ellipsoid(head, Vector3(0.062, 0.064, 0.088), Vector3.ZERO, _mats["deer_chestnut"])
	_add_ellipsoid(head, Vector3(0.038, 0.038, 0.072), Vector3(0.0, -0.015, 0.082), _mats["deer_chestnut"])
	_add_ellipsoid(head, Vector3(0.015, 0.013, 0.016), Vector3(0.0, -0.008, 0.148), _mats["eye_pupil"])
	# Large liquid-dark 3D corneal eyes + rounded velvet-lined ears + tiny ivory herbivore tusks
	_add_gaze_eye_pair(head, 0.052, 0.016, 0.038, 0.017, "eye_dark")
	for sgn: float in [-1.0, 1.0]:
		var ear := Node3D.new()
		ear.position = Vector3(sgn * 0.048, 0.056, -0.035)
		ear.rotation_degrees = Vector3(-14.0, sgn * 24.0, -sgn * 34.0)
		head.add_child(ear)
		_add_ellipsoid(ear, Vector3(0.034, 0.068, 0.016), Vector3(0.0, 0.055, 0.0), _mats["deer_chestnut"], Vector3.ZERO, 10)
		_add_ellipsoid(ear, Vector3(0.022, 0.050, 0.010), Vector3(0.0, 0.054, 0.008), _mats["deer_fawn"], Vector3.ZERO, 10)
		_add_taper(head, 0.004, 0.001, 0.028, Vector3(sgn * 0.019, -0.042, 0.105), _mats["ivory_tusk"], Vector3(12.0, 0.0, 0.0), 6)

	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.60, -0.29)
	root.add_child(tail)
	_add_ellipsoid(tail, Vector3(0.028, 0.038, 0.042), Vector3(0.0, -0.01, -0.02), _mats["deer_fawn"], Vector3.ZERO, 8)

	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad_light", "stride_hz": 2.05}


func _build_eared_pheasant() -> Dictionary:
	var root := Node3D.new()
	root.name = "ImperialWhiteEaredPheasant"
	# Plump pearl-silver & burnished-copper pheasant body (~0.48 m tall, ~0.88 m total length)
	_add_ellipsoid(root, Vector3(0.115, 0.118, 0.195), Vector3(0.0, 0.28, 0.0), _mats["plumage_pearl"], Vector3(-10.0, 0.0, 0.0))
	for sgn: float in [-1.0, 1.0]:
		_add_ellipsoid(root, Vector3(0.036, 0.092, 0.155), Vector3(sgn * 0.105, 0.29, -0.01), _mats["plumage_copper"], Vector3(-12.0, sgn * 4.0, 0.0), 12)

	# Coral-red scratching legs
	var legs: Array = []
	for sgn: float in [-1.0, 1.0]:
		var lp := Node3D.new()
		lp.position = Vector3(sgn * 0.052, 0.19, 0.01)
		root.add_child(lp)
		_add_taper(lp, 0.010, 0.018, 0.18, Vector3(0.0, -0.09, 0.0), _mats["leg_coral"], Vector3.ZERO, 8)
		for ti: int in range(-1, 2):
			_add_taper(lp, 0.003, 0.006, 0.055, Vector3(float(ti) * 0.012, -0.182, 0.022), _mats["leg_coral"], Vector3(88.0, float(ti) * 24.0, 0.0), 6)
		legs.append(lp)

	# Slate-velvet neck, crimson facial wattles, crisp white ear-tuft plumes & glossy golden eyes
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.34, 0.145)
	root.add_child(neck)
	_add_taper(neck, 0.036, 0.052, 0.12, Vector3(0.0, 0.05, 0.025), _mats["plumage_slate"], Vector3(-18.0, 0.0, 0.0), 10)

	var head := Node3D.new()
	head.position = Vector3(0.0, 0.115, 0.045)
	neck.add_child(head)
	_add_ellipsoid(head, Vector3(0.038, 0.038, 0.048), Vector3.ZERO, _mats["plumage_slate"], Vector3.ZERO, 12)
	for sgn: float in [-1.0, 1.0]:
		# Velvety scarlet-crimson cheek wattles
		_add_ellipsoid(head, Vector3(0.014, 0.026, 0.032), Vector3(sgn * 0.032, -0.002, 0.012), _mats["crimson_crown"], Vector3.ZERO, 10)
		# Crisp backward-flaring snow-white ear-tuft plumes
		_add_taper(head, 0.010, 0.002, 0.088, Vector3(sgn * 0.036, 0.010, -0.038), _mats["plumage_pearl"], Vector3(-68.0, sgn * 18.0, 0.0), 8)
	_add_taper(head, 0.014, 0.002, 0.052, Vector3(0.0, -0.005, 0.064), _mats["bill_olive"], Vector3(96.0, 0.0, 0.0), 8)
	_add_gaze_eye_pair(head, 0.032, 0.006, 0.016, 0.009, "eye_gold")

	# Sweeping arched 7-plume silver-blue & pearl horsehair tail fan
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.32, -0.17)
	root.add_child(tail)
	for pi: int in range(7):
		var u := (float(pi) - 3.0) / 3.0
		var pmat: Material = _mats["plumage_pearl"] if absf(u) < 0.4 else _mats["plumage_silver_blue"]
		_add_ellipsoid(
			tail,
			Vector3(0.022, 0.034, 0.22 - absf(u) * 0.04),
			Vector3(u * 0.055, 0.06 - absf(u) * 0.03, -0.17),
			pmat,
			Vector3(-18.0 + absf(u) * 10.0, u * 18.0, 0.0),
			10
		)

	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "biped_ground", "stride_hz": 3.1}


# ==============================================================================
# 3. GROUND-CLAMPED SPAWNING & SERENE LIFELIKE MOTION
# ==============================================================================

static func _safe_ground_point(
	sampler: RefCounted,
	cx: float,
	cz: float,
	allow_shallow_wade: bool,
	max_slope_deg: float = 27.0
) -> Vector3:
	if sampler == null:
		return Vector3(cx, 0.0, cz)
	var bx: Vector4 = sampler.get("core_box")
	for rad: float in [0.0, 6.0, 14.0, 24.0, 38.0, 56.0, 80.0, 110.0, 145.0, 185.0, 230.0, 280.0]:
		var steps := 1 if rad == 0.0 else (14 if rad <= 56.0 else 28)
		for si: int in range(steps):
			var ang := float(si) / float(steps) * TAU + 0.37
			var px := clampf(cx + cos(ang) * rad, bx.x + 12.0, bx.z - 12.0)
			var pz := clampf(cz + sin(ang) * rad, bx.y + 12.0, bx.w - 12.0)
			var th := float(sampler.call("terrain_h", px, pz))
			var wh := float(sampler.call("water_h", px, pz))
			if not is_finite(th):
				continue
			var sl := float(sampler.call("slope_deg", px, pz)) if sampler.has_method("slope_deg") else 0.0
			if sl > max_slope_deg:
				continue
			if allow_shallow_wade:
				if wh > th + 0.34:
					continue
			else:
				if wh > th - 0.12:
					continue
			return Vector3(px, maxf(th, wh + 0.02) if allow_shallow_wade else th, pz)
	var fx := clampf(cx, bx.x + 12.0, bx.z - 12.0)
	var fz := clampf(cz, bx.y + 12.0, bx.w - 12.0)
	return Vector3(fx, maxf(float(sampler.call("terrain_h", fx, fz)), float(sampler.call("water_h", fx, fz))), fz)


func spawn_serene_species(
	parent: Node3D,
	sampler: RefCounted,
	species: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	roam_radius: float = 5.5,
	scale_k: float = 1.0
) -> Node3D:
	var allow_wade := (species == "shangri_crane")
	var anchor := _safe_ground_point(sampler, wx, wz, allow_wade)
	var rig: Dictionary
	match species:
		"red_panda":
			rig = _build_red_panda()
		"shangri_crane":
			rig = _build_shangri_crane()
		"golden_takin":
			rig = _build_golden_takin()
		"cloud_musk_deer":
			rig = _build_cloud_musk_deer()
		_:
			rig = _build_eared_pheasant()
			species = "eared_pheasant"

	var root := rig["root"] as Node3D
	root.scale = Vector3.ONE * scale_k
	root.position = anchor
	root.rotation.y = yaw
	parent.add_child(root)

	rig["species"] = species
	rig["anchor"] = Vector2(anchor.x, anchor.z)
	rig["roam_r"] = maxf(0.0, roam_radius)
	rig["allow_wade"] = allow_wade
	rig["phase"] = fmod(absf(wx * 0.73 + wz * 1.19) + float(_articulated.size()) * 1.37, TAU)
	rig["base_yaw"] = yaw
	rig["speed"] = 0.34 if species == "golden_takin" else (0.42 if species == "shangri_crane" else 0.52)
	_articulated.append(rig)
	species_counts[species] = int(species_counts.get(species, 0)) + 1
	return root


func spawn_peaceful_herbivore(
	parent: Node3D,
	sampler: RefCounted,
	fauna_id: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	roam_radius: float = 7.5
) -> Node3D:
	var sp := ensure_spawner(parent)
	var allow_wade := (fauna_id == "giant-oasis-terrapin")
	var anchor := _safe_ground_point(sampler, wx, wz, allow_wade)
	var rec: Dictionary = sp.spawn_fauna(fauna_id, [])
	if rec.is_empty() or not rec.has("root"):
		return null
	var n := rec["root"] as Node3D
	parent.add_child(n)
	n.position = anchor
	n.rotation.y = yaw
	var ap := rec.get("anim_player") as AnimationPlayer
	if ap != null:
		var clip := str(rec.get("move_clip", "walk")) if roam_radius > 0.5 else str(rec.get("idle_clip", "idle_graze"))
		if clip != "" and ap.has_animation(clip):
			ap.play(clip)
			ap.advance(fposmod(absf(wx * 0.13 + wz * 0.09), 1.6))
	_rigged_herbivores.append({
		"node": n,
		"anchor": Vector2(anchor.x, anchor.z),
		"roam_r": maxf(0.0, roam_radius),
		"allow_wade": allow_wade,
		"phase": fmod(absf(wx * 0.61 + wz * 0.97) + float(_rigged_herbivores.size()) * 1.41, TAU),
		"speed": 0.22 if fauna_id == "giant-oasis-terrapin" else 0.48,
	})
	species_counts[fauna_id] = int(species_counts.get(fauna_id, 0)) + 1
	return n


func step(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	for rig_v: Variant in _articulated:
		var rig := rig_v as Dictionary
		var root := rig.get("root") as Node3D
		if root == null or not is_instance_valid(root):
			continue
		var ph := float(rig["phase"])
		var t := _clock + ph * 3.1
		# Calm cycle: 58% gentle stroll, 42% serene foraging / grazing pause
		var cyc := fmod(t * 0.16, 1.0)
		var walking := cyc < 0.58 and float(rig["roam_r"]) > 0.4
		var walk_w := smoothstep(0.0, 0.08, cyc) * (1.0 - smoothstep(0.50, 0.58, cyc)) if float(rig["roam_r"]) > 0.4 else 0.0

		if walking and sampler != null:
			var anc: Vector2 = rig["anchor"]
			var rr := float(rig["roam_r"])
			var ang := ph + _clock * (float(rig["speed"]) / maxf(rr, 2.5)) * 0.42
			var nx := anc.x + cos(ang) * rr
			var nz := anc.y + sin(ang) * (rr * 0.72)
			var th := float(sampler.call("terrain_h", nx, nz))
			var wh := float(sampler.call("water_h", nx, nz))
			var sl := float(sampler.call("slope_deg", nx, nz)) if sampler.has_method("slope_deg") else 0.0
			var ok_water := (wh <= th + 0.30) if bool(rig["allow_wade"]) else (wh <= th - 0.04)
			if is_finite(th) and ok_water and sl <= 28.0:
				var move_v := Vector2(nx - root.position.x, nz - root.position.z)
				if move_v.length_squared() > 0.0004:
					var target_yaw := atan2(move_v.x, move_v.y)
					root.rotation.y = lerp_angle(root.rotation.y, target_yaw, clampf(dt * 3.2, 0.0, 1.0))
				root.position = Vector3(nx, th, nz)

		var legs: Array = rig["legs"]
		var hz := float(rig["stride_hz"])
		var swing := sin(t * TAU * hz) * 0.34 * walk_w
		if legs.size() == 4:
			(legs[0] as Node3D).rotation.x = swing
			(legs[3] as Node3D).rotation.x = swing
			(legs[1] as Node3D).rotation.x = -swing
			(legs[2] as Node3D).rotation.x = -swing
		elif legs.size() == 2:
			(legs[0] as Node3D).rotation.x = swing * 1.15
			(legs[1] as Node3D).rotation.x = -swing * 1.15

		var neck := rig.get("neck") as Node3D
		var head := rig.get("head") as Node3D
		var tail := rig.get("tail") as Node3D
		var forage_k := 1.0 - walk_w
		var kind := String(rig["kind"])
		if neck != null:
			var dip := 0.0
			if kind == "biped_ground":
				dip = (0.32 + 0.22 * maxf(0.0, sin(t * 5.4))) * forage_k
			elif kind == "biped_wader":
				dip = (0.42 * maxf(0.0, sin(t * 1.15))) * forage_k
			else:
				dip = (0.28 + 0.10 * sin(t * 1.7)) * forage_k
			neck.rotation.x = dip + 0.04 * sin(t * 2.2) * walk_w
		if head != null:
			head.rotation.y = sin(t * 1.05 + ph) * (0.28 * forage_k + 0.10 * walk_w)
			head.rotation.z = sin(t * 1.6 + ph * 0.7) * 0.06
		if tail != null:
			tail.rotation.y = sin(t * 1.85 + ph) * 0.22
			tail.rotation.x = 0.07 * sin(t * 1.3)

	for rh_v: Variant in _rigged_herbivores:
		var rh := rh_v as Dictionary
		var n := rh.get("node") as Node3D
		if n == null or not is_instance_valid(n) or sampler == null:
			continue
		var rr2 := float(rh["roam_r"])
		if rr2 <= 0.4:
			continue
		var ph2 := float(rh["phase"])
		var anc2: Vector2 = rh["anchor"]
		var ang2 := ph2 + _clock * (float(rh["speed"]) / maxf(rr2, 3.0)) * 0.45
		var nx2 := anc2.x + cos(ang2) * rr2
		var nz2 := anc2.y + sin(ang2) * (rr2 * 0.74)
		var th2 := float(sampler.call("terrain_h", nx2, nz2))
		var wh2 := float(sampler.call("water_h", nx2, nz2))
		var sl2 := float(sampler.call("slope_deg", nx2, nz2)) if sampler.has_method("slope_deg") else 0.0
		var ok_w2 := (wh2 <= th2 + 0.25) if bool(rh["allow_wade"]) else (wh2 <= th2 - 0.04)
		if is_finite(th2) and ok_w2 and sl2 <= 28.0:
			var mv := Vector2(nx2 - n.position.x, nz2 - n.position.z)
			if mv.length_squared() > 0.0004:
				n.rotation.y = lerp_angle(n.rotation.y, atan2(mv.x, mv.y), clampf(dt * 3.0, 0.0, 1.0))
			n.position = Vector3(nx2, th2, nz2)

	for pl_v: Variant in _plumes:
		var pl := pl_v as Dictionary
		var pn := pl.get("node") as Node3D
		if pn == null or not is_instance_valid(pn):
			continue
		var u := fmod(_clock * float(pl["speed"]) + float(pl["phase"]), 1.0)
		pn.position = (pl["base"] as Vector3) + Vector3(sin(_clock * 0.9 + float(pl["phase"])) * 0.45 * u, u * float(pl["height"]), cos(_clock * 0.7 + float(pl["phase"])) * 0.45 * u)
		var sc := float(pl["radius"]) * lerpf(0.65, 1.85, u)
		pn.scale = Vector3(sc, sc * 1.15, sc)


# ==============================================================================
# 4. SACRED CHORTENS, PRAYER-FLAG CATENARIES & TRAILSIDE SETPIECES
# ==============================================================================

static func _strip_collider_meshes(root: Node3D) -> void:
	var to_convert: Array[MeshInstance3D] = []
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null:
			continue
		var low := String(mi.name).to_lower()
		if low.ends_with("-convcolonly") or low.contains("collider") or low.ends_with("_col"):
			to_convert.append(mi)
	for mi: MeshInstance3D in to_convert:
		if mi.mesh != null and mi.get_parent() != null:
			var sb := StaticBody3D.new()
			sb.name = String(mi.name) + "_Body"
			sb.transform = mi.transform
			var cs := CollisionShape3D.new()
			cs.shape = mi.mesh.create_convex_shape()
			sb.add_child(cs)
			mi.get_parent().add_child(sb)
		mi.visible = false


static func _ensure_trailside_loaded() -> void:
	if _trail_loaded:
		return
	_trail_loaded = true
	for path: String in TRAILSIDE_GLBS:
		var abs_p := ProjectSettings.globalize_path(path)
		if not FileAccess.file_exists(abs_p) and not ResourceLoader.exists(path):
			continue
		var inst: Node3D = null
		if FileAccess.file_exists(abs_p + ".import") or ResourceLoader.exists(path):
			var ps := load(path) as PackedScene
			if ps != null:
				inst = ps.instantiate() as Node3D
		if inst == null and FileAccess.file_exists(abs_p):
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			preload("res://krator/glb_mips.gd").want(st)
			if doc.append_from_file(abs_p, st) == OK:
				preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
				inst = doc.generate_scene(st) as Node3D
		if inst == null:
			continue
		if path.ends_with("theodiga_great_prayer_wheel.glb"):
			inst.owner = null
			inst.position = Vector3.ZERO
			_strip_collider_meshes(inst)
			_trail_cache["GreatWheelRoot"] = inst
			continue
		for ch: Node in inst.get_children():
			var n3 := ch as Node3D
			if n3 == null:
				continue
			inst.remove_child(n3)
			n3.owner = null
			n3.position = Vector3.ZERO
			_strip_collider_meshes(n3)
			_trail_cache[String(n3.name)] = n3
		inst.free()


static func min_corner_y(sampler: RefCounted, wx: float, wz: float, half_r: float) -> float:
	if sampler == null:
		return 0.0
	var lo := float(sampler.call("terrain_h", wx, wz))
	for ox: float in [-half_r, half_r]:
		for oz: float in [-half_r, half_r]:
			lo = minf(lo, float(sampler.call("terrain_h", wx + ox, wz + oz)))
	return lo


func place_trailside_piece(
	parent: Node3D,
	sampler: RefCounted,
	piece_name: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	scale_k: float = 1.0
) -> Node3D:
	_ensure_trailside_loaded()
	if not _trail_cache.has(piece_name):
		return null
	var anchor := _safe_ground_point(sampler, wx, wz, false, 24.0)
	var gy := min_corner_y(sampler, anchor.x, anchor.z, 1.8 * scale_k) - 0.10
	var dup := (_trail_cache[piece_name] as Node3D).duplicate() as Node3D
	dup.position = Vector3(anchor.x, gy, anchor.z)
	dup.rotation.y = yaw
	dup.scale = Vector3.ONE * scale_k
	parent.add_child(dup)
	return dup


func place_chorten_shrine(
	parent: Node3D,
	sampler: RefCounted,
	wx: float,
	wz: float,
	lines: int = 4,
	reach: float = 10.5,
	scale_k: float = 0.88,
	yaw: float = 0.0
) -> Node3D:
	var anchor := _safe_ground_point(sampler, wx, wz, false, 22.0)
	var h_fn := func(px: float, pz: float) -> float:
		return float(sampler.call("terrain_h", px, pz))
	return OvShrine.shrine(parent, anchor, h_fn, lines, reach, scale_k, yaw)


func add_steam_wisp_column(parent: Node3D, wx: float, wy: float, wz: float, height_m: float = 6.5, rad_m: float = 2.0) -> void:
	var grp := Node3D.new()
	grp.name = "ThermalSteamWisp"
	parent.add_child(grp)
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	for i: int in range(5):
		var card := MeshInstance3D.new()
		card.mesh = qm
		card.material_override = _mats["steam_wisp"]
		card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		card.rotation.y = float(i) * 0.63
		var base := Vector3(wx, wy + 0.3, wz)
		card.position = base
		grp.add_child(card)
		_plumes.append({
			"node": card,
			"base": base,
			"height": height_m,
			"radius": rad_m,
			"speed": 0.16 + float(i) * 0.02,
			"phase": float(i) / 5.0,
		})


## Computes true area-weighted smooth triangle normals so procedural rock & mountain meshes shade cleanly with zero facet bands.
static func compute_smooth_normals(V: PackedVector3Array, idx: PackedInt32Array) -> PackedVector3Array:
	var N := PackedVector3Array()
	N.resize(V.size())
	for i: int in range(V.size()):
		N[i] = Vector3.ZERO
	var tri_n := idx.size() / 3
	for t: int in range(tri_n):
		var ia := idx[t * 3]
		var ib := idx[t * 3 + 1]
		var ic := idx[t * 3 + 2]
		var fn := (V[ib] - V[ia]).cross(V[ic] - V[ia])
		# Godot front-face winding in RfGeo._tri: ensure outward normal points away from mesh center
		var mid := (V[ia] + V[ib] + V[ic]) * 0.333333
		if fn.dot(Vector3(mid.x, maxf(0.0, mid.y) * 0.35, mid.z)) < 0.0:
			fn = -fn
		N[ia] += fn
		N[ib] += fn
		N[ic] += fn
	for i2: int in range(V.size()):
		var v := N[i2]
		N[i2] = v.normalized() if v.length_squared() > 1e-10 else Vector3.UP
	return N


## Station-proportioned streaming waterfall curtain + plunge foam ring + delicate plunge-toe spray wisps
## (replaces open-world 150 m `OvCataract` smoke clouds so rock cliffs and streaming whitewater stay crystal-clear!).
static func build_station_waterfall(
	parent: Node3D,
	nm: String,
	lip: Vector3,
	foot: Vector3,
	lip_w: float,
	foot_w: float,
	pool_r: float,
	tint_lin: Vector3 = Vector3(0.62, 0.80, 0.86)
) -> Node3D:
	var grp := Node3D.new()
	grp.name = nm
	parent.add_child(grp)

	var flat := Vector2(foot.x - lip.x, foot.z - lip.z)
	var out_d := flat.length()
	var dir2 := flat / maxf(out_d, 0.05) if out_d > 0.05 else Vector2(0.0, 1.0)
	var d := Vector3(dir2.x, 0.0, dir2.y)
	var across := Vector3(-d.z, 0.0, d.x)
	var drop := maxf(1.5, lip.y - foot.y)

	const NU := 24
	const NF := 48
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var I := PackedInt32Array()
	var max_bow := clampf(drop * 0.045, 0.8, 3.6)

	for j: int in range(NF + 1):
		var f := float(j) / float(NF)
		var c := lip + d * (out_d * pow(f, 0.62)) - Vector3(0.0, drop * f, 0.0)
		var w := lerpf(lip_w, foot_w, pow(f, 0.72))
		var tang := (d * (out_d * 0.62 / maxf(pow(f, 0.38), 0.08)) - Vector3(0.0, drop, 0.0)).normalized()
		var nrm := across.cross(tang).normalized()
		for i: int in range(NU + 1):
			var u := float(i) / float(NU)
			var bow := sin(u * PI) * max_bow * (0.35 + 0.65 * f) + 0.45 * sin(u * PI * 3.0) * f
			V.append(c + across * ((u - 0.5) * w) + d * bow)
			N.append(nrm)
			UV0.append(Vector2(u, f))
	for j2: int in range(NF):
		for i2: int in range(NU):
			var a := j2 * (NU + 1) + i2
			var b := a + 1
			var cc := a + NU + 1
			var dd := cc + 1
			I.append_array([a, b, cc, b, dd, cc])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_INDEX] = I
	var cmesh := ArrayMesh.new()
	cmesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

	var cmat := ShaderMaterial.new()
	cmat.shader = FALL_SHADER
	cmat.set_shader_parameter("colour", tint_lin)
	cmat.set_shader_parameter("opacity", 0.90)
	cmat.set_shader_parameter("lip_w", lip_w)
	cmat.set_shader_parameter("side_margin", 0.0)
	cmat.set_shader_parameter("side_edge", lip_w * 0.14)
	cmat.set_shader_parameter("lip_k", 0.94)
	cmat.set_shader_parameter("foot_k", 0.88)
	cmat.set_shader_parameter("wk_fall", Vector4(0.42, 0.42 * 14.0, maxf(1.8, lip_w * 0.20), 0.0))

	var curtain := MeshInstance3D.new()
	curtain.name = "WaterfallCurtain"
	curtain.mesh = cmesh
	curtain.material_override = cmat
	curtain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grp.add_child(curtain)

	# Foaming plunge ring at water level
	var pr := clampf(minf(pool_r * 0.58, foot_w * 1.15), 4.0, 32.0)
	var disc := MeshInstance3D.new()
	disc.name = "WaterfallPlungeFoam"
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.0 * pr, 2.0 * pr)
	pm.subdivide_width = 6
	pm.subdivide_depth = 6
	disc.mesh = pm
	var pmat := ShaderMaterial.new()
	pmat.shader = PLUNGE_SHADER
	pmat.set_shader_parameter("wk_plunge", Vector4(foot.x, foot.z, pr * 0.42, 0.0))
	pmat.set_shader_parameter("plunge_fade", Vector3(foot.x, foot.z, pr))
	disc.material_override = pmat
	disc.position = Vector3(foot.x, foot.y + 0.10, foot.z)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grp.add_child(disc)

	# Delicate station-scale plunge-toe spray wisps (4..8 m wide, low alpha = 0.14 -> never obscures the cliffs!)
	var spray_mat := StandardMaterial3D.new()
	spray_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spray_mat.albedo_texture = ensure_mist_tex()
	spray_mat.albedo_color = Color(0.95, 0.97, 1.0, 0.14)
	spray_mat.roughness = 1.0
	spray_mat.metallic_specular = 0.0
	spray_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	spray_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	spray_mat.proximity_fade_enabled = true
	spray_mat.proximity_fade_distance = 2.0
	var qm := QuadMesh.new()
	var sw := clampf(foot_w * 0.45, 5.0, 14.0)
	qm.size = Vector2(sw, sw * 0.72)
	for si: int in range(4):
		var sp := MeshInstance3D.new()
		sp.mesh = qm
		sp.material_override = spray_mat
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var off_u := (float(si) - 1.5) * 0.24
		sp.position = foot + across * (off_u * foot_w) + d * 1.5 + Vector3(0.0, sw * 0.28, 0.0)
		sp.rotation.y = float(si) * 0.78
		grp.add_child(sp)
	return grp
