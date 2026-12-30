extends RefCounted
## Shared Caravan, Pan-Cultural Trade Cargo, Setpiece Compound, Vernacular Architecture,
## and Endemic Wild Fauna Rig Helper for Catch, Twins / Two Horns, Bowl Desert, SE Outer Wall & Stalker-Gate
## (`godot/catch_twins_bowl/ctb_caravans_and_fauna.gd`).
##
## Wraps `KratorCaravanSpawner` (`spawn_hitched_rig`, `pose_along_polyline`, `spawn_fauna`) and
## `KratorHeroStationRig.make(...)`, selectively loads & caches the 3 regional setpiece `.glb` packs
## (`catch_oases_and_stops_compounds.glb`, `twins_passes_compounds.glb`, `frontier_trailside_setpieces.glb`)
## and `res://data/props/trade/*.glb` cargo props, and builds 100%-PBR Four-Tongue Caravaneers / Sworn
## Two-Horns Guides, Giant Bowl Praying Mantises (`1.15 m`, glossy 3D compound eyes), Twins Cinder-Vipers,
## and slope-seated regional vernacular compounds.

const RfGeo := preload("res://rift/rf_alien_flora.gd")

const REGIONAL_SETPIECE_GLBS := [
	"res://data/catch_bowl/catch_oases_and_stops_compounds.glb",
	"res://data/catch_bowl/twins_passes_compounds.glb",
	"res://data/frontier/frontier_trailside_setpieces.glb",
]

const TRADE_PROP_PATHS := {
	"alkali_keg": "res://data/props/trade/catch_alkali_natron_keg.glb",
	"salt_bale": "res://data/props/trade/matted_salt_bale.glb",
	"salt_block": "res://data/props/trade/salt_block.glb",
	"tea_chest": "res://data/props/trade/tea_chest.glb",
	"prayer_chest": "res://data/props/trade/xanadu_goldwork_prayer_chest.glb",
	"memory_alloy": "res://data/props/trade/ancient_memory_alloy_bar_case.glb",
	"energy_cell": "res://data/props/trade/yusar_cybernetics_energy_cell_rack.glb",
	"sulfur_stack": "res://data/props/trade/sulfur_block_stack.glb",
	"frankincense": "res://data/props/trade/frankincense_resin_sack.glb",
	"date_fardel": "res://data/props/trade/date_dragonblood_fardel.glb",
	"mezcal_rack": "res://data/props/trade/dasri_desert_mezcal_rack.glb",
	"talent_coffer": "res://data/props/trade/talent_coffer.glb",
}

static var _setpiece_cache: Dictionary = {}
static var _setpiece_loaded := false
static var _trade_cache: Dictionary = {}

var _setpiece_fp := {}
var _mats: Dictionary = {}
var _spawner: Node3D = null
var _convoys: Array = []
var _halted_beasts: Array = []
var _wild_units: Array = []
var _mantises: Array = []
var _vipers: Array = []
var _plumes: Array = []
var _clock := 0.0
var species_anchors: Dictionary = {}


func clear_all() -> void:
	_convoys.clear()
	_halted_beasts.clear()
	_wild_units.clear()
	_mantises.clear()
	_vipers.clear()
	_plumes.clear()
	species_anchors.clear()
	if _spawner != null and is_instance_valid(_spawner):
		if _spawner.get_parent() != null:
			_spawner.get_parent().remove_child(_spawner)
		_spawner.free()
	_spawner = null


static var _mist_tex: Texture2D = null


