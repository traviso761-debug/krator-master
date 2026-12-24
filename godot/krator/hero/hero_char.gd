extends Node3D
# The hero: a MakeHuman body in simulated clothes, for close shots and the player's own figure.
#   const HeroChar := preload("res://krator/hero/hero_char.gd")
#   var h := HeroChar.new(); add_child(h); h.build({"land": true})
#   for m in h.materials: HeroLight.bind(m, L)            # land: lit by hero_light.gd; without it the engine's ambient and fog
#   h.stand(ground_height, ground_normal)                 # Callables (x, z) in the world; without them he walks on y = 0
#   h.drive(dt, velocity, yaw)                            # every frame: the world velocity, and the way he faces (0 is +z)
# His place in the world is this node's: the caller moves it. `wind` is the weather, metres a second.
#   h.build({"body": {"body": "mpfb_female", "morph": {"height": -0.5, "weight": 1.0}}})      # on another build, clothes and all: a
#       character record (krator/character/kchar.gd), of which its body, sliders and ancestry count; hero_fit.gd refits him. A
#       woman has no beard, unless "beard": true is asked for
# Baked by tools/hero_cloth (clothes, hair, leather, export.py) and tools/hero_motion (gaits). His look follows the owner's brief
# for the Izani: a verdigris wool tunica with woven bands, slate braccae, oiled boots, a sun-orange focale.

const Pack := preload("res://krator/hero/hero_pack.gd")
const Motion := preload("res://krator/hero/hero_motion.gd")
const Weave := preload("res://krator/hero/hero_weave.gd")
const Fit := preload("res://krator/hero/hero_fit.gd")
const DIR := "res://data/hero/char/"
const CLOTH := preload("res://shaders/hero/hero_cloth.gdshader")
const SKIN := preload("res://shaders/hero/hero_skin.gdshader")
const EYE := preload("res://shaders/hero/hero_eye.gdshader")
const HAIR := preload("res://shaders/hero/hero_hair.gdshader")
const LEATHER := preload("res://shaders/hero/hero_leather.gdshader")

# what each garment is made of (colours sRGB)
const STUFF := {
	"braccae": {"kind": 1, "weave": "wool", "weave_m": 0.15, "weave_k": 0.45, "dye": Color("5c6670"), "faded": Color("87909a"), "sheen": Vector3(0.010, 0.011, 0.013), "sheen_r": 0.40, "wrap": 0.09, "thin": 0.0, "wave": 0.042, "wave_k": 0.20, "gate": Vector2(0.07, 0.36), "dusty": 0.75},
	"tunica": {"kind": 0, "weave": "wool", "weave_m": 0.14, "weave_k": 0.42, "dye": Color("4a685f"), "faded": Color("7a958a"), "sheen": Vector3(0.015, 0.018, 0.016), "sheen_r": 0.42, "wrap": 0.12, "thin": 0.045, "thin_col": Vector3(0.75, 1.0, 0.55), "wave": 0.040, "wave_k": 0.13, "gate": Vector2(0.20, 0.60), "dusty": 0.45},
	"focale": {"kind": 2, "weave": "felt", "weave_m": 0.16, "weave_k": 0.45, "dye": Color("b5541c"), "faded": Color("cd8447"), "sheen": Vector3(0.026, 0.017, 0.010), "sheen_r": 0.45, "wrap": 0.16, "thin": 0.07, "thin_col": Vector3(1.0, 0.36, 0.08), "wave": 0.028, "wave_k": 0.13, "dusty": 0.0},
	"lacinia": {"kind": 3, "weave": "felt", "weave_m": 0.16, "weave_k": 0.45, "dye": Color("b5541c"), "faded": Color("cd8447"), "sheen": Vector3(0.026, 0.017, 0.010), "sheen_r": 0.45, "wrap": 0.16, "thin": 0.08, "thin_col": Vector3(1.0, 0.36, 0.08), "wave": 0.028, "wave_k": 0.12, "dusty": 0.0},
}
# how readily each swings when wind or a change of pace pushes it: Hz, damping, how much
const SWING := {"braccae": [3.4, 0.5, 0.7], "tunica": [2.3, 0.30, 1.0], "focale": [3.0, 0.5, 0.8], "lacinia": [1.7, 0.24, 1.0]}


const SWAYED := 28                         # shapes the live swing reaches, largest first; the finer ones only follow the stride


# one garment's amounts of its shapes: what the stride calls for, and on top of it a sway of its own
class Garment:
	var name := ""
	var k := 0
	var tables := {}                       # clip: PackedFloat32Array (frames x k)
	var frames := {}
	var wind := PackedFloat32Array()       # 4 x k: x, z, |x|, |z| of the wind's push in his frame
	var lo := PackedFloat32Array()
	var hi := PackedFloat32Array()
	var amt := PackedFloat32Array()
	var off := PackedFloat32Array()
	var vel := PackedFloat32Array()
	var swing: Array = []


var motion: RefCounted
var materials: Array[ShaderMaterial] = []
var garments: Array[Garment] = []
var wind := Vector3.ZERO
var gusty := 0.35
var sway := true                           # the clothes' own swing; off, they only follow the stride
var metre := 1.0                           # one of his metres on the body he has: its legs to the ones the strides were fitted to
var fit: RefCounted                        # hero_fit.gd, when that body is not his own
var skeleton: Skeleton3D
var parts := {}                            # name: MeshInstance3D
var _eyes: Array[MeshInstance3D] = []
var _eye_at := PackedVector3Array()
var _skin: ShaderMaterial
var _lids: Array[ShaderMaterial] = []      # what blinks: the skin and the lashes
var _height := Callable()
var _normal := Callable()
var _t := 0.0
var _yaw := 0.0
var _tex := {}
var _bearded := true
var _weave: RefCounted
var _rows := PackedVector4Array()
var _tail := {}                            # the scarf's loose end: its top and hem, how each shape moves them
var _flutter := 0.0
var _wave_at := Vector2.ZERO


func build(opts := {}) -> bool:
	var t0 := Time.get_ticks_msec()
	var p: RefCounted = Pack.open(DIR + "hero.bin")
	if p == null:
		return false
	motion = Motion.new()
	fit = Fit.of(opts["body"], p) if not (opts.get("body", {}) as Dictionary).is_empty() else null
	if fit == null:
		motion.setup(p)
	else:                                  # he moves in his own metres; what he feels and what is drawn are turned into them and back
		metre = fit.metre
		var t := PackedVector3Array()
		for x: Vector3 in fit.rest_t:
			t.append(x / metre)
		motion.setup(p, {"rest_t": t, "sole": Motion.SOLE * fit.size / metre, "wide": fit.wide})
	motion.ground = _ground_at
	motion.slope = _slope_at
	_make_skeleton()
	_bearded = opts.get("beard", fit == null or not fit.woman)
	var land: bool = opts.get("land", true)
	var skin := Skin.new()
	for i in motion.bones:
		skin.add_bind(i, _in_metres(motion.rest_i[i]))
	_make_skin(p, skin, land)
	_make_eyes(p, land)
	_make_hair(p, skin, land)
	for m in _lids:                        # the skin tells its lids by where its points were on him, the lashes by where they are
		var own: bool = m == _skin and fit != null
		for i in 2:
			var e: Array = p.head["eyes"][i]["at"]
			m.set_shader_parameter("eye%d" % i, Vector3(e[0], e[1], e[2]) if own else _eye_at[i])
		m.set_shader_parameter("eye_r", float(p.head["eyes"][0]["r"]) * (1.0 if own or fit == null else fit.eye_k))
	_make_leather(p, skin, land)
	_weave = Weave.new()
	var worn: RefCounted = null            # a build with folds of its own (hero_fit.gd); --no-folds: the first man's, refitted; --folds=<folder>: new ones, seen before they go into the game's
	if fit != null and not OS.get_cmdline_user_args().has("--no-folds"):
		var from: String = Fit.file_of(fit.build)
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--folds="):
				from = a.trim_prefix("--folds=").path_join(from.get_file())
		worn = fit.folds(p, from)
	for n: String in p.head["cloth"]:
		_make_cloth(p if worn == null else worn, n, land)
	drive(0.0, Vector3.ZERO, rotation.y)
	print("hero: ready in %d ms%s" % [Time.get_ticks_msec() - t0, "" if fit == null else ", refitted: %.2f of his height, %.2f of his leg%s" % [fit.tall, metre, "" if worn == null else ", folds of its own"]])
	return true


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _weave != null:
		_weave.clear()


func stand(height: Callable, normal: Callable) -> void:
	_height = height
	_normal = normal
	motion.settle()


func _ground_at(x: float, z: float) -> float:
	if not _height.is_valid():
		return 0.0
	var w := global_transform * Vector3(x * metre, 0.0, z * metre)
	return (float(_height.call(w.x, w.z)) - global_position.y) / metre