static func _ensure_mist_tex() -> Texture2D:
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
			var a := clampf(env * wisp, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	_mist_tex = ImageTexture.create_from_image(img)
	return _mist_tex


func ensure_materials(lib_dir: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	_mats["mud_plaster"] = _make_pbr(lib_dir + "earth.banco", tex_fn, Color(0.86, 0.74, 0.58), 0.90, 0.0, Vector3(0.32, 0.32, 0.32), true)
	_mats["mud_brick"] = _make_pbr(lib_dir + "brick.mud.coursed", tex_fn, Color(0.82, 0.68, 0.52), 0.92, 0.0, Vector3(0.42, 0.42, 0.42), true)
	_mats["gypsum_white"] = _make_pbr(lib_dir + "ground.travertine.white", tex_fn, Color(0.95, 0.93, 0.88), 0.78, 0.0, Vector3(0.45, 0.45, 0.45), true)
	_mats["ochre_ashlar"] = _make_pbr(lib_dir + "stone.sandstone.ashlar", tex_fn, Color(0.86, 0.70, 0.50), 0.84, 0.0, Vector3(0.34, 0.34, 0.34), true)
	_mats["tibasalt"] = _make_pbr(lib_dir + "rock.basalt.titanium", tex_fn, Color(0.52, 0.54, 0.58), 0.82, 0.06, Vector3(0.30, 0.30, 0.30), true)
	_mats["soleri_concrete"] = _make_pbr(lib_dir + "concrete.ancient", tex_fn, Color(0.82, 0.77, 0.69), 0.88, 0.0, Vector3(0.24, 0.24, 0.24), true)
	_mats["sinter_stone"] = _make_pbr(lib_dir + "ground.sinter", tex_fn, Color(0.90, 0.86, 0.78), 0.80, 0.0, Vector3(0.36, 0.36, 0.36), true)
	_mats["weathered_wood"] = _make_pbr(lib_dir + "wood.weathered_brown_planks", tex_fn, Color(0.68, 0.56, 0.44), 0.88, 0.0, Vector3(0.65, 0.65, 0.65), true)
	_mats["goat_hair_black"] = _make_pbr(lib_dir + "cloth.goathair.saha", tex_fn, Color(0.24, 0.21, 0.19), 0.95, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["felt_yurt"] = _make_pbr(lib_dir + "cloth.felt.boiled", tex_fn, Color(0.84, 0.79, 0.70), 0.92, 0.0, Vector3(1.2, 1.2, 1.2), false)
	_mats["indigo_cloak"] = _make_pbr(lib_dir + "cloth.weave.burlap", tex_fn, Color(0.22, 0.30, 0.52), 0.88, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["ochre_cloak"] = _make_pbr(lib_dir + "cloth.weave.burlap", tex_fn, Color(0.76, 0.52, 0.26), 0.88, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["crimson_cloak"] = _make_pbr(lib_dir + "cloth.weave.burlap", tex_fn, Color(0.64, 0.22, 0.20), 0.86, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["saffron_cloak"] = _make_pbr(lib_dir + "cloth.weave.burlap", tex_fn, Color(0.84, 0.62, 0.20), 0.86, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["monk_salt_robe"] = _make_pbr(lib_dir + "cloth.weave.burlap", tex_fn, Color(0.90, 0.89, 0.85), 0.90, 0.0, Vector3(1.4, 1.4, 1.4), false)
	_mats["skin_tan"] = _make_pbr(lib_dir + "earth.clay.raw", tex_fn, Color(0.68, 0.50, 0.37), 0.72, 0.0, Vector3(1.5, 1.5, 1.5), false)
	_mats["copper_patina"] = _make_pbr(lib_dir + "metal.bronze.verdigris", tex_fn, Color(0.56, 0.76, 0.68), 0.48, 0.65, Vector3(0.8, 0.8, 0.8), true)
	_mats["bronze_aged"] = _make_pbr(lib_dir + "metal.bronze", tex_fn, Color(0.76, 0.60, 0.36), 0.40, 0.82, Vector3(0.9, 0.9, 0.9), true)
	_mats["horn_keratin"] = _make_pbr(lib_dir + "bone.horn", tex_fn, Color(0.46, 0.39, 0.32), 0.52, 0.04, Vector3(1.4, 1.4, 1.4), false)

	# Giant Bowl Praying Mantis & Twins Cinder-Viper materials (with 3D glossy gaze eyes!)
	_mats["mantis_chitin"] = _make_pbr(lib_dir + "skin.cactus", tex_fn, Color(0.52, 0.76, 0.36), 0.34, 0.06, Vector3(1.6, 1.6, 1.6), false)
	_mats["mantis_ochre_wing"] = _make_pbr(lib_dir + "wing.dragonfly", tex_fn, Color(0.66, 0.74, 0.38), 0.38, 0.04, Vector3(1.6, 1.6, 1.6), false)
	_mats["mantis_spine"] = _make_pbr(lib_dir + "bark.mesquite", tex_fn, Color(0.32, 0.44, 0.20), 0.28, 0.10, Vector3(1.6, 1.6, 1.6), false)
	_mats["viper_scales"] = _make_pbr(lib_dir + "stone.obsidian", tex_fn, Color(0.24, 0.23, 0.22), 0.36, 0.08, Vector3(2.2, 2.2, 2.2), false)
	_mats["viper_sulfur_band"] = _make_pbr(lib_dir + "ground.sulfur.crust", tex_fn, Color(0.90, 0.78, 0.24), 0.46, 0.04, Vector3(2.0, 2.0, 2.0), false)

	var eye_amber := StandardMaterial3D.new()
	eye_amber.albedo_color = Color(0.66, 0.84, 0.24)
	eye_amber.roughness = 0.04
	eye_amber.metallic = 0.10
	eye_amber.clearcoat_enabled = true
	eye_amber.clearcoat_roughness = 0.03
	_mats["eye_compound"] = eye_amber

	var eye_pupil := StandardMaterial3D.new()
	eye_pupil.albedo_color = Color(0.03, 0.03, 0.04)
	eye_pupil.roughness = 0.03
	eye_pupil.clearcoat_enabled = true
	eye_pupil.clearcoat_roughness = 0.02
	_mats["eye_pupil"] = eye_pupil

	# Soft non-glowing wispy mist cards for steam & sulfur fumes (strictly zero emission -> zero night glow!)
	var mist_t := _ensure_mist_tex()
	var steam_m := StandardMaterial3D.new()
	steam_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	steam_m.albedo_texture = mist_t
	steam_m.albedo_color = Color(0.95, 0.97, 0.99, 0.34)
	steam_m.roughness = 1.0
	steam_m.metallic_specular = 0.0
	steam_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	steam_m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	steam_m.proximity_fade_enabled = true
	steam_m.proximity_fade_distance = 1.35
	_mats["steam_plume"] = steam_m

	var sulfur_m := StandardMaterial3D.new()
	sulfur_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sulfur_m.albedo_texture = mist_t
	sulfur_m.albedo_color = Color(0.95, 0.89, 0.52, 0.36)
	sulfur_m.roughness = 1.0
	sulfur_m.metallic_specular = 0.0
	sulfur_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	sulfur_m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sulfur_m.proximity_fade_enabled = true
	sulfur_m.proximity_fade_distance = 1.35
	_mats["sulfur_plume"] = sulfur_m

	var qadal_m := StandardMaterial3D.new()
	qadal_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qadal_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	qadal_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	qadal_m.albedo_color = Color(0.20, 0.58, 0.98, 0.62)
	qadal_m.emission_enabled = true
	qadal_m.emission = Color(0.18, 0.56, 1.0)
	qadal_m.emission_energy_multiplier = 1.65
	_mats["qadal_flame"] = qadal_m

	var shaft_m := StandardMaterial3D.new()
	shaft_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shaft_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	shaft_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	shaft_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shaft_m.albedo_color = Color(1.0, 0.95, 0.82, 0.11)
	_mats["sun_shaft"] = shaft_m


static func _make_pbr(folder: String, tex_fn: Callable, tint: Color, rough: float, metal: float, uv_sc: Vector3, triplanar: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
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
				m.normal_scale = 0.95
				break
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
				m.ao_light_affect = 0.45
				break
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_triplanar_sharpness = 4.0
	m.uv1_scale = uv_sc
	return m


func ensure_spawner(parent: Node3D) -> KratorCaravanSpawner:
	if _spawner == null or not is_instance_valid(_spawner):
		_spawner = KratorCaravanSpawner.make()
		_spawner.name = "CtbCaravanAndFaunaSpawner"
		(_spawner as KratorCaravanSpawner).own_frame = true      # the tracks below are the station's, which the open world stands elsewhere
	if _spawner.get_parent() != parent and parent != null:
		if _spawner.get_parent() != null:
			_spawner.get_parent().remove_child(_spawner)
		parent.add_child(_spawner)
	return _spawner as KratorCaravanSpawner


# ==============================================================================
# 1. SELECTIVE FAST REGIONAL SETPIECE & HERO STATION PLACEMENT
# ==============================================================================

static func _ensure_regional_setpieces() -> void:
	if _setpiece_loaded:
		return
	_setpiece_loaded = true
	for glb_path: String in REGIONAL_SETPIECE_GLBS:
		var abs_p := ProjectSettings.globalize_path(glb_path)
		if not FileAccess.file_exists(abs_p) and not ResourceLoader.exists(glb_path):
			continue
		var root: Node3D = null
		if FileAccess.file_exists(abs_p + ".import"):
			var packed := load(glb_path) as PackedScene
			if packed != null:
				root = packed.instantiate() as Node3D
		if root == null:
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			preload("res://krator/glb_mips.gd").want(st)
			if doc.append_from_file(abs_p, st) == OK:
				preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
				root = doc.generate_scene(st) as Node3D
		if root == null:
			continue
		for ch: Node in root.get_children():
			var c3 := ch as Node3D
			if c3 == null:
				continue
			root.remove_child(c3)
			c3.owner = null
			_strip_collider_meshes(c3)
			_setpiece_cache[String(c3.name)] = c3
		root.free()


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


static func _min_corner_y(sampler: RefCounted, wx: float, wz: float, half_r: float) -> float:
	if sampler == null:
		return 0.0
	var h0 := float(sampler.call("terrain_h", wx, wz))
	var hmin := h0
	for off: Vector2 in [Vector2(-half_r, -half_r), Vector2(half_r, -half_r), Vector2(-half_r, half_r), Vector2(half_r, half_r)]:
		var h := float(sampler.call("terrain_h", wx + off.x, wz + off.y))
		if is_finite(h):
			hmin = minf(hmin, h)
	# Clamp excessive cliff drop across wide footprints so compounds don't bury >2.6 m on canyon walls
	return maxf(hmin, h0 - 2.6)


func place_setpiece(
	parent: Node3D,
	sampler: RefCounted,
	root_name: String,
	wx: float,
	wz: float,
	yaw_rad: float = 0.0,
	exact_y: float = NAN,
	scale_f: float = 1.0,
	warm_lamp: bool = false,
	half_footprint: float = 4.2
) -> Node3D:
	_ensure_regional_setpieces()
	if not _setpiece_cache.has(root_name):
		return null
	var proto := _setpiece_cache[root_name] as Node3D
	var inst := proto.duplicate() as Node3D
	inst.name = ("Setpiece_" + root_name).validate_node_name()
	var b := Basis(Vector3.UP, yaw_rad).scaled(Vector3.ONE * scale_f)
	var gy := exact_y
	if is_nan(exact_y):
		# Seat on the WHOLE footprint (quality pass 2026-12-14: an 18 x 14 m court seated on a 8.4 m square's lowest
		# corner floated its slab over the fall of the ground and buried its uphill walls). The piece sits a third of
		# the way up its footprint's fall; under that, a masonry plinth runs down to the lowest ground, so no slab
		# edge hangs in the air and no wall is buried more than 1.1 m.
		var fp := _setpiece_footprint(root_name, proto)
		var hr := _footprint_range(sampler, fp, b, wx, wz)
		if is_finite(hr.x):
			gy = maxf(hr.x + 0.30 * (hr.y - hr.x), hr.y - 1.10) - 0.10
			if gy - hr.x > 0.06:
				_add_plinth(inst, fp, gy - hr.x + 0.35, root_name)
		else:
			gy = _min_corner_y(sampler, wx, wz, half_footprint) - 0.16
	inst.transform = Transform3D(b, Vector3(wx, gy, wz))
	if warm_lamp:
		var omni := OmniLight3D.new()
		omni.name = "CompoundOilLamp"
		omni.light_color = Color(1.0, 0.68, 0.32)
		omni.light_energy = 1.15
		omni.omni_range = 7.5
		omni.shadow_enabled = false
		omni.position = Vector3(0.0, 1.85, 0.0)
		inst.add_child(omni)
	parent.add_child(inst)
	return inst


# The prototype's visible extent in its own frame (cached per root)
func _setpiece_footprint(root_name: String, proto: Node3D) -> AABB:
	if _setpiece_fp.has(root_name):
		return _setpiece_fp[root_name]
	var box := AABB()
	var first := true
	for n: Node in proto.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible:
			continue
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != proto:
			if cur is Node3D:
				xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		var a := xf * mi.mesh.get_aabb()
		box = a if first else box.merge(a)
		first = false
	if first:
		box = AABB(Vector3(-2.0, 0.0, -2.0), Vector3(4.0, 2.0, 4.0))
	_setpiece_fp[root_name] = box
	return box


# (lowest, highest) ground under a 5 x 5 grid over the footprint as placed
static func _footprint_range(sampler: RefCounted, fp: AABB, b: Basis, wx: float, wz: float) -> Vector2:
	if sampler == null:
		return Vector2(INF, INF)
	var lo := INF
	var hi := -INF
	for iz: int in 5:
		for ix: int in 5:
			var lp := Vector3(fp.position.x + fp.size.x * float(ix) / 4.0, 0.0, fp.position.z + fp.size.z * float(iz) / 4.0)
			var wp := b * lp
			var h := float(sampler.call("terrain_h", wx + wp.x, wz + wp.z))
			if is_finite(h):
				lo = minf(lo, h)
				hi = maxf(hi, h)
	return Vector2(lo, hi) if is_finite(lo) else Vector2(INF, INF)


# A footing under the piece's slab, down into the lowest ground of its footprint (basalt in the Twins, mudbrick in the Catch)
func _add_plinth(inst: Node3D, fp: AABB, depth: float, root_name: String) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "SeatPlinth"
	var bm := BoxMesh.new()
	bm.size = Vector3(maxf(fp.size.x - 0.04, 0.5), depth, maxf(fp.size.z - 0.04, 0.5))
	mi.mesh = bm
	mi.position = Vector3(fp.position.x + fp.size.x * 0.5, 0.06 - depth * 0.5, fp.position.z + fp.size.z * 0.5)
	var key := "tibasalt" if (root_name.begins_with("Twins") or root_name.begins_with("TwinsGodshearth")) else "mud_brick"
	if _mats.has(key):
		mi.material_override = _mats[key]
	else:
		var sm := StandardMaterial3D.new()
		sm.albedo_color = Color(0.20, 0.20, 0.22) if key == "tibasalt" else Color(0.55, 0.43, 0.32)
		sm.roughness = 0.92
		mi.material_override = sm
	inst.add_child(mi)


func place_hero_station(
	parent: Node3D,
	sampler: RefCounted,
	station_id: String,
	wx: float,
	wz: float,
	yaw_rad: float = 0.0,
	exact_y: float = NAN
) -> Node3D:
	var gy := exact_y if not is_nan(exact_y) else (_min_corner_y(sampler, wx, wz, 2.2) - 0.06)
	var xf := Transform3D(Basis(Vector3.UP, yaw_rad), Vector3(wx, gy, wz))
	var rig := KratorHeroStationRig.make(station_id, xf)
	if rig == null:
		return null
	rig.set("occupied", true)
	parent.add_child(rig)
	return rig


# ==============================================================================
# 2. PAN-CULTURAL TRADE CARGO STACKS (`res://data/props/trade/*.glb`)
# ==============================================================================

static func _get_trade_proto(key: String) -> Dictionary:
	if _trade_cache.has(key):
		return _trade_cache[key] as Dictionary
	var p := String(TRADE_PROP_PATHS.get(key, key))
	var abs_p := ProjectSettings.globalize_path(p)
	if not FileAccess.file_exists(abs_p) and not ResourceLoader.exists(p):
		return {}
	var root: Node3D = null
	if FileAccess.file_exists(abs_p + ".import"):
		var packed := load(p) as PackedScene
		if packed != null:
			root = packed.instantiate() as Node3D
	if root == null:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		preload("res://krator/glb_mips.gd").want(st)
		if doc.append_from_file(abs_p, st) == OK:
			preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
			root = doc.generate_scene(st) as Node3D
	if root == null:
		return {}
	_strip_collider_meshes(root)
	var min_y := INF
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null:
			continue
		var aabb := mi.mesh.get_aabb()
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != root:
			if cur is Node3D:
				xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		for cx: float in [aabb.position.x, aabb.position.x + aabb.size.x]:
			for cy: float in [aabb.position.y, aabb.position.y + aabb.size.y]:
				for cz: float in [aabb.position.z, aabb.position.z + aabb.size.z]:
					min_y = minf(min_y, (xf * Vector3(cx, cy, cz)).y)
	if not is_finite(min_y):
		min_y = 0.0
	var rec := {"proto": root, "min_y": min_y}
	_trade_cache[key] = rec
	return rec


func place_cargo_cluster(
	parent: Node3D,
	sampler: RefCounted,
	cargo_keys: Array,
	wx: float,
	wz: float,
	yaw_rad: float = 0.0,
	exact_y: float = NAN,
	on_pallet: bool = true
) -> Node3D:
	if cargo_keys.is_empty():
		return null
	var grp := Node3D.new()
	grp.name = "TradeCargoStage"
	var base_y := exact_y if not is_nan(exact_y) else _min_corner_y(sampler, wx, wz, 1.4)
	grp.transform = Transform3D(Basis(Vector3.UP, yaw_rad), Vector3(wx, base_y, wz))
	var deck_top := 0.0
	if on_pallet and _mats.has("weathered_wood"):
		var pallet := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(2.8, 0.22, 2.0)
		pallet.mesh = bm
		pallet.material_override = _mats["weathered_wood"]
		pallet.position = Vector3(0.0, 0.03, 0.0)
		grp.add_child(pallet)
		deck_top = 0.14
	var offsets := [
		Vector3(-0.76, 0.0, -0.44),
		Vector3(0.68, 0.0, -0.40),
		Vector3(-0.62, 0.0, 0.48),
		Vector3(0.72, 0.0, 0.46),
		Vector3(0.02, 0.0, 0.02),
	]
	for i: int in range(mini(cargo_keys.size(), offsets.size())):
		var rec := _get_trade_proto(String(cargo_keys[i]))
		if rec.is_empty():
			continue
		var inst := (rec["proto"] as Node3D).duplicate() as Node3D
		var min_y := float(rec["min_y"])
		var off: Vector3 = offsets[i]
		inst.transform = Transform3D(
			Basis(Vector3.UP, float(i) * 0.72 - 0.35),
			Vector3(off.x, deck_top - min_y, off.z)
		)
		grp.add_child(inst)
	parent.add_child(grp)
	return grp


# ==============================================================================
# 3. LIVE MOVING & HALTED CARAVANS + TWO-HORNS GUIDES & DROVERS
# ==============================================================================

func spawn_moving_convoy(
	parent: Node3D,
	sampler: RefCounted,
	presets: Array,
	waypoints_xz: Array,
	speed_mps: float = 1.25,
	spacing_m: float = 13.5,
	exact_ys: PackedFloat32Array = PackedFloat32Array(),
	lead_role: String = "two_horns_guide"
) -> int:
	if presets.is_empty() or waypoints_xz.size() < 2:
		return 0
	var sp := ensure_spawner(parent)
	var pts := PackedVector3Array()
	for i: int in range(waypoints_xz.size()):
		var wp: Vector2 = waypoints_xz[i]
		var wy := 0.0
		if i < exact_ys.size():
			wy = exact_ys[i]
		elif sampler != null:
			var th := float(sampler.call("terrain_h", wp.x, wp.y))
			var wh := float(sampler.call("water_h", wp.x, wp.y))
			wy = maxf(th, wh - 0.08)
		pts.append(Vector3(wp.x, wy, wp.y))

	# Subdivide long segments (>8 m) along terrain so beasts never chord beneath hillocks
	var draped := PackedVector3Array()
	for i: int in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var seg_d := a.distance_to(b)
		var steps := maxi(1, int(ceil(seg_d / 6.0)))
		var use_exact := (i + 1 < exact_ys.size())
		for s_i: int in range(steps):
			var u := float(s_i) / float(steps)
			var p := a.lerp(b, u)
			if not use_exact and sampler != null:
				var th2 := float(sampler.call("terrain_h", p.x, p.z))
				var wh2 := float(sampler.call("water_h", p.x, p.z))
				p.y = maxf(th2, wh2 - 0.08)
			draped.append(p)
	draped.append(pts[pts.size() - 1])

	var total_len := 0.0
	for i: int in range(draped.size() - 1):
		total_len += draped[i].distance_to(draped[i + 1])
	if total_len < 4.0:
		return 0

	var rigs: Array = []
	for idx: int in range(presets.size()):
		var rig := sp.spawn_hitched_rig(presets[idx])
		if rig.is_empty():
			continue
		var s0 := clampf(total_len * 0.42 - float(idx) * spacing_m, 1.0, total_len - 1.0)
		sp.pose_along_polyline(rig, draped, s0, speed_mps, 0.05)
		rigs.append({"rig": rig, "offset": float(idx) * spacing_m})

	var walker: Node3D = null
	if lead_role != "" and not rigs.is_empty():
		var lead_sample := KratorCaravanSpawner._sample_polyline(draped, clampf(total_len * 0.42 + 4.8, 0.5, total_len - 0.5), false)
		var lp := lead_sample["pos"] as Vector3
		var lt := lead_sample["tan"] as Vector3
		walker = spawn_guide_or_drover(parent, sampler, lead_role, lp.x, lp.z, atan2(lt.x, lt.z), lp.y)

	_convoys.append({
		"pts": draped,
		"total_len": total_len,
		"head_s": total_len * 0.42,
		"dir": 1.0,
		"speed_mps": speed_mps,
		"rigs": rigs,
		"lead_walker": walker,
	})
	return rigs.size()


func spawn_halted_caravan(
	parent: Node3D,
	sampler: RefCounted,
	presets: Array,
	wx: float,
	wz: float,
	radius_m: float = 9.5,
	yaw_rad: float = 0.0,
	exact_y: float = NAN,
	drover_role: String = "dasri_drover"
) -> int:
	if presets.is_empty():
		return 0
	var sp := ensure_spawner(parent)
	var placed := 0
	for i: int in range(presets.size()):
		var ang := yaw_rad + (TAU * float(i) / float(maxi(presets.size(), 1)))
		var bx := wx + cos(ang) * radius_m
		var bz := wz + sin(ang) * radius_m
		var by := exact_y if not is_nan(exact_y) else float(sampler.call("terrain_h", bx, bz))
		var tan_dir := Vector3(-sin(ang), 0.0, cos(ang)).normalized()
		var p0 := Vector3(bx - tan_dir.x * 4.5, by, bz - tan_dir.z * 4.5)
		var p1 := Vector3(bx + tan_dir.x * 4.5, by, bz + tan_dir.z * 4.5)
		if is_nan(exact_y) and sampler != null:
			p0.y = float(sampler.call("terrain_h", p0.x, p0.z))
			p1.y = float(sampler.call("terrain_h", p1.x, p1.z))
		var line := PackedVector3Array([p0, Vector3(bx, by, bz), p1])
		var rig := sp.spawn_hitched_rig(presets[i])
		if rig.is_empty():
			continue
		sp.pose_along_polyline(rig, line, 4.5, 0.0, 0.05)
		_halted_beasts.append({"rig": rig, "line": line, "phase": float(i) * 1.37})
		placed += 1
	if drover_role != "" and placed > 0:
		var gx := wx + cos(yaw_rad + 0.45) * (radius_m * 0.52)
		var gz := wz + sin(yaw_rad + 0.45) * (radius_m * 0.52)
		var gy := exact_y if not is_nan(exact_y) else float(sampler.call("terrain_h", gx, gz))
		spawn_guide_or_drover(parent, sampler, drover_role, gx, gz, yaw_rad + PI, gy)
	return placed


func spawn_guide_or_drover(
	parent: Node3D,
	sampler: RefCounted,
	role: String,
	wx: float,
	wz: float,
	yaw_rad: float = 0.0,
	exact_y: float = NAN
) -> Node3D:
	var fig := Node3D.new()
	fig.name = ("Caravaneer_" + role).validate_node_name()
	var gy := exact_y if not is_nan(exact_y) else float(sampler.call("terrain_h", wx, wz))
	fig.transform = Transform3D(Basis(Vector3.UP, yaw_rad), Vector3(wx, gy, wz))

	var cloak_mat: Material = _mats.get("indigo_cloak")
	var hood_mat: Material = _mats.get("felt_yurt")
	var has_split_horn_staff := false
	match role:
		"two_horns_guide":
			cloak_mat = _mats.get("goat_hair_black")
			hood_mat = _mats.get("ochre_cloak")
			has_split_horn_staff = true
		"dasri_drover":
			cloak_mat = _mats.get("indigo_cloak")
			hood_mat = _mats.get("gypsum_white")
		"yuni_merchant":
			cloak_mat = _mats.get("ochre_cloak")
			hood_mat = _mats.get("crimson_cloak")
		"xanadu_factor":
			cloak_mat = _mats.get("crimson_cloak")
			hood_mat = _mats.get("saffron_cloak")
		"white_gills_monk":
			cloak_mat = _mats.get("monk_salt_robe")
			hood_mat = _mats.get("monk_salt_robe")
		"arcology_diver":
			cloak_mat = _mats.get("saffron_cloak")
			hood_mat = _mats.get("bronze_aged")
		_:
			cloak_mat = _mats.get("ochre_cloak")

	# Boots & legs
	for sx: float in [-0.11, 0.11]:
		var leg := MeshInstance3D.new()
		var lc := CylinderMesh.new()
		lc.top_radius = 0.075
		lc.bottom_radius = 0.065
		lc.height = 0.84
		leg.mesh = lc
		leg.material_override = _mats.get("weathered_wood")
		leg.position = Vector3(sx, 0.42, 0.0)
		fig.add_child(leg)

	# Full desert/alpine travel cloak
	var robe := MeshInstance3D.new()
	var rc := CylinderMesh.new()
	rc.top_radius = 0.21
	rc.bottom_radius = 0.34
	rc.height = 1.12
	rc.radial_segments = 12
	robe.mesh = rc
	robe.material_override = cloak_mat
	robe.position = Vector3(0.0, 1.02, 0.0)
	fig.add_child(robe)

	# Shoulder mantle
	var mantle := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.27
	sm.height = 0.34
	mantle.mesh = sm
	mantle.material_override = hood_mat
	mantle.position = Vector3(0.0, 1.46, 0.0)
	fig.add_child(mantle)

	# Head + turban/felt cap + brass alkali dust goggles
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.115
	hm.height = 0.24
	head.mesh = hm
	head.material_override = _mats.get("skin_tan")
	head.position = Vector3(0.0, 1.67, 0.0)
	fig.add_child(head)

	var turban := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.065
	tm.outer_radius = 0.145
	turban.mesh = tm
	turban.material_override = hood_mat
	turban.position = Vector3(0.0, 1.74, -0.01)
	fig.add_child(turban)

	for gx_off: float in [-0.045, 0.045]:
		var gog := MeshInstance3D.new()
		var gm := CylinderMesh.new()
		gm.top_radius = 0.028
		gm.bottom_radius = 0.028
		gm.height = 0.03
		gog.mesh = gm
		gog.material_override = _mats.get("bronze_aged")
		gog.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		gog.position = Vector3(gx_off, 1.68, 0.105)
		fig.add_child(gog)

	# Ferruleshod Split-Horn Guide Staff (canonical Dalil al-Qaranayn emblem) or drover staff
	var staff := MeshInstance3D.new()
	var st_c := CylinderMesh.new()
	st_c.top_radius = 0.022
	st_c.bottom_radius = 0.020
	st_c.height = 1.88
	staff.mesh = st_c
	staff.material_override = _mats.get("weathered_wood")
	staff.position = Vector3(0.28, 0.94, 0.10)
	fig.add_child(staff)

	if has_split_horn_staff:
		for sgn: float in [-1.0, 1.0]:
			var horn := MeshInstance3D.new()
			var hc := CylinderMesh.new()
			hc.top_radius = 0.006
			hc.bottom_radius = 0.026
			hc.height = 0.30
			horn.mesh = hc
			horn.material_override = _mats.get("horn_keratin")
			horn.position = Vector3(0.28 + sgn * 0.065, 1.97, 0.10)
			horn.rotation = Vector3(0.10, 0.0, -sgn * 0.48)
			fig.add_child(horn)

	parent.add_child(fig)
	return fig


# ==============================================================================
# 4. ENDEMIC WILD FAUNA + GIANT BOWL PRAYING MANTIS & TWINS CINDER-VIPER
# ==============================================================================

func spawn_wild_fauna(
	parent: Node3D,
	sampler: RefCounted,
	species_key: String,
	wx: float,
	wz: float,
	yaw_rad: float = 0.0,
	roam_r: float = 5.5,
	exact_y: float = NAN,
	fly_alt: float = 0.0
) -> Node3D:
	var sp := ensure_spawner(parent)
	var rec := sp.spawn_fauna(species_key, [])
	if rec.is_empty():
		return null
	var root := rec["root"] as Node3D
	parent.add_child(root)
	var flying := bool(rec.get("flying", false)) or fly_alt > 0.5
	var base_y := exact_y if not is_nan(exact_y) else float(sampler.call("terrain_h", wx, wz))
	if not is_nan(exact_y):
		pass
	elif sampler != null:
		var wh := float(sampler.call("water_h", wx, wz))
		if species_key in ["abyss_flamingo", "vapora_wader"]:
			base_y = maxf(base_y, wh - 0.14)
		else:
			base_y = maxf(base_y, wh)
	var y0 := base_y + (fly_alt if flying else 0.0)
	root.transform = Transform3D(Basis(Vector3.UP, yaw_rad), Vector3(wx, y0, wz))
	var ap := rec.get("anim_player") as AnimationPlayer
	if ap != null:
		var clip := "fly" if (flying and ap.has_animation("fly")) else (str(rec.get("move_clip", "walk")) if roam_r > 1.0 else str(rec.get("idle_clip", "idle_graze")))
		if clip != "" and ap.has_animation(clip):
			ap.play(clip)
			ap.advance(fposmod(absf(wx * 0.13 + wz * 0.07), 1.8))

	if not species_anchors.has(species_key):
		species_anchors[species_key] = Vector3(wx, y0, wz)

	_wild_units.append({
		"species": species_key,
		"root": root,
		"ap": ap,
		"cx": wx,
		"cz": wz,
		"exact_y": exact_y,
		"fly_alt": fly_alt,
		"flying": flying,
		"roam_r": roam_r,
		"phase": absf(wx * 0.037 + wz * 0.053),
		"speed": (0.75 if flying else 0.28),
	})
	return root


func spawn_giant_bowl_mantis(
	parent: Node3D,
	sampler: RefCounted,
	wx: float,
	wz: float,
	yaw_rad: float = 0.0,
	scale_f: float = 1.0
) -> Node3D:
	var root := Node3D.new()
	root.name = "Fauna_bowl_giant_praying_mantis"
	var gy := float(sampler.call("terrain_h", wx, wz)) if sampler != null else 0.0
	root.transform = Transform3D(Basis(Vector3.UP, yaw_rad).scaled(Vector3.ONE * scale_f), Vector3(wx, gy, wz))

	var chitin: Material = _mats.get("mantis_chitin")
	var wing_m: Material = _mats.get("mantis_ochre_wing")
	var spine_m: Material = _mats.get("mantis_spine")

	# Segmented recurved abdomen + folded leaf-veined tegmina wings (`1.15 m` body length!)
	var abd := MeshInstance3D.new()
	var am := CapsuleMesh.new()
	am.radius = 0.14
	am.height = 0.68
	abd.mesh = am
	abd.material_override = chitin
	abd.position = Vector3(0.0, 0.34, -0.28)
	abd.rotation_degrees = Vector3(72.0, 0.0, 0.0)
	root.add_child(abd)

	for sgn: float in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		var wm := BoxMesh.new()
		wm.size = Vector3(0.13, 0.04, 0.66)
		wing.mesh = wm
		wing.material_override = wing_m
		wing.position = Vector3(sgn * 0.07, 0.43, -0.24)
		wing.rotation = Vector3(-0.22, sgn * 0.06, sgn * -0.18)
		root.add_child(wing)

	# Upright fluted prothorax shield (`48 cm` stalking column)
	var thorax := MeshInstance3D.new()
	var thm := CylinderMesh.new()
	thm.top_radius = 0.055
	thm.bottom_radius = 0.072
	thm.height = 0.48
	thorax.mesh = thm
	thorax.material_override = chitin
	thorax.position = Vector3(0.0, 0.62, 0.14)
	thorax.rotation_degrees = Vector3(-32.0, 0.0, 0.0)
	root.add_child(thorax)

	# Pivoting triangular head + 3D glossy compound eyes + dark pseudopupils + antennae
	var head_piv := Node3D.new()
	head_piv.name = "HeadPivot"
	head_piv.position = Vector3(0.0, 0.84, 0.28)
	root.add_child(head_piv)

	var head := MeshInstance3D.new()
	var hmesh := PrismMesh.new()
	hmesh.size = Vector3(0.18, 0.16, 0.11)
	head.mesh = hmesh
	head.material_override = chitin
	head.rotation_degrees = Vector3(180.0, 0.0, 0.0)
	head_piv.add_child(head)

	for sgn: float in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.052
		em.height = 0.104
		eye.mesh = em
		eye.material_override = _mats.get("eye_compound")
		eye.position = Vector3(sgn * 0.088, 0.03, 0.03)
		head_piv.add_child(eye)

		var pup := MeshInstance3D.new()
		var pm := SphereMesh.new()
		pm.radius = 0.021
		pm.height = 0.042
		pup.mesh = pm
		pup.material_override = _mats.get("eye_pupil")
		pup.position = Vector3(sgn * 0.105, 0.034, 0.066)
		head_piv.add_child(pup)

		var ant := MeshInstance3D.new()
		var antm := CylinderMesh.new()
		antm.top_radius = 0.003
		antm.bottom_radius = 0.008
		antm.height = 0.42
		ant.mesh = antm
		ant.material_override = spine_m
		ant.position = Vector3(sgn * 0.05, 0.24, 0.12)
		ant.rotation = Vector3(-0.52, 0.0, -sgn * 0.24)
		head_piv.add_child(ant)

	# 4 grounded cursorial walking legs (`y = 0.0` tarsus contact!)
	for pair_z: Array in [[-0.04, 0.40], [-0.26, 0.34]]:
		var pz := float(pair_z[0])
		var py := float(pair_z[1])
		for sgn: float in [-1.0, 1.0]:
			var femur := MeshInstance3D.new()
			var fm := CylinderMesh.new()
			fm.top_radius = 0.022
			fm.bottom_radius = 0.018
			fm.height = 0.42
			femur.mesh = fm
			femur.material_override = spine_m
			femur.position = Vector3(sgn * 0.22, py + 0.06, pz)
			femur.rotation = Vector3(0.0, 0.0, -sgn * 0.88)
			root.add_child(femur)

			var tibia := MeshInstance3D.new()
			var tbm := CylinderMesh.new()
			tbm.top_radius = 0.016
			tbm.bottom_radius = 0.010
			tbm.height = 0.52
			tibia.mesh = tbm
			tibia.material_override = chitin
			tibia.position = Vector3(sgn * 0.42, 0.23, pz)
			tibia.rotation = Vector3(0.0, 0.0, sgn * 0.26)
			root.add_child(tibia)

	# 2 articulated spined raptorial forelegs ("praying" strike blades)
	var forearms: Array[Node3D] = []
	for sgn: float in [-1.0, 1.0]:
		var rpiv := Node3D.new()
		rpiv.position = Vector3(sgn * 0.075, 0.74, 0.22)
		root.add_child(rpiv)

		var coxa := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.026
		cm.bottom_radius = 0.022
		cm.height = 0.28
		coxa.mesh = cm
		coxa.material_override = chitin
		coxa.position = Vector3(sgn * 0.04, -0.10, 0.10)
		coxa.rotation_degrees = Vector3(48.0, 0.0, -sgn * 14.0)
		rpiv.add_child(coxa)

		var blade := MeshInstance3D.new()
		var blm := BoxMesh.new()
		blm.size = Vector3(0.036, 0.34, 0.078)
		blade.mesh = blm
		blade.material_override = spine_m
		blade.position = Vector3(sgn * 0.06, -0.05, 0.24)
		blade.rotation_degrees = Vector3(-36.0, 0.0, 0.0)
		rpiv.add_child(blade)
		forearms.append(rpiv)

	parent.add_child(root)
	if not species_anchors.has("bowl_giant_praying_mantis"):
		species_anchors["bowl_giant_praying_mantis"] = Vector3(wx, gy, wz)
	_mantises.append({"root": root, "head": head_piv, "forearms": forearms, "phase": absf(wx * 0.09 + wz * 0.05)})
	return root


func spawn_cinder_viper(
	parent: Node3D,
	sampler: RefCounted,
	wx: float,
	wz: float,
	yaw_rad: float = 0.0,
	exact_y: float = NAN
) -> Node3D:
	var root := Node3D.new()
	root.name = "Fauna_twins_cinder_viper"
	var gy := exact_y if not is_nan(exact_y) else (float(sampler.call("terrain_h", wx, wz)) if sampler != null else 0.0)
	root.transform = Transform3D(Basis(Vector3.UP, yaw_rad), Vector3(wx, gy, wz))

	var sc_mat: Material = _mats.get("viper_scales")
	var band_mat: Material = _mats.get("viper_sulfur_band")
	# Coiled body rings flush on warm sinter slab
	var radii := [0.34, 0.24, 0.15]
	for idx: int in range(radii.size()):
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		var r_out := float(radii[idx])
		tm.outer_radius = r_out
		tm.inner_radius = maxf(0.03, r_out - 0.09)
		ring.mesh = tm
		ring.material_override = sc_mat if (idx % 2 == 0) else band_mat
		ring.position = Vector3(0.0, 0.045 + float(idx) * 0.042, 0.0)
		root.add_child(ring)

	# Raised S-neck + triangular viper head + 3D glossy amber gaze eyes
	var neck_piv := Node3D.new()
	neck_piv.position = Vector3(0.0, 0.14, 0.06)
	root.add_child(neck_piv)

	var neck := MeshInstance3D.new()
	var nm := CylinderMesh.new()
	nm.top_radius = 0.034
	nm.bottom_radius = 0.046
	nm.height = 0.24
	neck.mesh = nm
	neck.material_override = sc_mat
	neck.position = Vector3(0.0, 0.11, 0.06)
	neck.rotation_degrees = Vector3(-24.0, 0.0, 0.0)
	neck_piv.add_child(neck)

	var head := MeshInstance3D.new()
	var hm := PrismMesh.new()
	hm.size = Vector3(0.11, 0.13, 0.065)
	head.mesh = hm
	head.material_override = band_mat
	head.position = Vector3(0.0, 0.23, 0.14)
	head.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	neck_piv.add_child(head)

	for sgn: float in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.017
		em.height = 0.034
		eye.mesh = em
		eye.material_override = _mats.get("eye_compound")
		eye.position = Vector3(sgn * 0.038, 0.248, 0.155)
		neck_piv.add_child(eye)

		var pup := MeshInstance3D.new()
		var pm := SphereMesh.new()
		pm.radius = 0.008
		pm.height = 0.016
		pup.mesh = pm
		pup.material_override = _mats.get("eye_pupil")
		pup.position = Vector3(sgn * 0.047, 0.250, 0.167)
		neck_piv.add_child(pup)

	parent.add_child(root)
	if not species_anchors.has("twins_cinder_viper"):
		species_anchors["twins_cinder_viper"] = Vector3(wx, gy, wz)
	_vipers.append({"root": root, "neck": neck_piv, "phase": absf(wx * 0.11 + wz * 0.07)})
	return root


# ==============================================================================
# 5. 1K-PBR VERNACULAR ARCHITECTURE & GEOTHERMAL / QADAL PLUMES
# ==============================================================================

func build_vernacular_structure(
	parent: Node3D,
	sampler: RefCounted,
	kind: String,
	wx: float,
	wz: float,
	yaw_rad: float = 0.0,
	scale_f: float = 1.0,
	exact_y: float = NAN
) -> Node3D:
	var half_fp := 5.2 * scale_f
	var gy := exact_y if not is_nan(exact_y) else (_min_corner_y(sampler, wx, wz, half_fp) - 0.22)
	var grp := Node3D.new()
	grp.name = ("Vernacular_" + kind).validate_node_name()
	grp.transform = Transform3D(Basis(Vector3.UP, yaw_rad).scaled(Vector3.ONE * scale_f), Vector3(wx, gy, wz))

	match kind:
		"iziz_qasr_tower":
			# Battered mudbrick defensive oasis qasr with parapet merlons & timber viga drains (Kolli rival compounds)
			_add_box(grp, Vector3(9.4, 1.0, 9.4), Vector3(0.0, 0.3, 0.0), _mats["ochre_ashlar"])
			var body := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.bottom_radius = 4.6
			cm.top_radius = 3.8
			cm.height = 10.5
			cm.radial_segments = 4
			body.mesh = cm
			body.material_override = _mats["mud_brick"]
			body.rotation_degrees = Vector3(0.0, 45.0, 0.0)
			body.position = Vector3(0.0, 5.8, 0.0)
			grp.add_child(body)
			_add_box(grp, Vector3(5.6, 0.55, 5.6), Vector3(0.0, 11.1, 0.0), _mats["gypsum_white"])
			for mx: float in [-2.3, 0.0, 2.3]:
				for mz: float in [-2.3, 2.3]:
					_add_box(grp, Vector3(0.65, 0.85, 0.45), Vector3(mx, 11.75, mz), _mats["mud_plaster"])
			for vx: float in [-1.8, -0.6, 0.6, 1.8]:
				_add_box(grp, Vector3(0.18, 0.18, 6.6), Vector3(vx, 7.6, 0.0), _mats["weathered_wood"])

		"dasri_zabur_courtyard":
			# Coursed zabur earth courtyard house with white gypsum geometric frieze & walled palm court (Mantis / Jabal Solta)
			_add_box(grp, Vector3(13.5, 0.9, 11.5), Vector3(0.0, 0.25, 0.0), _mats["ochre_ashlar"])
			_add_box(grp, Vector3(8.2, 6.4, 5.4), Vector3(-2.2, 3.8, -2.6), _mats["mud_plaster"])
			_add_box(grp, Vector3(8.45, 0.72, 5.65), Vector3(-2.2, 6.4, -2.6), _mats["gypsum_white"])
			# Courtyard enclosure walls + shaded timber portico
			_add_box(grp, Vector3(13.0, 2.8, 0.55), Vector3(0.0, 1.9, 5.3), _mats["mud_brick"])
			_add_box(grp, Vector3(0.55, 2.8, 10.8), Vector3(6.2, 1.9, 0.0), _mats["mud_brick"])
			_add_box(grp, Vector3(0.55, 2.8, 10.8), Vector3(-6.2, 1.9, 0.0), _mats["mud_brick"])
			_add_box(grp, Vector3(4.6, 0.24, 3.4), Vector3(3.4, 3.4, -2.2), _mats["weathered_wood"])
			for px: float in [1.5, 5.2]:
				_add_box(grp, Vector3(0.26, 3.2, 0.26), Vector3(px, 1.8, -0.7), _mats["weathered_wood"])

		"yuni_buttressed_dome":
			# Earth-buttressed squat domed Yuni factor shrine / warehouse (Mantis / Lasso)
			_add_box(grp, Vector3(10.6, 1.0, 10.6), Vector3(0.0, 0.3, 0.0), _mats["tibasalt"])
			_add_box(grp, Vector3(8.4, 4.6, 8.4), Vector3(0.0, 2.9, 0.0), _mats["mud_plaster"])
			for ang_i: int in range(4):
				var b_ang := float(ang_i) * PI * 0.5
				var bx_o := cos(b_ang) * 4.5
				var bz_o := sin(b_ang) * 4.5
				_add_box(grp, Vector3(1.8, 3.8, 1.8), Vector3(bx_o, 2.4, bz_o), _mats["mud_brick"])
			var dome := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 3.7
			sm.height = 4.2
			sm.is_hemisphere = true
			dome.mesh = sm
			dome.material_override = _mats["gypsum_white"]
			dome.position = Vector3(0.0, 5.1, 0.0)
			grp.add_child(dome)
			_add_box(grp, Vector3(0.32, 1.2, 0.32), Vector3(0.0, 7.6, 0.0), _mats["copper_patina"])

		"izani_windcatcher_house":
			# Dressed ochre-sandstone ashlar merchant house with tall 4-way badgir wind-tower & patinated copper louvers (Mantis / Oasis / Lasso)
			_add_box(grp, Vector3(10.0, 1.0, 8.6), Vector3(0.0, 0.3, 0.0), _mats["tibasalt"])
			_add_box(grp, Vector3(9.2, 6.8, 7.8), Vector3(0.0, 4.1, 0.0), _mats["ochre_ashlar"])
			_add_box(grp, Vector3(3.1, 5.6, 3.1), Vector3(2.2, 10.1, -1.6), _mats["ochre_ashlar"])
			_add_box(grp, Vector3(3.45, 0.42, 3.45), Vector3(2.2, 13.0, -1.6), _mats["copper_patina"])
			for lx: float in [-0.7, 0.7]:
				_add_box(grp, Vector3(0.18, 2.6, 2.8), Vector3(2.2 + lx, 11.2, -1.6), _mats["weathered_wood"])

		"dasri_black_bayt_tent":
			# Multi-pole black goat-hair bayt al-sha'r nomad pavilion + guy stakes (Bowl Steppe & Stair campground)
			var roof := MeshInstance3D.new()
			var pm := PrismMesh.new()
			pm.size = Vector3(8.8, 1.45, 4.8)
			roof.mesh = pm
			roof.material_override = _mats["goat_hair_black"]
			roof.position = Vector3(0.0, 2.35, 0.0)
			grp.add_child(roof)
			_add_box(grp, Vector3(8.4, 1.65, 0.14), Vector3(0.0, 0.95, -2.25), _mats["goat_hair_black"])
			# The prism's ridge runs along z at x = 0 and its eaves fall to x = +-4.4: side poles stop under the
			# slope (its underside is 1.95 m at x = +-3.4), the ridge poles carry it at 3.0 m.
			for pz: float in [-1.9, 0.0, 1.9]:
				for px: float in [-3.4, 3.4]:
					_add_box(grp, Vector3(0.13, 1.88, 0.13), Vector3(px, 0.94, pz), _mats["weathered_wood"])
				_add_box(grp, Vector3(0.15, 3.0, 0.15), Vector3(0.0, 1.5, pz), _mats["weathered_wood"])
			_add_box(grp, Vector3(6.4, 0.08, 3.2), Vector3(0.0, 0.24, 0.4), _mats["crimson_cloak"])

		"twins_felt_yurt":
			# Round tarred-felt alpine caravan ger pitched under Brazier pocket-hearth parasols
			var wall := MeshInstance3D.new()
			var wc := CylinderMesh.new()
			wc.top_radius = 2.7
			wc.bottom_radius = 2.8
			wc.height = 1.85
			wc.radial_segments = 18
			wall.mesh = wc
			wall.material_override = _mats["felt_yurt"]
			wall.position = Vector3(0.0, 1.05, 0.0)
			grp.add_child(wall)
			var cone := MeshInstance3D.new()
			var cc := CylinderMesh.new()
			cc.top_radius = 0.45
			cc.bottom_radius = 2.82
			cc.height = 1.25
			cc.radial_segments = 18
			cone.mesh = cc
			cone.material_override = _mats["felt_yurt"]
			cone.position = Vector3(0.0, 2.58, 0.0)
			grp.add_child(cone)
			_add_box(grp, Vector3(1.05, 1.65, 0.22), Vector3(0.0, 0.95, 2.72), _mats["weathered_wood"])

		"soleri_hill_terrace":
			# Dead board-formed cyclopean concrete apse & rib-buttressed terrace shell of *The Hill*'s 111 empty tiers above Stair
			_add_box(grp, Vector3(26.0, 8.5, 14.0), Vector3(0.0, 3.6, 0.0), _mats["soleri_concrete"])
			var apse := MeshInstance3D.new()
			var ac := CylinderMesh.new()
			ac.top_radius = 6.8
			ac.bottom_radius = 7.4
			ac.height = 9.6
			ac.radial_segments = 16
			apse.mesh = ac
			apse.material_override = _mats["soleri_concrete"]
			apse.position = Vector3(0.0, 4.4, 2.0)
			grp.add_child(apse)
			for rx: float in [-10.5, -5.2, 5.2, 10.5]:
				_add_box(grp, Vector3(1.3, 9.8, 3.2), Vector3(rx, 4.3, 6.2), _mats["soleri_concrete"])

	parent.add_child(grp)
	return grp


static func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func build_steam_or_flame_plume(
	parent: Node3D,
	wx: float,
	wy: float,
	wz: float,
	kind: String = "steam",
	height_m: float = 6.5,
	radius_m: float = 1.5
) -> Node3D:
	var root := Node3D.new()
	root.name = ("Plume_" + kind).validate_node_name()
	root.position = Vector3(wx, wy, wz)

	if kind == "qadal_blue_flame":
		for i: int in range(2):
			var fl := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.03
			cm.bottom_radius = radius_m * (0.65 if i == 0 else 0.38)
			cm.height = height_m * (1.0 if i == 0 else 0.72)
			cm.radial_segments = 10
			fl.mesh = cm
			fl.material_override = _mats.get("qadal_flame")
			fl.position = Vector3(0.0, cm.height * 0.48, 0.0)
			root.add_child(fl)
		var lgt := OmniLight3D.new()
		lgt.light_color = Color(0.28, 0.66, 1.0)
		lgt.light_energy = 1.25
		lgt.omni_range = 6.0
		lgt.shadow_enabled = false
		lgt.position = Vector3(0.0, 0.65, 0.0)
		root.add_child(lgt)
	elif kind == "cave_sun_shaft":
		var beam := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = radius_m * 0.52
		bm.bottom_radius = radius_m * 1.35
		bm.height = height_m
		bm.radial_segments = 16
		beam.mesh = bm
		beam.material_override = _mats.get("sun_shaft")
		beam.position = Vector3(0.0, -height_m * 0.5, 0.0)
		beam.rotation_degrees = Vector3(8.0, 0.0, -6.0)
		root.add_child(beam)
	else:
		var mat_use: Material = _mats.get("sulfur_plume" if kind == "sulfur_fume" else "steam_plume")
		for k: int in range(5):
			var frac := float(k) / 4.0
			var w := radius_m * (1.7 + frac * 1.65)
			var h := height_m * (0.46 + frac * 0.24)
			for cross: int in range(2):
				var card := MeshInstance3D.new()
				var qm := QuadMesh.new()
				qm.size = Vector2(w, h)
				card.mesh = qm
				card.material_override = mat_use
				card.position = Vector3(float(k) * 0.22 - 0.35, frac * (height_m * 0.72) + h * 0.36, sin(float(k) * 1.4) * 0.18)
				card.rotation = Vector3(0.08 * sin(float(k + cross)), float(k) * 0.72 + float(cross) * (PI * 0.5), 0.06 * cos(float(k)))
				root.add_child(card)

	parent.add_child(root)
	_plumes.append({"root": root, "kind": kind, "base_y": wy, "phase": absf(wx * 0.07 + wz * 0.11)})
	return root


# ==============================================================================
# 6. PER-FRAME LIVE CARAVAN, FAUNA & GEOTHERMAL ANIMATION STEP
# ==============================================================================

## every beast and cart of its caravans, and whoever walks ahead of one: what a test looks for on the station's ground
func caravan_nodes() -> Array[Node3D]:
	var out: Array[Node3D] = []
	var rigs: Array = _halted_beasts.map(func(hb: Dictionary) -> Dictionary: return hb["rig"])
	for cv: Dictionary in _convoys:
		rigs.append_array((cv["rigs"] as Array).map(func(r: Dictionary) -> Dictionary: return r["rig"]))
		if cv.get("lead_walker") != null and is_instance_valid(cv["lead_walker"]):
			out.append(cv["lead_walker"])
	for rig: Dictionary in rigs:
		for part: String in ["beast_root", "beast2_root", "trailer_root"]:
			if rig.get(part) != null and is_instance_valid(rig[part]):
				out.append(rig[part])
	return out


func step(dt: float, sampler: RefCounted, _cam_pos: Vector3) -> void:
	if dt <= 0.0:
		return
	_clock += dt
	var sp := _spawner as KratorCaravanSpawner

	# 1. Advance moving hitched caravan convoys along terrain-draped trails
	if sp != null and is_instance_valid(sp):
		for cv_v: Variant in _convoys:
			var cv := cv_v as Dictionary
			var pts := cv["pts"] as PackedVector3Array
			var total := float(cv["total_len"])
			var spd := float(cv["speed_mps"])
			var dir := float(cv["dir"])
			var head_s := float(cv["head_s"]) + dir * spd * dt
			if head_s >= total - 4.0:
				head_s = total - 4.0
				dir = -1.0
			elif head_s <= 24.0 and total > 36.0:
				head_s = 24.0
				dir = 1.0
			cv["head_s"] = head_s
			cv["dir"] = dir
			var rigs: Array = cv["rigs"]
			for r_rec_v: Variant in rigs:
				var r_rec := r_rec_v as Dictionary
				var s_i := clampf(head_s - dir * float(r_rec["offset"]), 0.5, total - 0.5)
				sp.pose_along_polyline(r_rec["rig"] as Dictionary, pts, s_i, spd * dir, dt)
			var walker := cv.get("lead_walker") as Node3D
			if walker != null and is_instance_valid(walker):
				var ws := clampf(head_s + dir * 4.6, 0.4, total - 0.4)
				var smp := KratorCaravanSpawner._sample_polyline(pts, ws, false)
				var wp := smp["pos"] as Vector3
				var wt := (smp["tan"] as Vector3) * dir
				walker.transform = Transform3D(Basis(Vector3.UP, atan2(wt.x, wt.z)), wp)      # (a child of the station's root, as the track is)

		# 2. Advance idle grazing clips on halted oasis/campground caravans
		for hb_v: Variant in _halted_beasts:
			var hb := hb_v as Dictionary
			var rig := hb["rig"] as Dictionary
			var beast := rig.get("beast", {}) as Dictionary
			var ap := beast.get("anim_player") as AnimationPlayer
			if ap != null and is_instance_valid(ap):
				ap.advance(dt * 0.85)

	# 3. Advance wild endemic fauna patrols / soaring paths
	for wu_v: Variant in _wild_units:
		var wu := wu_v as Dictionary
		var root := wu["root"] as Node3D
		if root == null or not is_instance_valid(root):
			continue
		var ap2 := wu.get("ap") as AnimationPlayer
		if ap2 != null and is_instance_valid(ap2):
			ap2.advance(dt)
		var rr := float(wu["roam_r"])
		if rr > 0.8:
			var ph := float(wu["phase"]) + _clock * (float(wu["speed"]) / maxf(rr, 2.0))
			var nx := float(wu["cx"]) + cos(ph) * rr
			var nz := float(wu["cz"]) + sin(ph * 0.85) * rr
			var dx := -sin(ph) * rr
			var dz := cos(ph * 0.85) * rr * 0.85
			var ny := float(wu["exact_y"])
			if is_nan(ny) and sampler != null:
				ny = maxf(float(sampler.call("terrain_h", nx, nz)), float(sampler.call("water_h", nx, nz)) - 0.12)
			if bool(wu["flying"]):
				ny += float(wu["fly_alt"]) + sin(_clock * 1.4 + float(wu["phase"])) * 0.65
			root.transform = Transform3D(Basis(Vector3.UP, atan2(dx, dz)), Vector3(nx, ny, nz))

	# 4. Predatory sway on Giant Bowl Praying Mantises & Twins Cinder-Vipers
	for mn_v: Variant in _mantises:
		var mn := mn_v as Dictionary
		var head := mn.get("head") as Node3D
		if head != null and is_instance_valid(head):
			head.rotation.y = sin(_clock * 1.15 + float(mn["phase"])) * 0.28
		var arms: Array = mn.get("forearms", [])
		for ai: int in range(arms.size()):
			var arm := arms[ai] as Node3D
			if arm != null and is_instance_valid(arm):
				arm.rotation.x = sin(_clock * 1.6 + float(mn["phase"]) + float(ai) * 0.8) * 0.12

	for vp_v: Variant in _vipers:
		var vp := vp_v as Dictionary
		var neck := vp.get("neck") as Node3D
		if neck != null and is_instance_valid(neck):
			neck.rotation.y = sin(_clock * 1.4 + float(vp["phase"])) * 0.22

	# 5. Gentle steam/flame breathing
	for pl_v: Variant in _plumes:
		var pl := pl_v as Dictionary
		var proot := pl.get("root") as Node3D
		if proot == null or not is_instance_valid(proot):
			continue
		var k := String(pl["kind"])
		var ph2 := _clock * 2.1 + float(pl["phase"])
		if k == "qadal_blue_flame":
			proot.scale = Vector3(1.0 + sin(ph2 * 3.1) * 0.08, 1.0 + cos(ph2 * 3.7) * 0.14, 1.0 + cos(ph2 * 2.9) * 0.08)
		elif k != "cave_sun_shaft":
			proot.scale = Vector3(1.0 + sin(ph2 * 0.7) * 0.09, 1.0 + cos(ph2 * 0.6) * 0.07, 1.0 + cos(ph2 * 0.8) * 0.09)