func _slope_at(x: float, z: float) -> Vector3:
	if not _normal.is_valid():
		return Vector3.UP
	var w := global_transform * Vector3(x * metre, 0.0, z * metre)
	return (global_basis.inverse() * (_normal.call(w.x, w.z) as Vector3)).normalized()


func _in_metres(t: Transform3D) -> Transform3D:
	return Transform3D(t.basis, t.origin * metre)


# ------------------------------------------------------------------------------------------------------------- building
func _texture(n: String) -> Texture2D:
	if not _tex.has(n):
		var im := Image.new()
		im.load_webp_from_buffer(FileAccess.get_file_as_bytes(DIR + "tex/%s.webp" % n))
		im.generate_mipmaps()
		_tex[n] = ImageTexture.create_from_image(im)
	return _tex[n]


func _material(s: Shader, land: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if land:
		m.shader = s
	else:
		var key := "plain:" + s.resource_path
		if not _tex.has(key):
			var c := Shader.new()
			c.code = s.code.replace("#include \"res://shaders/hero/char_light.gdshaderinc\"", "#define CL_LAND 0\n#include \"res://shaders/hero/char_light.gdshaderinc\"")
			_tex[key] = c
		m.shader = _tex[key]
	materials.append(m)
	return m


func _make_skeleton() -> void:
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	for i in motion.bones:
		skeleton.add_bone(motion.names[i])
		if motion.parent[i] >= 0:
			skeleton.set_bone_parent(i, motion.parent[i])
		skeleton.set_bone_rest(i, Transform3D(Basis(motion.rest_q[i]), motion.rest_t[i] * metre))
		skeleton.set_bone_pose_position(i, motion.rest_t[i] * metre)
	add_child(skeleton)


# a baked mesh with its custom columns; `at_rest` adds where each point is on the rest body and its normal there (on his own, whatever
# body he has: what is painted by it stays where it was)
func _mesh(p: RefCounted, n: String, at_rest := false, lods := {}) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p.vec3s(n + ".v")
	a[Mesh.ARRAY_NORMAL] = p.vec3s(n + ".n")
	a[Mesh.ARRAY_INDEX] = p.ints(n + ".i")
	var flags := 0
	if p.has(n + ".uv"):
		a[Mesh.ARRAY_TEX_UV] = p.vec2s(n + ".uv")
	if p.has(n + ".j"):
		a[Mesh.ARRAY_BONES] = p.ints(n + ".j")
		a[Mesh.ARRAY_WEIGHTS] = p.floats(n + ".w")
	if p.has(n + ".t"):                    # a strand: its direction goes where the normal goes, the scalp's normal in the tangent
		a[Mesh.ARRAY_NORMAL] = p.vec3s(n + ".t")
		var t := PackedFloat32Array()
		for v: Vector3 in p.vec3s(n + ".n"):
			t.append_array([v.x, v.y, v.z, 1.0])
		a[Mesh.ARRAY_TANGENT] = t
	for c in 2:
		if p.has("%s.c%d" % [n, c]):
			a[Mesh.ARRAY_CUSTOM0 + c] = p.floats("%s.c%d" % [n, c])
			flags |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + c * Mesh.ARRAY_FORMAT_CUSTOM_BITS)
	if at_rest:
		for c in 2:
			var f := PackedFloat32Array()
			for v: Vector3 in (a[Mesh.ARRAY_VERTEX] if c == 0 else a[Mesh.ARRAY_NORMAL]):
				f.append_array([v.x, v.y, v.z])
			a[Mesh.ARRAY_CUSTOM2 + c] = f
			flags |= Mesh.ARRAY_CUSTOM_RGB_FLOAT << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + (2 + c) * Mesh.ARRAY_FORMAT_CUSTOM_BITS)
	if fit != null and not n.begins_with("eye"):
		var to: Array = fit.places(n)
		a[Mesh.ARRAY_VERTEX] = to[0]
		if to.size() > 1:
			a[Mesh.ARRAY_NORMAL] = to[1]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, flags)
	return m


func _put(n: String, m: ArrayMesh, mat: ShaderMaterial, skin: Skin) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n.capitalize().replace(" ", "")
	mi.mesh = m
	mi.material_override = mat
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var big := 1.0 if fit == null else maxf(1.0, fit.tall)
	mi.custom_aabb = AABB(Vector3(-1.2, -0.4, -1.2) * big, Vector3(2.4, 2.6, 2.4) * big)
	if skin != null:
		mi.skin = skin
		skeleton.add_child(mi)
		mi.skeleton = NodePath("..")
	else:
		add_child(mi)
	parts[n] = mi
	return mi


func _make_skin(p: RefCounted, skin: Skin, land: bool) -> void:
	_skin = _material(SKIN, land)
	_skin.set_shader_parameter("face", _texture("face"))
	_skin.set_shader_parameter("pores", _texture("pores"))
	var r: Array = p.head.get("face_ref", [0.8, 0.72, 0.68])
	_skin.set_shader_parameter("face_ref", Vector3(r[0], r[1], r[2]))
	_skin.set_shader_parameter("tint", Color("bf9068"))
	_skin.set_shader_parameter("hair", Color("2a1f17"))
	_skin.set_shader_parameter("stubble", 1.0 if _bearded else 0.0)
	_lids.append(_skin)
	_put("skin", _mesh(p, "skin", true), _skin, skin)


func _make_eyes(p: RefCounted, land: bool) -> void:
	for i in 2:
		var e: Dictionary = p.head["eyes"][i]
		_eye_at.append(Vector3(e["at"][0], e["at"][1], e["at"][2]) if fit == null else fit.eye_at[i])
		var m := _material(EYE, land)
		m.set_shader_parameter("seed", float(i) * 0.37)
		m.set_shader_parameter("iris_a", Color("3b2414"))
		m.set_shader_parameter("iris_b", Color("7a4e27"))
		var mi := _put("eye%d" % i, _mesh(p, "eye%d" % i), m, null)
		mi.custom_aabb = AABB(Vector3.ONE * -0.03, Vector3.ONE * 0.06)
		_eyes.append(mi)


func _make_hair(p: RefCounted, skin: Skin, land: bool) -> void:
	for n in ["crop", "beard", "brow", "lash"]:
		if not p.head["meshes"].has(n) or (n == "beard" and not _bearded):
			continue
		var h: Dictionary = p.head["meshes"][n]
		var m := _material(HAIR, land)
		m.set_shader_parameter("thick", float(h["r"]))
		if n != "crop":
			m.set_shader_parameter("root_c", Color("241a13"))
			m.set_shader_parameter("tip_c", Color("34261b") if n != "lash" else Color("1a1410"))
			m.set_shader_parameter("shadowed", 0.5)
			m.set_shader_parameter("gleam", 0.4)
			m.set_shader_parameter("least", 0.30 if n != "lash" else 0.42)
			m.set_shader_parameter("under", Color("5c4637") if n == "beard" else Color("6b4b38"))
			if n == "lash":
				m.set_shader_parameter("lash", true)
				_lids.append(m)
				m.set_shader_parameter("thick", float(h["r"]) * 0.7)
				m.set_shader_parameter("least_near", 0.16)
		else:
			m.set_shader_parameter("root_c", Color("241a13"))
			m.set_shader_parameter("tip_c", Color("4c3627"))
			m.set_shader_parameter("under", Color("2a1f17"))
			m.set_shader_parameter("least", 0.30)                # thinner than a pixel, or the outline of his head is cut out with scissors
		# farther off, fewer strands: they are shuffled, so the first part of them is an even thinning
		var idx: PackedInt32Array = p.ints(n + ".i")
		var lods := {}
		for f in [[0.0009, 0.5], [0.0022, 0.22], [0.006, 0.08]]:
			var cut := int(float(h["strands"]) * f[1]) * (int(h["joints"]) - 1) * 6
			lods[f[0]] = idx.slice(0, cut)
		var mi := _put(n, _mesh(p, n, false, lods), m, skin)
		if n == "lash" or n == "brow":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _make_leather(p: RefCounted, skin: Skin, land: bool) -> void:
	for n in ["bootLeft", "bootRight", "belt"]:
		var m := _material(LEATHER, land)
		m.set_shader_parameter("hide", _texture("hide"))
		m.set_shader_parameter("belt", n == "belt")
		_put(n, _mesh(p, n, true), m, skin)


func _make_cloth(p: RefCounted, n: String, land: bool) -> void:
	var h: Dictionary = p.head["cloth"][n]
	var m := _material(CLOTH, land)
	m.set_shader_parameter("posed", _weave.add(p, n, h, STUFF[n]["kind"]) if fit == null else _weave.add(p, n, h, STUFF[n]["kind"], fit.cloth(n), fit.size))
	m.set_shader_parameter("wide", Weave.WIDE)
	for s: String in STUFF[n]:
		m.set_shader_parameter(s, _texture(STUFF[n][s]) if s == "weave" else STUFF[n][s])
	if fit != null:                        # a larger body's cloth is cut larger, not woven thicker
		m.set_shader_parameter("weave_m", float(STUFF[n]["weave_m"]) / fit.size)
	if n == "tunica":
		m.set_shader_parameter("band", _texture("band"))
		m.set_shader_parameter("round_", _texture("round"))
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = p.vec3s(n + ".v")
	var nn := PackedVector3Array()
	nn.resize(a[Mesh.ARRAY_VERTEX].size())
	nn.fill(Vector3.UP)
	a[Mesh.ARRAY_NORMAL] = nn
	a[Mesh.ARRAY_TEX_UV] = p.vec2s(n + ".uv")
	a[Mesh.ARRAY_TEX_UV2] = p.vec2s(n + ".uv2")
	a[Mesh.ARRAY_CUSTOM0] = p.floats(n + ".c0")
	a[Mesh.ARRAY_CUSTOM1] = p.floats(n + ".c1")
	a[Mesh.ARRAY_INDEX] = p.ints(n + ".i")
	var mesh := ArrayMesh.new()            # farther off, the woven points alone
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {0.004: p.ints(n + ".i0")}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	_put(n, mesh, m, null)
	var g := Garment.new()
	g.name = n
	g.k = int(h["k"])
	for c: String in motion.clips:
		g.tables[c] = p.floats("%s.a.%s" % [n, c])
		g.frames[c] = int(p.shape("%s.a.%s" % [n, c])[0])
	g.wind = p.floats(n + ".wind")
	g.lo = p.floats(n + ".lo")
	g.hi = p.floats(n + ".hi")
	g.off.resize(g.k)
	g.vel.resize(g.k)
	g.amt.resize(g.k)
	g.swing = SWING[n]
	garments.append(g)
	if n == "lacinia":
		var mean: PackedFloat32Array = p.floats(n + ".mean")
		var sh: PackedByteArray = p.raw(n + ".shapes")
		var hi := 0
		var lo := 0
		for i in int(h["n"]):
			if mean[i * 12 + 1] > mean[hi * 12 + 1]:
				hi = i
			if mean[i * 12 + 1] < mean[lo * 12 + 1]:
				lo = i
		var moves := []
		for i: int in [hi, lo]:
			var t := PackedVector3Array()
			for k in g.k:
				var at := (i * g.k + k) * 24
				t.append(Vector3(sh.decode_half(at), sh.decode_half(at + 2), sh.decode_half(at + 4)))
			moves.append(t)
		_tail = {"g": g, "top": Vector3(mean[hi * 12], mean[hi * 12 + 1], mean[hi * 12 + 2]), "hem": Vector3(mean[lo * 12], mean[lo * 12 + 1], mean[lo * 12 + 2]), "shapes": moves}


# -------------------------------------------------------------------------------------------------------------- driving
# velocity: the world's, metres a second; yaw: the way he faces, 0 is +z
func drive(dt: float, velocity: Vector3, yaw: float) -> void:
	var rate := wrapf(yaw - _yaw, -PI, PI) / dt if dt > 1e-5 else 0.0
	_yaw = yaw
	rotation.y = yaw
	_t += dt
	var at := global_transform if is_inside_tree() else transform
	at.origin /= metre
	motion.step(dt, velocity / metre, clampf(rate, -9.0, 9.0), at)
	_apply()
	_cloth(dt, velocity)


func _apply() -> void:
	skeleton.set_bone_pose_position(0, motion.hips * metre)
	for i in motion.bones:
		skeleton.set_bone_pose_rotation(i, motion.q[i])
	var rows := PackedVector4Array()
	rows.resize(Motion.MAIN * 3)
	for i in Motion.MAIN:
		var m := _in_metres(motion.g[i] * motion.rest_i[i])
		rows[i * 3] = Vector4(m.basis.x.x, m.basis.y.x, m.basis.z.x, m.origin.x)
		rows[i * 3 + 1] = Vector4(m.basis.x.y, m.basis.y.y, m.basis.z.y, m.origin.y)
		rows[i * 3 + 2] = Vector4(m.basis.x.z, m.basis.y.z, m.basis.z.z, m.origin.z)
	_rows = rows
	var hm := _in_metres(motion.g[Motion.HEAD] * motion.rest_i[Motion.HEAD])
	for m in _lids:
		var hr := rows.slice(Motion.HEAD * 3, Motion.HEAD * 3 + 3)
		if m == _skin and fit != null:     # its lids are worked out at his own size
			for i in 3:
				hr[i] *= fit.size
		m.set_shader_parameter("head_rows", hr)
		m.set_shader_parameter("lid", Vector4(motion.blink, motion.blink, motion.gaze.y, 0.0))
	for i in 2:
		_eyes[i].transform = hm * Transform3D((Basis(Vector3.UP, motion.gaze.x) * Basis(Vector3.RIGHT, -motion.gaze.y)).scaled(Vector3.ONE * (1.0 if fit == null else fit.eye_k)), _eye_at[i])


func _cloth(dt: float, velocity: Vector3) -> void:
	# the push of the air beyond what his own pace brings (which the stride's shapes hold), and what a change of pace leaves behind
	var inv := global_basis.inverse() if is_inside_tree() else basis.inverse()
	var gust := 1.0 + gusty * (sin(_t * 1.9) * 0.5 + sin(_t * 4.7 + 1.3) * 0.3 + sin(_t * 0.63 + 2.0) * 0.6)
	var w: Vector3 = inv * (wind * gust)
	var own: Vector3 = inv * velocity
	var rel := w - own
	var push := rel * rel.length() + own * own.length()
	push -= Vector3(motion.accel.x, 0.0, motion.accel.z) * 0.55 * metre
	push = push.limit_length(70.0)
	var f := [push.x, push.z, absf(push.x), absf(push.z)]
	var amounts: Array[PackedFloat32Array] = []
	for g in garments:
		var hz: float = g.swing[0]
		var z: float = g.swing[1]
		var n := maxi(1, ceili(dt * hz * 9.0))
		var h := dt / n
		var om := TAU * hz
		for k in g.k:
			var a := 0.0
			for m in motion.mix:
				var t: PackedFloat32Array = g.tables[m[0]]
				var nf: int = g.frames[m[0]]
				var x: float = float(m[2]) / float(motion.clips[m[0]]["n"]) * nf
				var i := int(x) % nf
				var u := x - floorf(x)
				a += float(m[1]) * (t[i * g.k + k] * (1.0 - u) + t[((i + 1) % nf) * g.k + k] * u)
			if sway and k < SWAYED:
				var goal := 0.0
				for c in 4:
					goal += g.wind[c * g.k + k] * f[c]
				goal *= g.swing[2]
				var o := g.off[k]
				var v := g.vel[k]
				for s in n:
					v += (om * om * (goal - o) - 2.0 * z * om * v) * h
					o += v * h
				g.off[k] = o
				g.vel[k] = v
				var room := (g.hi[k] - g.lo[k]) * 0.2
				a = clampf(a + o, g.lo[k] - room, g.hi[k] + room)
			g.amt[k] = a
		amounts.append(g.amt)
	_weave.run(_rows, amounts, _ripple(dt, rel))


# the scarf's loose end in the wind he meets: how far it swings and how fast the wave runs, for cloth_pose.gdshaderinc. rel: the air past him, in his frame
func _ripple(dt: float, rel: Vector3) -> PackedVector4Array:
	var out := PackedVector4Array()
	out.resize(8)
	if _tail.is_empty() or not sway:
		return out
	var g: Garment = _tail["g"]
	var ends: Array[Vector3] = [_tail["top"], _tail["hem"]]
	for e in 2:
		var t: PackedVector3Array = _tail["shapes"][e]
		for k in g.k:
			ends[e] += t[k] * g.amt[k]
	var way := ends[1] - ends[0]
	var pace := rel.length()
	_flutter = _flutter + (pace - _flutter) * (1.0 - exp(-dt / 0.25))
	var hz := 0.7 + 0.8 * minf(_flutter, 5.0)
	_wave_at = Vector2(fposmod(_wave_at.x + dt * hz * 0.62, 1.0), fposmod(_wave_at.y + dt * hz, 1.0))
	var full := smoothstep(0.5, 3.2, _flutter) * (0.75 + 0.35 * Motion._wave(_t * 1.3, 4.0))
	out[0] = Vector4(0.034 * full + 1e-6, 0.050 * full, 4.6, _wave_at.x * TAU)
	out[1] = Vector4(_tail["top"].y, 1.0 / maxf(0.1, _tail["top"].y - _tail["hem"].y), 7.2, _wave_at.y * TAU)
	out[2] = Vector4(0.0, way.z, -way.y, 0.0).normalized()
	return out
