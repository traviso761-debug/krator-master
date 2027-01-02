# KCharFigure: a MakeHuman character from core/charactermodels' pieces on one Skeleton3D. The Godot side of
# src/50-figure.js for the kit.style "mpfb" bodies.
#   var fig := KCharFigure.new()
#   fig.load_body("res://data/characters", "mpfb_male")    # <dir>/<body>/{skeleton,kit}.json, <dir>/pieces/<body>/*.glb + *.gshapes.bin
#   add_child(fig); fig.apply(KChar.stranger(7, fig.kit, people)); fig.play("walk")
# How it differs from the page, and why:
# - Morphs are blend shapes. Each piece is rebuilt once as an ArrayMesh with one shape per morph target that moves it
#   ("t<target index>", relative: Godot adds weight * offset; base normals); a character is only its weights. The meshes are shared
#   by every figure of a body (a static cache), so a crowd costs one copy of the geometry.
# - Hidden skin is regions. Godot cannot drop triangles per instance, so the skin's triangles are grouped by which
#   items cover them (kit items' hide bitsets) and each vertex carries its group; kchar_skin.gdshader draws the groups a
#   worn item covers as nothing (one surface, one draw call).
# - The joints and inverse binds move as in the page: bone pose position = KChar.morph_joints t, and each bind is
#   bind0 * T(-d[bone]), so the skinned rest is exactly the morphed mesh. A bone the skeleton lacks (an exporter's
#   'neutral_bone') takes Head's bind. The feet stay on the ground from the skin's lowest vertices.
# - Skin, hair and eye colours as in the page (kit.tint): albedo = linear(colour) * gain; the eyes use kchar_eye.gdshader.
# The shapes come prebuilt from make_mpfb.py (<piece>.gshapes.bin: each target's positions and normals whole, blended
# NORMALIZED so a reshaped body's normals turn as the page's do; the skin's regions; the ground), so building a piece
# is bulk conversions, not a GDScript loop over deltas. A game would save the built
# meshes as resources.
class_name KCharFigure
extends Node3D

const EYE_SHADER := preload("res://krator/character/kchar_eye.gdshader")
const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")
const KCharExtraplanar := preload("res://krator/character/kchar_extraplanar.gd")
const KCharTread := preload("res://krator/character/kchar_tread.gd")
const KCharGround := preload("res://krator/character/kchar_ground.gd")
const KCharLaden := preload("res://krator/character/kchar_laden.gd")   # the walk of somebody with a load
const KCharStand := preload("res://krator/character/kchar_stand.gd")   # and how somebody stands at a work that is a walk
const KCharPosture := preload("res://krator/character/kchar_posture.gd")   # how he holds himself over what his clip has him do
const SKIN_SHADER := preload("res://krator/character/kchar_skin.gdshader")
const PATTERN_SHADER := preload("res://krator/character/kchar_pattern.gdshader")
# a frog's pattern kinds (kit item pattern, record pattern; KP_KIND in 50-figure.js)
const KP_KIND := {"none": 0, "spots": 1, "net": 2, "marble": 3}
const PUSH_SHADER := preload("res://krator/character/kchar_push.gdshader")
const PUSH_CUTOUT_SHADER := preload("res://krator/character/kchar_push_cutout.gdshader")
const FUR_SHADER := preload("res://krator/character/kchar_fur.gdshader")
const KratorDetailScript := preload("res://krator/kdetail.gd")
const KratorWeatherScript := preload("res://krator/kweather.gd")

const CACHE_MAX := 64
const LIVE_MAX := 32
const SLOT_DEBUG_HEX := {
	"skin": "#FF00FF",
	"legs": "#00D4FF",
	"feet": "#FFAA00",
	"torso": "#22EE55",
	"gloves": "#FFEE00",
	"back": "#9944FF",
	"head": "#FF4422",
	"implant": "#44FFCC",
	"hair": "#FF88AA",
	"beard": "#FF88AA",
}

static var _cache := {}                  # piece path -> Array of built meshes (LRU capped at CACHE_MAX; see _build)
static var _lite_cache := {}             # piece path -> lightweight zero-blendshape built meshes for crowd_lite NPCs; "<path>|y9": a nine-year-old's (_build_child)
static var lite_builds := 0              # crowd pieces read and built so far (a test: none left to build after KratorSimCrowd.prewarm)
static var _lite_mx := Mutex.new()       # the crowd's cache is filled by a worker too. Held to look and to store, never while a piece is built
static var _gsh_heads := {}              # a body's shape file -> its header (_gsh)
static var _has_shape := {}              # "piece path|target" -> has_shape
static var _child_shapes := {}           # a body's base.glb -> the shapes its children are mixed from (_shapes_of)
static var _prop_cache := {}             # prop glb path -> off-tree Node3D template for instant duplicate()
static var _anim_lib_cache := {}         # dir|anims_body -> shared retargeted AnimationLibrary
static var _body_meta_cache := {}        # dir|body -> parsed JSON metadata dict
static var _globals_ready := false
## the pieces' textures get their smaller copies as they are read (glb_mips.gd). Off, because a crowd's pieces are many and it is a third more graphics memory (TODO.md, "Runtime
## loaders without mipmaps"); without them lacquer and mail sparkle from three metres off. A house whose people are few and near turns it on (black_ninth)
static var mips := false
## how much of a lacquered piece's clear coat is drawn. The engine draws any clear coat as a mirror (its alpha is never above 0.1, whatever roughness one asks for): under a sun that is
## a glint, and a metre and a half from a lamp it is sixty burning points where a face should be. A house lit by lamps turns it off (black_ninth)
static var coat := 1.0

var dir := ""
var body := ""
var kit := {}
var _item_by_glb := {}
var skel := {}
var skeleton: Skeleton3D
var player: AnimationPlayer
var record := {}
var morph := {}                          # the last KChar.morph_joints
var _live := {}                          # "key|n" -> MeshInstance3D
var _hips := -1
var _head := -1
var _clip := ""
var looping := "idle"                    # the clip a play-once clip returns to
var size := 1.0                          # kit.scale: a giant's whole figure (times rec.scale and a child's stature)
var cadence := 1.0                       # how fast clips play: 1 / sqrt(size x hips_k)
var hips_k := 1.0                        # a child's hip height over the adult's (KChar.youth): its clips' hips motion is scaled by it
var legs_k := 1.0                        # its legs' length, hip to ankle, over the body's own: the same for the clips KCharTread has mended (hips_scale)
var legs_up := 0.0                       # and how much higher they hold the hips than the body's own, metres (a child's measure, hips_k, apart)
var head_k := 1.0                        # a child's head over the adult's: the face's points and the mouth are sized by it
var stride := 1.0                        # size x hips_k: a game moving a figure by a clip's root speed scales that by it
var body_fix_off := false                # tools: the clip without _body_fix
var gait: Node3D = null                  # krator/hero/hero_gait.gd, if it moves this figure: captured strides and feet that hold, over the clip's pose
var goes_round: RefCounted = null        # krator/character/kchar_turn.gd, while a town's crowd has it turn round step by step: where its feet are
var four_arms := false                   # a mod gives it a second pair of arms (KChar.arms)
var debug_mode := 0                      # 0=PBR, 1=RGB Layer Audit, 2=Normals, 3=ORM, 4=Edge Bevel/Crease
var _debug_mats: Array = []
var crowd_lite := false                  # skip 85-target blendshapes on crowd NPCs (zero OOM, 100x faster load)
var crowd_year := 0                      # a crowd_lite child: the year of age its meshes are baked at (KChar.crowd_child); 0: grown
var eye_window := false                  # a worn head piece leaves the eyes clear (_clear_eyes); off unless a host asks for it
var _shadow_casting := true
var _kx := {}                            # Extraplanar VFX runtime state (KCharExtraplanar)
var seat_clearance: Dictionary = {}      # Optional bench/hull support clamp (seat_y, floor_y, max_lat, outboard_dir, outboard_max)
var seat_h := NAN                        # how high the seat it sits on is over the floor it stands on, metres (KSeats.frame says): the hips go there, and
                                         # the feet stay on the floor. NAN: as high as the one its clip was made on


static func _ensure_char_globals() -> void:
	if _globals_ready:
		return
	_globals_ready = true
	RenderingServer.global_shader_parameter_set("k_detail_arr", KratorDetailScript.texture_array())
	RenderingServer.global_shader_parameter_set("k_weather_noise", KratorWeatherScript.noise_texture())


func load_body(data_dir: String, body_id: String) -> void:
	_ensure_char_globals()
	if crowd_lite:
		set_process(false)
	dir = data_dir
	body = body_id
	var meta_key := "%s|%s" % [dir, body]
	if not _body_meta_cache.has(meta_key):
		var sk_d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/%s/skeleton.json" % [dir, body]))
		var kt_d: Dictionary = KCharNativeKits.merge_kit(dir, body, JSON.parse_string(FileAccess.get_file_as_string("%s/%s/kit.json" % [dir, body])))
		var ibg := {}
		for it_entry in kt_d.get("items", []):
			if it_entry is Dictionary and it_entry.has("glb"):
				ibg[String(it_entry["glb"])] = it_entry
		var pr_d := {}
		if FileAccess.file_exists(dir + "/props.json"):
			for p in JSON.parse_string(FileAccess.get_file_as_string(dir + "/props.json"))["props"]:
				pr_d[p["id"]] = p
		KCharNativeKits.merge_props_map(dir, pr_d)
		var cd_d := {}
		var fc_d := {}
		var afc_d := {}
		var lk_d := {}
		if FileAccess.file_exists(dir + "/clips.json"):
			var cj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/clips.json"))
			for c in cj.get("clips", []):
				cd_d[c["key"]] = c
			clip_pack_data(dir, cd_d)
			KCharGround.data(cd_d)
			KCharLaden.records(cd_d)
			KCharStand.records(cd_d, cd_d)
			afc_d = cj.get("faces", {})
			fc_d = afc_d.get(kt_d.get("body", ""), afc_d.get("mpfb_male", {}))
			lk_d = cj.get("look", {})
		var fur_d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/fur.json")) if FileAccess.file_exists(dir + "/fur.json") else {}
		_body_meta_cache[meta_key] = {
			"skel": sk_d, "kit": kt_d, "ibg": ibg, "props": pr_d,
			"clip_data": cd_d, "faces": fc_d, "all_faces": afc_d, "look": lk_d,
			"fur": fur_d, "morph0": KChar.morph_joints(sk_d, kt_d, KChar.morph_weights({}, kt_d)),
		}.merged(KCharPosture.of_body(dir, kt_d.get("body", ""), cd_d))
	var bm: Dictionary = _body_meta_cache[meta_key]
	skel = bm["skel"]
	_round = {}
	kit = bm["kit"]
	_item_by_glb = bm["ibg"]
	skeleton = Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	add_child(skeleton)
	var J: Array = skel["joints"]
	for i in J.size():
		skeleton.add_bone(J[i]["name"])
	for i in J.size():
		skeleton.set_bone_parent(i, int(J[i]["parent"]))
		skeleton.set_bone_rest(i, Transform3D(Basis(KChar._q(J[i]["r"])), KChar._v(J[i]["t"])))
	skeleton.reset_bone_poses()
	_poise = null
	_hips = skeleton.find_bone("Hips")
	_head = skeleton.find_bone("Head")
	player = AnimationPlayer.new()
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	add_child(player)
	# a giant (kit.scale, core/charactermodels/tools/giant.py) plays the man's clips (kit.anims), slower by the square root
	# of its scale; the whole skeleton is scaled, and everything below works in its (unscaled) space
	size = float(kit.get("scale", 1.0))
	cadence = 1.0 / sqrt(size)
	skeleton.scale = Vector3.ONE * size
	player.add_animation_library("", clip_library(bm["clip_data"]))
	morph = bm["morph0"]
	_low_setup()
	props = bm["props"]
	clip_data = bm["clip_data"]
	faces = bm["faces"]
	all_faces = bm["all_faces"]
	look = bm["look"]
	fur = bm["fur"]
	posture = bm["posture"]
	posture_frame = bm["posture_frame"]
	posture_clip_frames = bm["posture_clip_frames"]
	posture_clips = bm["posture_clips"]


## the clips of this figure's body, anims.glb's and its clip packs', each put right once as it is loaded: one library for every figure
## on that body, a town's crowd (KratorSimCrowd) with them. Wants dir, body, kit, skel and skeleton; `data` is clips.json's clips by key
func clip_library(data: Dictionary) -> AnimationLibrary:
	var clips_of := String(kit.get("anims", body))
	var anim_key := "%s|%s|%d" % [dir, clips_of, (skel["joints"] as Array).size()]
	if _anim_lib_cache.has(anim_key):
		return _anim_lib_cache[anim_key]
	var lib := AnimationLibrary.new()
	# the body's clip packs (tools/make_mpfb.py clip-pack): a few clips more in files of their own, the private ones in a
	# folder git ignores (a source whose licence keeps its files out of a public repo); a build without them plays without
	var own := "%s/pieces/%s/anims.glb" % [dir, clips_of]
	var files := PackedStringArray([own] if FileAccess.file_exists(own) else [])
	files.append_array(clip_pack_paths(dir, clips_of))
	var clips := {}
	for path: String in files:
		var scene := _scene(path)
		var src: AnimationPlayer = scene.find_child("AnimationPlayer", true, false)
		if src:
			for lib_name in src.get_animation_library_list():
				var from := src.get_animation_library(lib_name)
				for nm in from.get_animation_list():
					if clips.has(nm):
						continue
					var a := _low_heel(nm, _cut_hold(nm, _retarget(from.get_animation(nm))))
					a.loop_mode = Animation.LOOP_NONE if plays_once(nm, skel, data) else Animation.LOOP_LINEAR
					clips[nm] = a
		scene.free()
	KCharTread.mend_all(clips, skeleton, data, lib)
	KCharGround.lay(lib, skeleton, skel)
	KCharLaden.add(lib, skeleton)
	KCharStand.add(lib, skeleton, data)
	KCharLaden.add(lib, skeleton)              # (again: the walk of who has his load as he has it where he stands)
	KCharPosture.add_tracks(lib, skeleton)
	_anim_lib_cache[anim_key] = lib
	return lib


## the clip packs' own records (<dir>/clip-packs/*.json clips: fist, hold, contact and the rest, as clips.json's) added to
## a clips map by key; a key clips.json already has is left as it is
static func clip_pack_data(dir: String, into: Dictionary) -> void:
	var pdir := dir + "/clip-packs"
	if not DirAccess.dir_exists_absolute(pdir):
		return
	var files := DirAccess.get_files_at(pdir)
	files.sort()
	for pf: String in files:
		if not pf.ends_with(".json"):
			continue
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(pdir + "/" + pf))
		if not (doc is Dictionary):
			continue
		for cv: Variant in ((doc as Dictionary).get("clips", []) as Array):
			if cv is Dictionary and not into.has(String((cv as Dictionary).get("key", ""))):
				into[String((cv as Dictionary)["key"])] = cv


## whether a clip plays once (an attack, a fall) and then goes back to the last loop: the body's own clip list says it of the
## body's clips (skeleton.json), a pack's record of the pack's (`data`: clip_pack_data). One that neither names is a loop
static func plays_once(clip: String, body_skel: Dictionary, data: Dictionary) -> bool:
	for c in body_skel.get("clips", []):
		if c["name"] == clip:
			return c.get("loop", true) == false
	return data.get(clip, {}).get("loop", true) == false


## a body's clip packs, in name order: <dir>/<body>/clip-packs/*.glb, then clip-packs-private/*.glb
static func clip_pack_paths(dir: String, anim_body: String) -> PackedStringArray:
	var out := PackedStringArray()
	for sub: String in ["clip-packs", "clip-packs-private"]:
		var pdir := "%s/%s/%s" % [dir, anim_body, sub]
		if not DirAccess.dir_exists_absolute(pdir):
			continue
		var packs := DirAccess.get_files_at(pdir)
		packs.sort()
		for pf: String in packs:
			if pf.ends_with(".glb"):
				out.append(pdir + "/" + pf)
	return out


## a crowd figure's textures: no side over this, and with mipmaps. Without mipmaps the figures were speckled a few metres off; at full
## size the sixty people of Erehwon City took 432 MB of images, capped 206 MB (2026-12-28)
const LITE_TEX_PX := 512


static func _scene(path: String, lite := false) -> Node:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if lite:
		preload("res://krator/glb_mips.gd").want(st, LITE_TEX_PX)
	elif mips:
		preload("res://krator/glb_mips.gd").want(st)
	var err := doc.append_from_file(path, st)
	assert(err == OK, "KCharFigure: cannot read " + path)
	return doc.generate_scene(st)


func _retarget(a: Animation) -> Animation:
	# anims.glb has no skin, so Godot made plain nodes and its tracks read "Character/Hips/Spine/...": the bone is
	# the last name; point the tracks at our skeleton and keep only the bones we have
	var b := a.duplicate(true) as Animation
	for i in range(b.get_track_count() - 1, -1, -1):
		var p := String(b.track_get_path(i))
		var bone := p.get_slice(":", 1) if p.contains(":") else p.get_file()
		bone = bone.trim_prefix("mixamorig_").trim_prefix("mixamorig:")
		if bone == "" or skeleton.find_bone(bone) < 0:
			b.remove_track(i)
			continue
		b.track_set_path(i, NodePath("Skeleton3D:" + bone))
	return b


# a loop whose last frame only repeats the one before (the run's) stands still that long in every stride, its feet sliding: it
# ends there instead. Only for the clips that go somewhere
func _cut_hold(nm: String, a: Animation) -> Animation:
	var goes := false
	for c: Dictionary in skel.get("clips", []):
		if c["name"] == nm:
			goes = c.get("loop", true) and c.has("root_speed") and absf(float(c["root_speed"][2])) > 0.5
	if not goes:
		return a
	var ends := a.length
	for i in a.get_track_count():
		var n := a.track_get_key_count(i)
		if a.track_get_type(i) != Animation.TYPE_ROTATION_3D or n < 4:
			continue
		if (a.track_get_key_value(i, n - 1) as Quaternion).angle_to(a.track_get_key_value(i, n - 2)) > 0.004:
			return a
		ends = minf(ends, a.track_get_key_time(i, n - 2))
	a.length = ends
	return a


# the run threw its heels at its own seat (the knee bent 146 degrees, the shin 54 over level), and up through the tail of any
# long coat. The captured runner (krator/hero/) bends the knee to 115 and brings the shin level: from HEEL_FROM on, in degrees
# over level, the shin here rises ever more slowly too, to HEEL_TO at most. The leg that bears never comes so far up
const HEEL_FROM := -25.0
const HEEL_TO := 2.0
func _low_heel(nm: String, a: Animation) -> Animation:
	if nm != "run":
		return a
	for side: String in ["Left", "Right"]:
		var shin := skeleton.find_bone(side + "Leg")
		var own := a.find_track(NodePath("Skeleton3D:" + side + "Leg"), Animation.TYPE_ROTATION_3D)
		if own < 0:
			continue
		var straight := skeleton.get_bone_rest(shin).basis.get_rotation_quaternion()
		var down := skeleton.get_bone_rest(skeleton.find_bone(side + "Foot")).origin.normalized()
		for k in a.track_get_key_count(own):
			var t := a.track_get_key_time(own, k)
			var thigh := Quaternion()
			var b := skeleton.get_bone_parent(shin)
			while b >= 0:
				var tr := a.find_track(NodePath("Skeleton3D:" + skeleton.get_bone_name(b)), Animation.TYPE_ROTATION_3D)
				thigh = (a.rotation_track_interpolate(tr, t) if tr >= 0 else skeleton.get_bone_rest(b).basis.get_rotation_quaternion()) * thigh
				b = skeleton.get_bone_parent(b)
			var q: Quaternion = a.track_get_key_value(own, k)
			var over := rad_to_deg(asin(clampf((thigh * (q * down)).y, -1.0, 1.0)))
			if over <= HEEL_FROM:
				continue
			var want := deg_to_rad(HEEL_FROM + (HEEL_TO - HEEL_FROM) * (1.0 - exp((HEEL_FROM - over) / (HEEL_TO - HEEL_FROM))))
			var lo := 0.0
			var hi := 1.0
			for i in 14:                     # how much of its bend the knee keeps
				var s := (lo + hi) * 0.5
				if asin(clampf((thigh * (straight.slerp(q, s) * down)).y, -1.0, 1.0)) > want:
					hi = s
				else:
					lo = s
			a.track_set_key_value(own, k, straight.slerp(q, lo))
	return a


# ---- reading the pieces ----

static var _gsh_mutex := Mutex.new()

# GSH1 (tools/make_mpfb.py godot_shapes): { json header, bytes }
static func _gsh(path: String) -> Dictionary:
	var b := FileAccess.get_file_as_bytes(path)
	assert(b.size() > 8 and b.slice(0, 4).get_string_from_ascii() == "GSH1", "KCharFigure: no shapes in " + path)
	var n := b.decode_u32(4)
	# (the body's header is long, and read again for each age of child: kept under mutex for concurrent crowd prewarm workers)
	_gsh_mutex.lock()
	var h = _gsh_heads.get(path)
	_gsh_mutex.unlock()
	if h == null:
		h = JSON.parse_string(b.slice(8, 8 + n).get_string_from_utf8())
		if path.get_file().begins_with("base"):
			_gsh_mutex.lock()
			_gsh_heads[path] = h
			_gsh_mutex.unlock()
	return {"h": h, "b": b, "base": 8 + n}


static func _gsh_path(glb: String) -> String:
	var native := glb.trim_suffix(".glb") + "_godot_native.gshapes.bin"
	return native if glb.ends_with("/base.glb") and FileAccess.file_exists(native) else glb.trim_suffix(".glb") + ".gshapes.bin"


## whether a piece is here and has this target's shape (the pieces are not in git: a checkout may have none, or older ones)
static func has_shape(glb: String, target: int) -> bool:
	var key := "%s|%d" % [glb, target]
	_gsh_mutex.lock()
	if _has_shape.has(key):
		var cached := bool(_has_shape[key])
		_gsh_mutex.unlock()
		return cached
	_gsh_mutex.unlock()
	var ok := false
	if FileAccess.file_exists(glb) and FileAccess.file_exists(_gsh_path(glb)):
		ok = (_gsh(_gsh_path(glb))["h"]["meshes"] as Dictionary).values().any(func(m: Dictionary) -> bool: return PackedInt32Array(m["shapes"]).has(target))
	_gsh_mutex.lock()
	_has_shape[key] = ok
	_gsh_mutex.unlock()
	return ok


# per bind of a skin: 1 on an arm's, from the upper arm to the fingertips (either pair of arms), else 0
static func _arm_binds(skin: Skin, gen: Skeleton3D) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(skin.get_bind_count() if skin != null else 0)
	for k in out.size():
		var bn := String(skin.get_bind_name(k))
		if bn == "" and gen != null and skin.get_bind_bone(k) >= 0:
			bn = gen.get_bone_name(skin.get_bind_bone(k))
		out[k] = 1 if bn.contains("Arm") or bn.contains("Hand") else 0
	return out


# one built mesh per MeshInstance3D of the GLB: { mesh: ArrayMesh, skin: Skin, shapes: PackedInt32Array (target per
# blend shape), regions: Array (per surface: whether it is the joined skin), cover: per skin region the kit.items indices
# that hide it, ground: the skin's lowest vertices or null }
static func _build(glb: String, lite: bool = false) -> Array:
	if lite:
		_lite_mx.lock()
		var have_l: Variant = _lite_cache.get(glb)
		_lite_mx.unlock()
		if have_l != null:
			return have_l
	elif _cache.has(glb):
		var hit: Array = _cache[glb]
		_cache.erase(glb)
		_cache[glb] = hit
		return hit
	var is_base_glb := glb.ends_with("/base.glb")
	var H: Dictionary = {"meshes": {}, "whole": false}
	var B := PackedByteArray()
	var o0: int = 0
	if (not lite) or is_base_glb:
		var gsh_path := _gsh_path(glb)
		if FileAccess.file_exists(gsh_path):
			var g := _gsh(gsh_path)
			H = g["h"]
			B = g["b"]
			o0 = g["base"]
	var scene := _scene(glb, lite)
	var sks := scene.find_children("*", "Skeleton3D", true, false)
	var gen: Skeleton3D = sks[0] if not sks.is_empty() else null
	var built := []
	for mi in scene.find_children("*", "MeshInstance3D", true, false):
		var src: Mesh = mi.mesh
		var m0 := src.surface_get_material(0)
		var info: Dictionary = H["meshes"].get(m0.resource_name if m0 else "", {"shapes": [], "surfaces": []})
		var shapes := PackedInt32Array() if lite else PackedInt32Array(info["shapes"])
		var mesh := ArrayMesh.new()
		# whole shapes (make_mpfb.py godot_shapes): NORMALIZED blends base * (1 - sum w) + sum w * shape, so the
		# normals blend linearly too; an older file has offsets, blended RELATIVE with the base's normals
		var whole: bool = H.get("whole", false)
		mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED if whole else Mesh.BLEND_SHAPE_MODE_RELATIVE
		for t in shapes:
			mesh.add_blend_shape("t%d" % t)
		# shapes the piece itself carries (therian/lizard/frog 'blink' & 'talk_open', tools/heads.py), plus synthesized
		# lower-mandible 'talk_open' for existing therian heads and 'brow_up' for human eyebrow meshes
		var blink: int = -1
		var talk_sh_src: int = -1
		var am := src as ArrayMesh
		var m0_nm: String = (m0.resource_name if m0 else "").to_lower()
		var synth_therian_jaw: bool = (not lite) and glb.contains("/mod_head_") and (not glb.contains("lizard")) and (not glb.contains("frog")) and (not m0_nm.contains("eye")) and (not m0_nm.contains("lid")) and (not m0_nm.contains("nose")) and (not m0_nm.contains("ear"))
		var synth_brow: bool = (not lite) and is_base_glb and m0_nm.contains("eyebrow")
		if (not lite) and am != null:
			for i in am.get_blend_shape_count():
				var bsn: String = am.get_blend_shape_name(i)
				if bsn == "blink":
					blink = i
				elif bsn == "talk_open":
					talk_sh_src = i
					synth_therian_jaw = false
		var next_extra: int = shapes.size()
		var blink_idx: int = -1
		var talk_extra_idx: int = -1
		var brow_extra_idx: int = -1
		if blink >= 0:
			mesh.add_blend_shape("blink")
			blink_idx = next_extra
			next_extra += 1
		if talk_sh_src >= 0 or synth_therian_jaw:
			mesh.add_blend_shape("talk_open")
			talk_extra_idx = next_extra
			next_extra += 1
		if synth_brow:
			mesh.add_blend_shape("brow_up")
			brow_extra_idx = next_extra
			next_extra += 1
		var arms := _arm_binds(mi.skin, gen)
		var regions := []                 # per surface: whether it is the joined skin (hidden by region)
		var joined := {}
		var region_tris := []             # per region of the skin, its triangles in the base mesh (_hidden_by)
		var verts0 = null                 # the first surface's positions and shapes (the cloth chains' rest)
		var y_lo := INF
		var y_hi := -INF
		var offs0 := []
		var piv_y: float = 0.0
		var piv_z: float = 0.0
		if synth_therian_jaw and gen != null:
			var hb_g: int = gen.find_bone("mixamorig:Head")
			if hb_g < 0:
				hb_g = gen.find_bone("Head")
			if hb_g >= 0:
				var hp_g: Vector3 = gen.get_bone_global_rest(hb_g).origin
				piv_y = hp_g.y + 0.045
				piv_z = hp_g.z + 0.055
		for s in src.get_surface_count():
			var arrays := src.surface_get_arrays(s)
			var mat := src.surface_get_material(s)
			var nm := mat.resource_name if mat else ""
			var mine := []
			for sf in info["surfaces"]:
				if sf["material"] == nm and (sf.has("keep") or int(sf.get("n", -1)) == arrays[Mesh.ARRAY_VERTEX].size()):
					mine.append(sf)
			if mine.is_empty():
				mine.append({"n": arrays[Mesh.ARRAY_VERTEX].size(), "region": null, "pos": []})
			for sf in mine:
				var arr := arrays
				var region_tri := PackedInt32Array()
				if sf.has("keep"):
					var keep := B.slice(o0 + int(sf["keep"]), o0 + int(sf["keep"]) + 4 * int(sf["n"])).to_int32_array()
					var tris := B.slice(o0 + int(sf["tris"][0]), o0 + int(sf["tris"][0]) + 4 * int(sf["tris"][1])).to_int32_array()
					arr = _subset(arrays, keep, tris)
					region_tri = tris
				var is_outfit_glb: bool = (not lite) and (not bool(sf.has("keep"))) and (not is_base_glb) and (arr[Mesh.ARRAY_TEX_UV2] == null)
				if is_outfit_glb and mat is BaseMaterial3D:
					var bmat := mat as BaseMaterial3D
					if bmat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
						is_outfit_glb = false
				if is_outfit_glb and arr[Mesh.ARRAY_NORMAL] != null:
					arr = arr.duplicate()
					var old_n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
					arr[Mesh.ARRAY_NORMAL] = _bevel_surface_normals(arr[Mesh.ARRAY_VERTEX], old_n, arr[Mesh.ARRAY_INDEX])
				var bs := []
				for k in shapes.size():
					var sh := []
					sh.resize(Mesh.ARRAY_MAX)
					if k < sf["pos"].size():
						var off: int = o0 + int(sf["pos"][k])
						sh[Mesh.ARRAY_VERTEX] = B.slice(off, off + 12 * int(sf["n"])).to_vector3_array()
					elif whole:
						sh[Mesh.ARRAY_VERTEX] = arr[Mesh.ARRAY_VERTEX]
					else:
						var zero := PackedVector3Array()
						zero.resize(arr[Mesh.ARRAY_VERTEX].size())
						sh[Mesh.ARRAY_VERTEX] = zero
					if whole and k < sf.get("nrm", []).size():
						var offn: int = o0 + int(sf["nrm"][k])
						sh[Mesh.ARRAY_NORMAL] = B.slice(offn, offn + 12 * int(sf["n"])).to_vector3_array()
					else:
						# the base's own normal: no turn either way (RELATIVE adds weight * normal before normalising)
						sh[Mesh.ARRAY_NORMAL] = arr[Mesh.ARRAY_NORMAL]
					if arr[Mesh.ARRAY_TANGENT] != null:
						sh[Mesh.ARRAY_TANGENT] = arr[Mesh.ARRAY_TANGENT]
					bs.append(sh)
				if sf.has("keep"):
					# a region of the skin: joined to the others below, each vertex carrying its region (CUSTOM0)
					_join(joined, arr, bs, int(sf["region"]))
					if region_tris.size() <= int(sf["region"]):
						region_tris.resize(int(sf["region"]) + 1)
					region_tris[int(sf["region"])] = region_tri
					joined["mat"] = mat
					joined["name"] = nm
					continue
				var flags := 0
				if arr[Mesh.ARRAY_BONES] != null and arr[Mesh.ARRAY_BONES].size() == arr[Mesh.ARRAY_VERTEX].size() * 8:
					flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
				# each vertex's rest height and rest distance from the axis (CUSTOM1), and the piece's lowest and highest:
				# the fur shells' band (_fur), the hull (kc_push). The distance is less than 0 on a sleeve, which goes with its arm
				var pv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var bi := PackedInt32Array() if arms.is_empty() or arr[Mesh.ARRAY_BONES] == null else PackedInt32Array(arr[Mesh.ARRAY_BONES])
				var bw := PackedFloat32Array() if bi.is_empty() else PackedFloat32Array(arr[Mesh.ARRAY_WEIGHTS])
				var per: int = bi.size() / maxi(pv.size(), 1)
				var ys := PackedFloat32Array()
				ys.resize(pv.size() * 2)
				for q in pv.size():
					ys[q * 2] = pv[q].y
					var off := Vector2(pv[q].x, pv[q].z).length()
					var on_arm := 0.0
					if off > 0.15:
						for k in range(q * per, (q + 1) * per):
							on_arm += bw[k] * arms[bi[k]]
					ys[q * 2 + 1] = -off if on_arm > 0.5 else off
					y_lo = minf(y_lo, pv[q].y)
					y_hi = maxf(y_hi, pv[q].y)
				arr[Mesh.ARRAY_CUSTOM1] = ys
				flags |= Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
				if verts0 == null:
					verts0 = arr[Mesh.ARRAY_VERTEX]
					for sh in bs:
						offs0.append(sh[Mesh.ARRAY_VERTEX])
				if blink >= 0:
					var sb: Array = src.surface_get_blend_shape_arrays(s)[blink]
					var dv: PackedVector3Array = sb[Mesh.ARRAY_VERTEX]
					var v0: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					if am.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED:
						dv = dv.duplicate()
						for q in dv.size():
							dv[q] -= v0[q]
					var shb := []
					shb.resize(Mesh.ARRAY_MAX)
					if whole:
						var wv := v0.duplicate()
						for q in wv.size():
							wv[q] += dv[q]
						shb[Mesh.ARRAY_VERTEX] = wv
					else:
						shb[Mesh.ARRAY_VERTEX] = dv
					shb[Mesh.ARRAY_NORMAL] = arr[Mesh.ARRAY_NORMAL]
					if arr[Mesh.ARRAY_TANGENT] != null:
						shb[Mesh.ARRAY_TANGENT] = arr[Mesh.ARRAY_TANGENT]
					bs.append(shb)
				if talk_sh_src >= 0:
					var sbt: Array = src.surface_get_blend_shape_arrays(s)[talk_sh_src]
					var dvt: PackedVector3Array = sbt[Mesh.ARRAY_VERTEX]
					var v0t: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					if am.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED:
						dvt = dvt.duplicate()
						for q in dvt.size():
							dvt[q] -= v0t[q]
					var sht := []
					sht.resize(Mesh.ARRAY_MAX)
					if whole:
						var wvt := v0t.duplicate()
						for q in wvt.size():
							wvt[q] += dvt[q]
						sht[Mesh.ARRAY_VERTEX] = wvt
					else:
						sht[Mesh.ARRAY_VERTEX] = dvt
					sht[Mesh.ARRAY_NORMAL] = arr[Mesh.ARRAY_NORMAL]
					if arr[Mesh.ARRAY_TANGENT] != null:
						sht[Mesh.ARRAY_TANGENT] = arr[Mesh.ARRAY_TANGENT]
					bs.append(sht)
				elif synth_therian_jaw:
					var v0j: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					var out_vj := PackedVector3Array()
					out_vj.resize(v0j.size())
					for q in v0j.size():
						var p0: Vector3 = v0j[q]
						var dy_j: float = p0.y - piv_y
						var dz_j: float = p0.z - piv_z
						var w_j: float = smoothstep(0.006, -0.022, dy_j) * smoothstep(-0.01, 0.045, dz_j) * smoothstep(-0.092, -0.055, dy_j)
						var ang_j: float = 0.24 * w_j
						var ca_j: float = cos(ang_j)
						var sa_j: float = sin(ang_j)
						var dv_j := Vector3(0.0, dy_j * (ca_j - 1.0) - dz_j * sa_j, dy_j * sa_j + dz_j * (ca_j - 1.0))
						out_vj[q] = (p0 + dv_j) if whole else dv_j
					var shj := []
					shj.resize(Mesh.ARRAY_MAX)
					shj[Mesh.ARRAY_VERTEX] = out_vj
					shj[Mesh.ARRAY_NORMAL] = arr[Mesh.ARRAY_NORMAL]
					if arr[Mesh.ARRAY_TANGENT] != null:
						shj[Mesh.ARRAY_TANGENT] = arr[Mesh.ARRAY_TANGENT]
					bs.append(shj)
				if synth_brow:
					var v0b: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					var out_vb := PackedVector3Array()
					out_vb.resize(v0b.size())
					var db := Vector3(0.0, 0.0038, 0.0006)
					for q in v0b.size():
						out_vb[q] = (v0b[q] + db) if whole else db
					var shbr := []
					shbr.resize(Mesh.ARRAY_MAX)
					shbr[Mesh.ARRAY_VERTEX] = out_vb
					shbr[Mesh.ARRAY_NORMAL] = arr[Mesh.ARRAY_NORMAL]
					if arr[Mesh.ARRAY_TANGENT] != null:
						shbr[Mesh.ARRAY_TANGENT] = arr[Mesh.ARRAY_TANGENT]
					bs.append(shbr)
				mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, bs, {}, flags)
				if mat:
					mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
				mesh.surface_set_name(mesh.get_surface_count() - 1, nm)
				regions.append(false)
		if joined.has("arr"):
			var ja: Array = joined["arr"]
			var flags := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
			if ja[Mesh.ARRAY_BONES] != null and ja[Mesh.ARRAY_BONES].size() == ja[Mesh.ARRAY_VERTEX].size() * 8:
				flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ja, joined["bs"], {}, flags)
			if joined["mat"]:
				mesh.surface_set_material(mesh.get_surface_count() - 1, joined["mat"])
			mesh.surface_set_name(mesh.get_surface_count() - 1, joined["name"])
			regions.append(true)
		var skin: Skin = mi.skin.duplicate(true) if mi.skin else null
		if skin:
			for k in skin.get_bind_count():
				var bn := skin.get_bind_name(k)
				if bn == "" and gen != null:
					bn = gen.get_bone_name(skin.get_bind_bone(k))
				skin.set_bind_name(k, bn.trim_prefix("mixamorig:").trim_prefix("mixamorig_"))
		var ground = null                 # the skin's mesh carries the ground
		for sf in info["surfaces"]:
			if sf.get("region") != null:
				ground = H.get("ground")
		built.append({"mesh": mesh, "skin": skin, "shapes": shapes, "regions": regions, "ground": ground, "verts0": verts0, "offs0": offs0,
			"whole": whole, "cover": H.get("cover", []), "region_tris": region_tris, "hidden_by": {}, "y_lo": y_lo, "y_hi": y_hi, "joined": joined.get("arr"),
			"blink": blink_idx, "talk_open": talk_extra_idx, "brow_up": brow_extra_idx, "m0": m0.resource_name if m0 else ""})
	scene.free()
	if lite:
		_lite_mx.lock()
		lite_builds += 1
		if not _lite_cache.has(glb):
			_lite_cache[glb] = built
		built = _lite_cache[glb]
		_lite_mx.unlock()
		return built
	while _cache.size() >= CACHE_MAX:
		var evicted := false
		for old_k in _cache.keys():
			var sk_str := String(old_k)
			if not sk_str.ends_with("/base.glb") and not sk_str.contains("/mod_"):
				_cache.erase(old_k)
				evicted = true
				break
		if not evicted:
			break
	_cache[glb] = built
	return built


## a child's light build of a piece, for the crowd: the grown one (_build, lite) with the shape of a year of age baked into its
## vertices and normals, blended as the full figure's blend shapes are. kid: KChar.crowd_child's; targets: KChar.child_targets.
## Kept by piece and year. Everything else is the grown build's own: its materials (the GLB read again would load every texture
## a second time), its triangles and weights, its Skin, and the heights it was cut to grown (CUSTOM1, y_lo, y_hi: the fur's
## band and the hull are measured on the grown piece by hand too)
static func _build_child(glb: String, kid: Dictionary, targets: PackedInt32Array) -> Array:
	var key := "%s|y%d" % [glb, int(kid["step"])]
	_lite_mx.lock()
	var have_k: Variant = _lite_cache.get(key)
	_lite_mx.unlock()
	if have_k != null:
		return have_k
	var grown := _build(glb, true)
	var S := _shapes_of(glb, grown, targets)
	var w: PackedFloat64Array = kid["w"]
	var built := []
	for n in grown.size():
		var b: Dictionary = grown[n]
		var src := b["mesh"] as ArrayMesh
		var mesh := ArrayMesh.new()
		var verts0 = null
		for s in src.get_surface_count():
			var skin_surface: bool = b["regions"][s]
			# (a copy of the list of arrays, not of the arrays: only the two that change are made again)
			var arr: Array = (b["joined"] as Array).duplicate() if skin_surface else src.surface_get_arrays(s)
			var mix := []
			for t: int in S["at"][n][s]:
				if w[t] != 0.0:
					mix.append([w[t], S["at"][n][s][t]])
			if not mix.is_empty():
				arr[Mesh.ARRAY_VERTEX] = _mixed(arr[Mesh.ARRAY_VERTEX], mix, 0, S["whole"])
				if S["whole"]:
					arr[Mesh.ARRAY_NORMAL] = _mixed(arr[Mesh.ARRAY_NORMAL], mix, 1, true, true)
			if not skin_surface and verts0 == null:
				verts0 = arr[Mesh.ARRAY_VERTEX]
			var flags := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT if skin_surface else Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
			if arr[Mesh.ARRAY_BONES] != null and arr[Mesh.ARRAY_BONES].size() == arr[Mesh.ARRAY_VERTEX].size() * 8:
				flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
			mesh.surface_set_material(s, src.surface_get_material(s))
			mesh.surface_set_name(s, src.surface_get_name(s))
		# grown: the piece's own build, which keeps what does not turn on its shape (the fur's cover)
		built.append({"mesh": mesh, "skin": b["skin"], "shapes": PackedInt32Array(), "regions": b["regions"], "ground": b["ground"], "verts0": verts0, "offs0": [],
			"whole": b["whole"], "cover": b["cover"], "region_tris": b["region_tris"], "hidden_by": b["hidden_by"], "y_lo": b["y_lo"], "y_hi": b["y_hi"], "joined": b["joined"],
			"blink": -1, "talk_open": -1, "brow_up": -1, "m0": b["m0"], "grown": b})
	_lite_mx.lock()
	if not _lite_cache.has(key):
		_lite_cache[key] = built
	built = _lite_cache[key]
	_lite_mx.unlock()
	return built


## the shapes of some targets in a light build's own order: {whole, at: per mesh, per surface, {target: [positions, normals]}}.
## A body's are kept: its file has 26 MB of header, a quarter of a second to read (a garment's takes a millisecond)
static func _shapes_of(glb: String, built: Array, targets: PackedInt32Array) -> Dictionary:
	if _child_shapes.has(glb):
		return _child_shapes[glb]
	var path := _gsh_path(glb)
	var g := _gsh(path) if FileAccess.file_exists(path) else {"h": {"meshes": {}, "whole": false}, "b": PackedByteArray(), "base": 0}
	var B: PackedByteArray = g["b"]
	var at := []
	for b: Dictionary in built:
		var info: Dictionary = g["h"]["meshes"].get(b["m0"], {"shapes": [], "surfaces": []})
		var ids := PackedInt32Array(info["shapes"])
		var per := []
		for s in (b["mesh"] as ArrayMesh).get_surface_count():
			var nm: String = (b["mesh"] as ArrayMesh).surface_get_name(s)
			var nv: int = (b["mesh"] as ArrayMesh).surface_get_array_len(s)
			# the joined skin's regions one after another, or the surface's own
			var mine: Array = info["surfaces"].filter(func(sf: Dictionary) -> bool:
				return sf.has("keep") if b["regions"][s] else (not sf.has("keep") and sf["material"] == nm and int(sf["n"]) == nv))
			var shapes := {}
			for t in targets:
				var k := ids.find(t)
				if k < 0 or mine.is_empty():
					continue
				var pos := PackedVector3Array()
				var nrm := PackedVector3Array()
				for sf: Dictionary in mine:
					var bytes := 12 * int(sf["n"])
					var o: int = int(g["base"]) + int(sf["pos"][k])
					pos.append_array(B.slice(o, o + bytes).to_vector3_array())
					if sf.has("nrm"):
						o = int(g["base"]) + int(sf["nrm"][k])
						nrm.append_array(B.slice(o, o + bytes).to_vector3_array())
				shapes[t] = [pos, nrm]
			per.append(shapes)
		at.append(per)
	var out := {"whole": bool(g["h"].get("whole", false)), "at": at}
	if glb.ends_with("/base.glb"):
		_child_shapes[glb] = out
	return out


## v with the shapes of mix ([weight, [positions, normals]], q: which of the two) blended in at their weights: whole shapes
## as base * (1 - sum w) + sum w * shape, an older file's offsets added
static func _mixed(v: PackedVector3Array, mix: Array, q: int, whole: bool, unit := false) -> PackedVector3Array:
	var out := v.duplicate()
	var left := 1.0
	for m in mix:
		left -= float(m[0])
	if whole:
		for i in out.size():
			out[i] *= left
	for m in mix:
		var x := float(m[0])
		var sh: PackedVector3Array = m[1][q]
		for i in out.size():
			out[i] += sh[i] * x
	if unit:
		for i in out.size():
			out[i] = out[i].normalized()
	return out


# The skin's regions an item hides: those it hides every triangle of, by its own bits in the kit (`hide`, one a triangle of the
# base mesh). Kept with the mesh, which every figure shares. The bin of the base's shapes lists them too (`cover`), but as the kit
# was when it was built, and it is git-ignored while the kit is not: in a checkout whose bin was older than an outfit nothing hid
# the skin under it, and the Beast Riders' knees came through their trousers when they sat
static func _hidden_by(b: Dictionary, it: Dictionary) -> PackedInt32Array:
	var kept: Dictionary = b["hidden_by"]
	var id := str(it.get("id", ""))
	if kept.has(id):
		return kept[id]
	var out := PackedInt32Array()
	var bits := Marshalls.base64_to_raw(str(it["hide"])) if it.get("hide") else PackedByteArray()
	var n := bits.size() * 8
	var by_region: Array = b["region_tris"] if n > 0 else []
	for r in by_region.size():
		var tris: PackedInt32Array = by_region[r] if by_region[r] != null else PackedInt32Array()
		var whole := not tris.is_empty()
		for t in tris:
			if t >= n or (bits[t >> 3] >> (t & 7)) & 1 == 0:
				whole = false
				break
		if whole:
			out.append(r)
	kept[id] = out
	return out


# the skin's regions as one surface: each region's arrays and shapes appended, its indices moved past the vertices
# before it, and its region number in every vertex's CUSTOM0 (kchar_skin.gdshader draws a covered region as nothing:
# one draw call for the skin instead of one per region)
static func _join(J: Dictionary, arr: Array, bs: Array, region: int) -> void:
	var nv: int = arr[Mesh.ARRAY_VERTEX].size()
	var c := PackedFloat32Array()
	c.resize(nv * 4)
	c.fill(float(region))
	if not J.has("arr"):
		# copies of every array: packed arrays are shared by reference (a shape's tangents are the surface's own)
		var a0 := arr.duplicate(true)
		a0[Mesh.ARRAY_CUSTOM0] = c
		J["arr"] = a0
		J["bs"] = []
		for sh in bs:
			J["bs"].append(sh.duplicate(true))
		return
	var A: Array = J["arr"]
	var base: int = A[Mesh.ARRAY_VERTEX].size()
	var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX].duplicate()
	for k in ix.size():
		ix[k] += base
	for a in Mesh.ARRAY_MAX:
		if A[a] == null:
			continue
		var x = A[a]
		if a == Mesh.ARRAY_INDEX:
			x.append_array(ix)
		elif a == Mesh.ARRAY_CUSTOM0:
			x.append_array(c)
		elif arr[a] != null:
			x.append_array(arr[a])
		A[a] = x
	for k in bs.size():
		var S: Array = J["bs"][k]
		for a in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT]:
			if S[a] != null and bs[k][a] != null:
				var y = S[a]
				y.append_array(bs[k][a])
				S[a] = y


# a region of a surface: the vertices it keeps (in the order the shapes were written), its triangles renumbered
static func _subset(arrays: Array, keep: PackedInt32Array, tris: PackedInt32Array) -> Array:
	var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var nv: int = arrays[Mesh.ARRAY_VERTEX].size()
	var remap := PackedInt32Array()
	remap.resize(nv)
	for i in keep.size():
		remap[keep[i]] = i
	var nix := PackedInt32Array()
	nix.resize(tris.size() * 3)
	for k in tris.size():
		var t := 3 * tris[k]
		nix[3 * k] = remap[ix[t]]
		nix[3 * k + 1] = remap[ix[t + 1]]
		nix[3 * k + 2] = remap[ix[t + 2]]
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	for a in Mesh.ARRAY_MAX:
		if a == Mesh.ARRAY_INDEX:
			out[a] = nix
		elif arrays[a] != null:
			out[a] = _pick(arrays[a], keep, nv)
	return out


static func _pick(arr, keep: PackedInt32Array, nv: int):
	var stride: int = arr.size() / nv
	var out = arr.duplicate()
	out.resize(keep.size() * stride)
	if stride == 1:
		for i in keep.size():
			out[i] = arr[keep[i]]
	else:
		for i in keep.size():
			var a := keep[i] * stride
			for s in stride:
				out[i * stride + s] = arr[a + s]
	return out


# ---- a character ----

var _bone_ix := {}                         # bone name -> its index in this figure's skeleton (_live_meshes)

var render_layers := 1:
	set(v):
		render_layers = v
		_lay(self)


func _lay(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).layers = render_layers
	for c in n.get_children():
		_lay(c)


## the pieces not worn now, let go: a crowd figure dressed as one person after another would keep all their clothes, and a hidden mesh
## still takes every pose
func drop_unworn() -> void:
	for id: String in _live.keys():
		var mi: MeshInstance3D = _live[id]
		if mi.visible:
			continue
		_live.erase(id)
		var pt: Dictionary = mi.get_meta("part") if mi.has_meta("part") else {}
		if _cloth.has(pt.get("key", "")):
			(_cloth[pt["key"]]["meshes"] as Array).erase(mi)
		skeleton.remove_child(mi)
		mi.free()


func _live_meshes(part: Dictionary, kid: Dictionary = {}) -> Array:
	var glb := "%s/pieces/%s.glb" % [dir, part["key"]]
	var built := _build(glb, crowd_lite) if kid.is_empty() else _build_child(glb, kid, KChar.child_targets(kit))
	var out := []
	for n in built.size():
		var id: String = part["key"] + "|" + str(n)
		if crowd_year > 0:
			id += "|y%d" % crowd_year
		if not _live.has(id):
			var b: Dictionary = built[n]
			var mi := MeshInstance3D.new()
			mi.name = id.replace("|", "__").replace("/", "_")
			mi.mesh = b["mesh"]
			mi.layers = render_layers
			# a kilt or skirt (kchar_skirt.gd): its rest shape repaired; simulated in _skirts_step
			# (not a `loose` piece: those take the hull in kc_push; not one with cloth joints: those are chains)
			if skirt_sim and String(part.get("slot", "")) == "legs" and not _is_loose(part) and _cloth_of(part).is_empty():
				var skv: Dictionary = KCharSkirt.variant(b)
				if not skv.is_empty():
					mi.mesh = skv["still"]
					mi.set_meta("skirt", skv)
			if b["skin"]:
				var skin: Skin = b["skin"].duplicate(true)
				var bind0 := []
				var head_bind = null
				for k in skin.get_bind_count():
					if skin.get_bind_name(k) == "Head":
						head_bind = skin.get_bind_pose(k)
				var cl := _cloth_of(part)
				for k in skin.get_bind_count():
					# (the bone by its name, remembered: a search of the skeleton for every bind of every mesh adds up)
					var bind_nm := String(skin.get_bind_name(k))
					var bone: int = int(_bone_ix.get(bind_nm, -2))
					if bone == -2:
						bone = skeleton.find_bone(bind_nm)
						if bone >= 0:
							_bone_ix[bind_nm] = bone
					if bone < 0 and not cl.is_empty():      # a garment's cloth joint: its chain bone
						bone = int(cl["by_name"].get(_cloth_key(skin.get_bind_name(k)), -1))
					if bone < 0:          # a bone we lack ('neutral_bone'): ride the head, with its bind
						bone = _head
						skin.set_bind_name(k, "Head")
						if head_bind != null:
							skin.set_bind_pose(k, head_bind)
					skin.set_bind_bone(k, bone)
					bind0.append(skin.get_bind_pose(k))
				mi.skin = skin
				mi.set_meta("bind0", bind0)
				if not cl.is_empty():
					cl["meshes"].append(mi)
			if crowd_lite:
				var prole := String(part.get("role", ""))
				var pslot := String(part.get("slot", ""))
				if prole in ["eyes", "eyebrows", "lashes", "teeth"]:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					mi.visibility_range_end = 28.0
					mi.visibility_range_end_margin = 4.0
					mi.set_meta("no_shadow", true)
				elif prole in ["hair", "beard"] or pslot in ["head", "gloves"]:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					mi.visibility_range_end = 68.0
					mi.visibility_range_end_margin = 7.0
					mi.set_meta("no_shadow", true)
				else:
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _shadow_casting else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					mi.visibility_range_end = 105.0
					mi.visibility_range_end_margin = 10.0
			mi.set_meta("part", part)
			mi.set_meta("built", b)
			mi.set_meta("year", crowd_year)
			skeleton.add_child(mi)
			mi.skeleton = NodePath("..")
			_live[id] = mi
		out.append(_live[id])
	return out


## the grown mesh a crowd child's worn one was baked from (_build_child: the same vertices, moved); null for any other. What is
## cut from a piece for the distance (KCharMid, KCharFar) is cut once, from this one, for every year
static func grown_mesh(mi: MeshInstance3D, mesh: Mesh) -> Mesh:
	var b: Dictionary = mi.get_meta("built", {})
	return b["grown"]["mesh"] if b.has("grown") and b["mesh"] == mesh else null


## how tall the body it wears stands against its kit's own grown one (a child of nine: about 0.7; a giant's kit is its own)
func stature() -> float:
	var grown: Array = (skel["joints"] as Array).map(func(j: Dictionary) -> Vector3: return KChar._v(j["t"]))
	return size / float(kit.get("scale", 1.0)) * KChar.head_height(skel, morph["t"]) / KChar.head_height(skel, grown)


func set_shadow_casting(on: bool) -> void:
	if _shadow_casting == on:
		return
	_shadow_casting = on
	var mode := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for id in _live:
		var mi := _live[id] as MeshInstance3D
		if mi != null and not mi.has_meta("no_shadow"):
			mi.cast_shadow = mode


func apply(rec: Dictionary) -> void:
	if crowd_lite:
		set_process(false)
	record = rec
	var lay := _pose_it_lies_in()
	var base_sc := float(kit.get("scale", 1.0))
	var rec_sc := float(rec["scale"]) if rec.get("scale") != null else 1.0
	# a child (CHILDREN.md; KCharFigure apply): its stature, its legs (the clips' hips motion, a quicker cadence), its head;
	# in the crowd its year's, whose body its light meshes are baked to
	var yo := {}
	if String(kit.get("style", "")) == "mpfb":
		yo = KChar.crowd_child(skel, kit, rec) if crowd_lite else KChar.youth(rec, kit)
	crowd_year = int(yo["step"]) if crowd_lite and not yo.is_empty() else 0
	size = base_sc * rec_sc * (float(yo["scale"]) if not yo.is_empty() else 1.0)
	hips_k = float(yo["hips"]) if not yo.is_empty() else 1.0
	head_k = float(yo["head"]) if not yo.is_empty() else 1.0
	stride = size * hips_k
	cadence = 1.0 / sqrt(maxf(0.1, size * hips_k))
	skeleton.scale = Vector3.ONE * size
	_let = -1.0                          # (another body, or other soles: how it lies is worked out anew, and at once)
	if _lie != null:
		_lie.clip = ""
	if _sits != null:                    # (and how it sits)
		_sits = _sits.again()
	_climb = null                        # (and climbs)
	_goes = {}
	_face_off.clear()
	_legs_held.clear()
	_jaw_set = false
	_blink_mis_ready = false
	_capes_set = false
	_capes.clear()
	_capes_on = false
	_skirts_off()
	_skirts_set = false
	_skirts.clear()
	_chain_fresh = true
	_chain_has_prev = false
	_push_mats.clear()
	_debug_mats.clear()
	_eye_mats.clear()
	_look_chest = null
	if not _kx.is_empty():
		KCharExtraplanar.restore_meshes(self)
	var want := {}
	for p in KChar.parts(rec, kit):
		for mi in _live_meshes(p, yo if crowd_lite else {}):
			want[mi] = true
	var prune_ids: Array = []
	for id in _live:
		var mi_cur: MeshInstance3D = _live[id]
		if want.has(mi_cur):
			mi_cur.visible = true
		else:
			mi_cur.visible = false
			if int(mi_cur.get_meta("year", 0)) != crowd_year:
				prune_ids.append(id)          # a crowd figure's, baked for another age
			elif _live.size() - prune_ids.size() > LIVE_MAX and mi_cur.has_meta("part"):
				var pt_m: Dictionary = mi_cur.get_meta("part")
				if String(pt_m.get("role", "")) == "armour":
					prune_ids.append(id)
	for pid in prune_ids:
		var mi_rm: MeshInstance3D = _live[pid]
		_live.erase(pid)
		var pt_rm: Dictionary = mi_rm.get_meta("part")
		if _cloth.has(pt_rm["key"]):
			(_cloth[pt_rm["key"]]["meshes"] as Array).erase(mi_rm)
		for s in mi_rm.get_surface_override_material_count():
			mi_rm.set_surface_override_material(s, null)          # (its own materials before it: the renderer reports one gone from under a mesh)
		skeleton.remove_child(mi_rm)
		mi_rm.free()
	_clear_eyes()
	# a crowd figure's light meshes take no morph: it stands on the default joints, a child on its year's
	var w: PackedFloat64Array = yo["w"] if crowd_year > 0 else KChar.morph_weights({} if crowd_lite else rec, kit)
	_morph_w = w
	morph = yo["morph"] if crowd_year > 0 else KChar.morph_joints(skel, kit, w)
	var d: Array = morph["d"]
	var shank := skeleton.find_bone("LeftLeg")
	var ankle := skeleton.find_bone("LeftFoot")
	if shank >= 0 and ankle >= 0:
		legs_k = ((morph["t"][shank] as Vector3).length() + (morph["t"][ankle] as Vector3).length()) / (KChar._v(skel["joints"][shank]["t"]).length() + KChar._v(skel["joints"][ankle]["t"]).length())
	legs_up = 0.0 if crowd_lite else (d[_hips] as Vector3).y - KChar._v(skel["joints"][_hips]["t"]).y * (hips_k - 1.0)
	for i in skel["joints"].size():
		if i != _hips:
			skeleton.set_bone_pose_position(i, morph["t"][i])
	# the items worn, by index in kit.items: the skin regions they cover hide
	var worn := {}
	var items: Array = kit["items"]
	var worn_ids := {}
	for sl_k in KChar.SLOTS:
		var w_it = KChar.item(rec, kit, sl_k)
		if w_it != null:
			worn_ids[w_it["id"]] = w_it["slot"]
	for id_w in worn_ids:
		for i in KChar.items_at(kit, id_w, str(worn_ids[id_w])):
			worn[i] = true
	for m in KChar.mods(rec, kit):            # a mod that replaces part of the body covers its skin too
		var mi := items.find(m)
		if mi >= 0:
			worn[mi] = true
	var hide_parts := KChar.hidden_parts(rec, kit)
	_beast_head = KChar.replaces_head(rec, kit)
	_no_mouth = KChar.replaces_body(rec, kit) or _beast_head       # robots & animal heads: hide human mouth bag & human teeth
	var roles: Dictionary = kit.get("tint", {}).get("roles", {})
	var gain: Dictionary = kit.get("tint", {}).get("gain", {})
	four_arms = KChar.arms(rec, kit) >= 4          # a mod's second pair (core/charactermodels/tools/mods.py)
	# a tail and an animal head's jaw (mods with tail, jaw) are driven after each clip (_tail, _jaw)
	var wt = null
	var wd = null
	_jaw_spec = {}
	for m in KChar.mods(rec, kit):
		if m.has("tail"):
			wt = m
		if m.has("jaw"):
			_jaw_spec = m["jaw"]
		if m.has("digitigrade"):
			wd = m
	if wt == null or _tl.is_empty() or _tl["spec"] != wt["tail"]:
		_tail_setup(wt)
	if wt != null and wt["tail"].has("rest") and not _tl.is_empty():
		var t_ids: Array = _tl["ids"]
		var own_r: Array = wt["tail"]["rest"]
		var hq0 := KChar._q(skel["joints"][_hips]["r"])
		var acc_t := Vector3.ZERO
		for k in own_r.size():
			if k + 1 >= t_ids.size():
				break
			var ti: int = t_ids[k + 1]
			var l0 := KChar._v(skel["joints"][ti]["t"]).length()
			var l1 := (morph["t"][ti] as Vector3).length()
			var sk := (l1 / l0 - 1.0) if l0 > 1e-6 else 0.0
			acc_t += hq0 * (KChar._v(own_r[k]) * sk)
			d[ti] = (d[t_ids[0]] as Vector3) + acc_t
	if wd == null or _dg.is_empty() or _dg["spec"] != wd["digitigrade"]:
		_digi_setup(wd)
	skeleton.position.y = 0.0
	# a lizard's head draws the body's skin in its scales (kit item skin_detail: that material's maps, tiled; the twin
	# of skinDetail in 50-figure.js)
	var det := {}
	for m in KChar.mods(rec, kit):
		if m.has("skin_detail"):
			det = m["skin_detail"]
	var det_tex := []
	# a lizard's crest down the neck under a worn item that covers the skin there (kit item crest_neck) is left out
	var crest_out := ""
	for m in KChar.mods(rec, kit):
		if m.has("crest_neck"):
			var hid := KChar.hidden(rec, kit)
			for t in m["crest_neck"]["under"]:
				if int(t) < hid.size() and hid[int(t)] != 0:
					crest_out = m["crest_neck"]["material"]
	var mask_tex: Texture2D = null          # a frog's pattern over the body (kit item skin_detail mask)
	if not det.is_empty():
		for mi in want:
			for s in mi.mesh.get_surface_count():
				var dm := mi.mesh.surface_get_material(s) as BaseMaterial3D
				if mi.mesh.surface_get_name(s) == det["material"] and dm != null:
					det_tex = [dm.albedo_texture, dm.normal_texture]
				if det.has("mask") and mi.mesh.surface_get_name(s) == det["mask"] and dm != null:
					mask_tex = dm.albedo_texture
	# a legs item's fur lies between the top of the boots and the lowest hem of the top (_fur)
	var feet_top := -1000.0
	var hem := 1000.0
	# every loose layer takes the hull from the lowest hem worn: from its own, a gown left a skirt's tent to come through it
	_hem_low = 1000.0
	for mi in want:
		var pt: Dictionary = mi.get_meta("part")
		if pt["role"] == "armour" and _is_loose(pt):
			_hem_low = minf(_hem_low, float(mi.get_meta("built")["y_lo"]))
		if pt["role"] == "armour" and pt["slot"] == "feet":
			feet_top = maxf(feet_top, float(mi.get_meta("built")["y_hi"]))
		elif pt["role"] == "armour" and pt["slot"] == "torso":
			hem = minf(hem, float(mi.get_meta("built")["y_lo"]))
	for mi in want:
		var b: Dictionary = mi.get_meta("built")
		var shapes: PackedInt32Array = b["shapes"]
		for s in shapes.size():
			mi.set_blend_shape_value(s, w[shapes[s]])
		if mi.skin:
			var bind0: Array = mi.get_meta("bind0")
			for k in mi.skin.get_bind_count():
				var bone: int = mi.skin.get_bind_bone(k)
				if bone < d.size():                  # a cloth chain's bind is set by _cloth_rest
					mi.skin.set_bind_pose(k, bind0[k] * Transform3D(Basis(), -d[bone]))
		var part: Dictionary = mi.get_meta("part")
		for s in mi.mesh.get_surface_count():
			var surf_fmt: int = mi.mesh.surface_get_format(s)
			var surf_name: String = mi.mesh.surface_get_name(s)
			var role_v: Variant = roles.get(surf_name, "")
			var surf_role: String = str(role_v) if role_v != null else ""
			if surf_role == "" and surf_name == "Mod.cflit_valved_nostrils":
				surf_role = "skin"
			var m: Material = _tinted(mi.mesh.surface_get_material(s), surf_role, part, rec, gain, surf_fmt)
			if part["role"] == "base" and _is_cflit_qbon(rec) and m is BaseMaterial3D:
				var bm_base: BaseMaterial3D = m as BaseMaterial3D
				var sk_gain: float = float(gain.get("skin", 1.0))
				if surf_name == "Human.lips":
					var lip_v: Variant = rec.get("lip_color")
					if lip_v == null:
						lip_v = rec.get("lip_tint")
					bm_base.albedo_color = _lin(str(lip_v) if lip_v != null else "#46284d", sk_gain)
				elif surf_name == "Human.fingernails" or surf_name == "Human.toenails":
					var nail_v: Variant = rec.get("nail_color")
					if nail_v == null:
						nail_v = rec.get("nail_tint")
					bm_base.albedo_color = _lin(str(nail_v) if nail_v != null else "#3c2344", sk_gain)
			if part["role"] == "base" and (hide_parts.has(surf_name) or _coat_hides(rec).has(surf_name)):
				m = _nothing()          # the nipples under a top (kit hide_parts) or a coat
			elif part["role"] == "base" and _is_cflit_qbon(rec) and (surf_name.begins_with("Human.eyebrow") or surf_name.begins_with("Human.eyelash")):
				m = _nothing()          # Fleet-Born are sleek hairless cetacean/sirenian divers
			elif _is_cflit_qbon(rec) and (part["role"] == "hair" or part["role"] == "beard"):
				m = _nothing()
			elif crest_out != "" and surf_name == crest_out:
				m = _nothing()
			elif part["role"] == "mod" and surf_name.begins_with("Skin."):
				m = _nothing()          # pure UV skin_detail/mask texture carrier mesh
			elif part["role"] == "base" and surf_name == "Human.nipple" and not det_tex.is_empty() and float(det.get("repeat", 0.0)) > 0.0:
				# in a lizard's scales as the skin round them is (the skin has holes under them)
				var nm := m as BaseMaterial3D
				nm.albedo_texture = det_tex[0]
				nm.normal_enabled = det_tex[1] != null
				nm.normal_texture = det_tex[1]
				nm.uv1_scale = Vector3(float(det["repeat"]), float(det["repeat"]), 1.0)
			if b["regions"][s]:
				var nreg: int = maxi(1, maxi(b["cover"].size(), b["region_tris"].size()))
				var hide := Image.create(nreg, 1, false, Image.FORMAT_R8)
				for wi in worn:
					for r in _hidden_by(b, items[int(wi)]):
						hide.set_pixel(r, 0, Color(1, 0, 0))
				m = _skin_mat(m as BaseMaterial3D, hide)
				if not det_tex.is_empty():
					var dsm := m as ShaderMaterial
					dsm.set_shader_parameter("detail_tex", det_tex[0])
					dsm.set_shader_parameter("detail_ntex", det_tex[1])
					var det_rep: float = float(det["repeat"])
					dsm.set_shader_parameter("detail_repeat", det_rep)
					if det_rep <= 0.0 and det_tex[1] != null and float(det.get("nscale", 0.0)) > 0.0:
						dsm.set_shader_parameter("ntex", det_tex[1])
						dsm.set_shader_parameter("nscale", float(det.get("nscale", 0.65)))
					if mask_tex != null:
						dsm.set_shader_parameter("mask_tex", mask_tex)
						dsm.set_shader_parameter("pattern_on", 1.0)
						_pattern_set(dsm, rec, gain)
				# the coat's edge: the hide without a furred mod's (a therian's head carries the fur on: coatShells)
				var edge := hide
				var furred := []
				for x in KChar.mods(rec, kit):
					if x.get("furred", false):
						furred.append(items.find(x))
				if not furred.is_empty():
					edge = Image.create(nreg, 1, false, Image.FORMAT_R8)
					for wi in worn:
						if not furred.has(int(wi)):
							for r in _hidden_by(b, items[int(wi)]):
								edge.set_pixel(r, 0, Color(1, 0, 0))
				_coat(m, b, mi, rec, gain, hide, edge)
			if part["role"] == "armour" or part["role"] == "mod":
				var legs: bool = part["slot"] == "legs"
				var fur_it := _item_of(part)
				var fur_uv2: bool = (surf_fmt & Mesh.ARRAY_FORMAT_TEX_UV2) != 0 and part["role"] == "mod" and not bool(fur_it.get("crease_uv2", false))
				_fur(m, fur_it, Vector2(feet_top if legs else -1000.0, hem if legs else 1000.0),
					fur_uv2, (surf_fmt & Mesh.ARRAY_FORMAT_COLOR) != 0)
			if m is ShaderMaterial and (
				(m as ShaderMaterial).shader == PUSH_SHADER
				or (m as ShaderMaterial).shader == PUSH_CUTOUT_SHADER
				or (m as ShaderMaterial).shader == SKIN_SHADER
			):
				_debug_mats.append({"mat": m, "next_pass": m.next_pass})
			mi.set_surface_override_material(s, m)
		if b["ground"] != null:
			var G: Dictionary = b["ground"]
			var low := INF
			# (a crowd child's shapes are in its vertices, not on the mesh: the targets they were baked from)
			var sunk: PackedInt32Array = KChar.child_targets(kit) if crowd_year > 0 else shapes
			for k in G["y0"].size():
				var y: float = G["y0"][k]
				for t in sunk:
					var col = G["dy"].get(str(t))
					if col != null:
						y += w[t] * float(col[k])
				low = minf(low, y)
			skeleton.position.y = (float(G["y0"][0]) - low) * size
	_cloth_rest(want, w)
	KCharExtraplanar.sync(self, want, w)
	if debug_mode != 0:
		set_debug_mode(debug_mode)
	if not lay.is_empty() and lay["size"] == size and lay["t"] == morph["t"]:
		_lay_as(lay)
	elif _clip == "":
		rest_pose()


## the pose of one who lies, and what stood it there: dead and stripped of its clothes it may be stepped no more, and the
## clothes' rests are worked out on it upright. Nothing for one who does not lie
func _pose_it_lies_in() -> Dictionary:
	if not lying:
		return {}
	var at := PackedVector3Array()
	var turned: Array[Quaternion] = []
	for b in skeleton.get_bone_count():
		at.append(skeleton.get_bone_pose_position(b))
		turned.append(skeleton.get_bone_pose_rotation(b))
	return {"at": at, "turned": turned, "y": skeleton.position.y, "shifted": _shifted.duplicate(true), "poise": _poise.placed() if _poise != null else [], "size": size, "t": morph["t"]}


func _lay_as(lay: Dictionary) -> void:
	for b in (lay["at"] as PackedVector3Array).size():
		skeleton.set_bone_pose_position(b, lay["at"][b])
		skeleton.set_bone_pose_rotation(b, lay["turned"][b])
	# (its boots off, its joints stand lower: not where it lies)
	var h := skeleton.get_bone_pose_position(_hips)
	skeleton.set_bone_pose_position(_hips, h + skeleton.basis.inverse() * Vector3(0.0, float(lay["y"]) - skeleton.position.y, 0.0))
	_shifted = lay["shifted"]
	if _poise != null and not (lay["poise"] as Array).is_empty():
		_poise.place(lay["poise"])


func _lin(hex: String, g: float) -> Color:
	var c := Color(hex).srgb_to_linear()
	return Color(c.r * g, c.g * g, c.b * g).linear_to_srgb()


static func _is_cflit_qbon(rec: Dictionary) -> bool:
	var ppl_v: Variant = rec.get("people")
	if ppl_v != null and str(ppl_v) == "cflit_qbon":
		return true
	var mods_v: Variant = rec.get("mods")
	if mods_v is Array and (mods_v as Array).has("mod_cflit_valved_nostrils"):
		return true
	return false


static func _is_true_heir(rec: Dictionary) -> bool:
	if float(rec.get("skin_metallic", 0.0)) > 0.05:
		return true
	var tid := str(rec.get("tier", "")).to_lower()
	if tid.contains("heir") or tid == "hero_warden_elder_of_sanctum" or tid == "hero_restorer_archon_of_veil":
		return true
	var arm: Variant = rec.get("armour", {})
	if arm is Dictionary:
		for v in (arm as Dictionary).values():
			var s := str(v).to_lower()
			if s.begins_with("stf_") or s.begins_with("s3j01_") or s.contains("_heir_") or s.contains("hero_warden_elder") or s.contains("hero_restorer_archon") or s.contains("silver_cuirass") or s.contains("archon_lorica"):
				return true
	return false


func _tinted(mat: Material, role: String, part: Dictionary, rec: Dictionary, gain: Dictionary, surf_fmt: int = 0) -> Material:
	if mat == null:
		return null
	if role == "eye":
		var sm := ShaderMaterial.new()
		sm.shader = EYE_SHADER
		sm.set_shader_parameter("tex", (mat as BaseMaterial3D).albedo_texture)
		var c := Color(rec.get("eye_color") if rec.get("eye_color") != null else "#5a3a22").srgb_to_linear()
		var g := float(gain.get("eye", 1.0))
		sm.set_shader_parameter("tint", Vector3(c.r * g, c.g * g, c.b * g))
		var sk_hex: String = str(rec.get("skin") if rec.get("skin") != null else "#c58c63")
		var sk_c: Color = Color(sk_hex).srgb_to_linear()
		var sk_g: float = float(gain.get("skin", 1.0)) * 0.56
		sm.set_shader_parameter("lid_tint", Vector3(sk_c.r * sk_g, sk_c.g * sk_g, sk_c.b * sk_g))
		var is_cflit: bool = _is_cflit_qbon(rec)
		var sc_raw: Variant = rec.get("sclera_color")
		if sc_raw == null:
			sc_raw = rec.get("sclera_tint")
		var sc_vec: Vector3 = Vector3.ONE
		if sc_raw != null and str(sc_raw) != "":
			var sc_lin: Color = Color(str(sc_raw)).srgb_to_linear()
			sc_vec = Vector3(minf(1.0, sc_lin.r * 1.35), minf(1.0, sc_lin.g * 1.35), minf(1.0, sc_lin.b * 1.35))
		elif is_cflit:
			var sc_def: Color = Color("#3d264a").srgb_to_linear()
			sc_vec = Vector3(minf(1.0, sc_def.r * 1.35), minf(1.0, sc_def.g * 1.35), minf(1.0, sc_def.b * 1.35))
		var nict_raw: Variant = rec.get("nictitating")
		var nict_base: float = float(nict_raw) if nict_raw != null else (0.42 if is_cflit else 0.0)
		sm.set_shader_parameter("sclera_tint", sc_vec)
		sm.set_shader_parameter("nictitating", nict_base)
		sm.set_meta("cflit_eye", is_cflit or nict_base > 0.0)
		sm.set_meta("base_nictitating", nict_base)
		sm.set_meta("cur_nictitating", nict_base)
		_eye_mats.append(sm)                 # the gaze (_gaze) sets its turn every frame
		return sm
	if role == "pattern":                # a frog's skin (tools/amphibian.py): the record's colours by its pattern
		var bm := mat as BaseMaterial3D
		var pm := ShaderMaterial.new()
		pm.shader = PATTERN_SHADER
		pm.set_shader_parameter("tex", bm.albedo_texture)
		if bm.normal_enabled and bm.normal_texture != null:
			pm.set_shader_parameter("ntex", bm.normal_texture)
			pm.set_shader_parameter("nscale", bm.normal_scale)
		pm.set_shader_parameter("rough", bm.roughness)
		_pattern_set(pm, rec, gain)
		return pm
	var m2 := mat.duplicate() as BaseMaterial3D
	if role == "iris":                   # an animal's eye (amphibian.iris_texture): its texture tinted by the eye colour
		var pat := _pattern_of(rec)
		var ec = rec.get("eye_color") if rec.get("eye_color") != null else pat.get("eye_color", "#5a3a22")
		m2.albedo_color = _lin(ec, 1.0)
		return m2
	if part["role"] == "armour":
		var dye0 = rec.get("dye", {}).get(part["slot"])
		if part["slot"] != "feet":
			m2.albedo_color = Color(dye0) if dye0 != null else Color.WHITE
		return _garment(m2, part, rec, surf_fmt)
	if role == "skin":
		var sk = _pattern_colours(rec)["skin"] if not _pattern_of(rec).is_empty() else (rec.get("skin") if rec.get("skin") != null else "#d6ad8f")
		m2.albedo_color = _lin(sk, float(gain.get("skin", 1.0)))
		if _is_true_heir(rec):
			var sm := float(rec.get("skin_metallic", 0.78))
			m2.metallic = clampf(sm if sm > 0.05 else 0.78, 0.55, 0.92)
			m2.roughness = 0.28
			m2.clearcoat_enabled = true
			m2.clearcoat = 0.30
			m2.clearcoat_roughness = 0.22
	elif role == "hair":
		m2.albedo_color = _lin(rec.get("hair_color") if rec.get("hair_color") != null else "#4a3424", float(gain.get("hair", 1.0)))
		if _is_true_heir(rec):
			m2.metallic = 0.55
			m2.roughness = 0.32
	elif role == "coat":                 # a therian's head (tools/heads.py): its shades times the coat's colour
		m2.albedo_color = _lin(rec.get("hair_color") if rec.get("hair_color") != null else "#4a3424", float(gain.get("coat", gain.get("hair", 1.0))))
	else:
		var dye = rec.get("dye", {}).get(part["slot"]) if part["role"] == "armour" else null
		m2.albedo_color = Color(dye) if dye != null else Color.WHITE
	return m2


## every joint as at rest, placed where this build has it. (Skeleton3D's own reset_bone_poses places them as the plain body's
## are: a tall one tied up had the knees 13 cm too near the hips, and kept them there)
func rest_joints() -> void:
	skeleton.reset_bone_poses()
	for i in (skel["joints"] as Array).size():
		skeleton.set_bone_pose_position(i, morph["t"][i])


func rest_pose() -> void:
	picked_up()
	var J: Array = skel["joints"]
	for i in J.size():
		skeleton.set_bone_pose_rotation(i, KChar._q(J[i]["r"]))
	skeleton.set_bone_pose_position(_hips, morph["t"][_hips])
	_sat = Vector3.ZERO
	_down = 0.0
	_after_clip(-1.0)


# ---- holding props (data/props.json; the twin of hold() in 50-figure.js) ----
# hold({"R": "sword", "L": "shield", "both": false}): each prop's GLB under a BoneAttachment3D on its hand bone, at the
# grip frame skeleton.json 'hands' gives (the props are modelled in it); that hand's fingers close round it every
# frame in the prop's grip style (fist, trigger, wide). both: the left hand takes hold of the right's prop too, at its
# support (_two_hands). A prop with a string (the bow) gets it drawn live, and an arrow while the right hand draws
var held := {"R": null, "L": null, "R2": null, "L2": null, "both": false}
var props := {}                          # data/props.json by id
var clip_data := {}                      # data/clips.json clips by key: hold, two_hands, face, nock, lead_left
var faces := {}                          # data/clips.json faces for this body (the man's for a body without its own)
var all_faces := {}                      # full data/clips.json faces dict (includes mod_head_lizard snout overrides)
var face_w := 0.0                        # how far _to_face took the clip's hand to the face (0..1)
var blade_need: Array = []               # _blade_clear: how deep the blade was in, per pass (tools, tests)
var stock_need: Array = []               # _blade_clear: how deep a gun's stock was in the upper arms, per pass
var off_need := 0.0                      # _off_hand: how deep the empty hand still is in the other hand's blade
var reach := 0.0                         # how far short of its hold the left hand fell (_two_hands)
var jaw_need := 0.0                      # how deep the support arm is still in the jaw or skull (_elbow_down)
var drawn := false                       # the bow string is pulled
var _holders := {}
var _bow := {}
var _hangs := {}                         # side -> {pivot, axis}: a prop that hangs or stands level (_hang)
var _tassel_map := {}                    # side -> dynamic 2-segment weapon tassel state (_tassels)
var auto_edible := true                  # live mouth-contact bite/sip progression in _to_face
var _edible_state := {}                  # side -> {step, was_at_mouth, last_t, clip}
var _blade_kept := {}                    # side -> the wrist's turn kept from the frame before (_blade_clear)
var _face_off := {}                      # face point -> its offset in the head joint's frame
var _saved: Array[Quaternion] = []
var _hold2 := 1.0
const GAP := 0.1
const OVER := 0.25                      # seconds the left hand takes round the right one to its other side (_two_hands), and a fist to close or open (_grip)
const LEAD_IN := 0.2                    # seconds the hold takes into lead_left's (_slide): over before the last steps of the clips' 0.25 s fade, its longest
const LEAD_OUT := 0.45                  # and back out of it: within the fade the hand's way round came on top of the fade's own steps
const TURN := GAP * PI / 2.0            # half that way round, a circle of GAP
const BAND := 0.05                      # metres short of the left arm's reach at which the limit it sets on the hand's place begins to let go
const SLIDE := 3.0                      # metres a second the left hand slides along the haft at most (a step of a fade moved it 16 cm; at 2 the forearms closed to 5 cm as Blunt swing began)
var _two_way := NAN                     # where the left hand is on its way along the haft and round the right one (_two_hands); NAN: nothing to remember
var _lead := 0.0                        # how far the hold is over into lead_left's (0..1)
var _afresh := true                     # the next step takes its clip's hold at once (_slide): hold(), rest_pose() or a still has just put it in place, or the step before had no grip
var _seen := ""                         # the clip the last step with a grip had, and the moment of it (_grip)
var _seen_at := -1.0                    # ... NAN: it has been laid down at once since (stay_at_end)
const OFF_BY := 0.45                    # clip seconds into a clip by which the left hand has let go of what the clip before it held in both (two_when; _two_hands), from its first step on,
const ON_FROM := 0.25                   # from which it takes hold again, the fade over (its first steps are a hand's longest: both at once, that took it 0.8),
const ON_BY := 0.6                      # and by which it has: it has half a metre to go, and in less time it goes further in a step than the fade has it go
const EASES := 0.35                     # the last share of that way over which it slows down (_on_its_way)
const CLEAR_OVER := 0.25                # clip seconds a clip takes, from its start, to go over into its own clear_jaw: as long as the fade
var _both := 1.0                        # both hands' weight (two_when) as the step before had it,
var _jaw_clear := 0.0                   # how much of clear_jaw's swing of the elbow (0..1),
var _hands_low := 0.0                   # and how far down clear_jaw had both hands, metres
const LET_UP := 6.5                     # metres a clip second they come up from there at most (slower, the blow has fallen before they are up)
var _begun: Array[float] = [1.0, 0.0, 0.0]   # those three as they were when the clip began: what it goes over from
var _since := INF                       # clip seconds since then (_slide); INF: its own at once
const MOVE := 0.45
const TWIST := 0.5                      # the share of the hand's twist about the forearm the forearm takes (_untwist)
const ONTO_S := 0.35                    # seconds the left hand takes from the ground onto the haft as one gets up (_onto)
const ROLL := 10.0                      # radians a second it rolls round the haft at most, and an elbow round the line from the shoulder to the hold (_ease),
const ROLL_FORE := 15.0                 # and the left forearm round itself (at ROLL the wrist stays wrung for half as long again)
const ROUNDS := 2                       # times the left hand is turned to the arm, and the arm laid to it (_roll)
const WRING := deg_to_rad(220.0)        # how far the hand may be turned on the forearm before that goes round to share the other way of the circle (_untwist)
var _onto := 1.0                        # how far it is onto the haft (0..1): one who gets up leans on it first (_left_free)
var _onto_turn := Quaternion.IDENTITY   # ... on its way there: its turn off the hold's, as it was in the last step,
enum {HAND, FORE, ELBOW, ELBOW_R}       # what of the arms turns round a line of its own: the left hand, its forearm, the elbows (_ease)
var _eased := {}                        # each of them in the last step: [its line, the way it pointed], as the chest had them
var _brings := false                    # whether the right arm brings the thing in for the left one, or its elbow is on its way back from there (_two_hands)
var _going := {}                        # letting go, the left arm's joints in the last step: [the way round to the hold, how far behind that it was] (_part_way)
var _chest := Quaternion.IDENTITY       # the chest's turn in this one
# (raised, it clears more, but the forearm is wrung past what an arm does)
const CLEAR_ELBOW := Vector3(1.0, 0.25, -0.5)    # the left elbow's way out of the trunk, and
const CLEAR_WAY := Vector3(0.5, 0.6, 0.6)        # that of the thing held: to the left, forward and up, as the chest has them (_clear_trunk)
const CLEAR_MOST := 0.2                 # metres it goes that way at most,
const CLEAR_S := 0.5                    # metres a second,
const CLEAR_RATE := 30.0                # and a second for each metre the arm is in too deep
const CLEAR_LEFT := 0.01                # metres of the arm's thickness that may stay in
var _clear := NAN                       # how far it is (0..CLEAR_MOST); NAN: nothing to go on from, as far as it goes at once
var clear_off := false                  # tools: the hold without _clear_trunk
var _carried := []                      # the arms' joints as the pose had them, and as the last hold left them (_two_hands)
var _laid := false                      # a host has laid the thing where it is (aim_hold): it stays there
var _h_ax := Vector3.ZERO                # the left hand's axis (wrist to knuckles) in its grip frame (_two_hands)


func _holder(side: String) -> Node3D:
	if not _holders.has(side):
		var h: Dictionary = skel["hands"][side]
		var att := BoneAttachment3D.new()
		att.name = "Hold" + side
		skeleton.add_child(att)
		att.bone_idx = int(h["bone"])
		var g := Node3D.new()
		g.transform = _grip_t(side)
		att.add_child(g)
		_holders[side] = g
	return _holders[side]


func _hip_sheath_holder(side: String) -> Node3D:
	var key := "HipSheath_" + side
	if not _holders.has(key):
		var att := BoneAttachment3D.new()
		att.name = key
		skeleton.add_child(att)
		var hips_idx := skeleton.find_bone("mixamorig:Hips")
		if hips_idx < 0:
			hips_idx = skeleton.find_bone("Hips")
		att.bone_idx = maxi(0, hips_idx)
		var g := Node3D.new()
		var sgn := 1.0 if side.begins_with("L") else -1.0
		# Hang diagonally along the outer hip belt, tip angled back & down (never wielded in hand!). Every sheath hangs
		# from its mouth down -y, so a turn about x of +54 sends the tip back (-z); -54 had it out in front, the scabbard
		# reversed (the owner, 2026-12-06; 50-figure.js hipSheathGroup turns it +0.68 rad)
		g.position = Vector3(sgn * 0.165, -0.055, 0.015)
		g.rotation_degrees = Vector3(54.0, sgn * 14.0, -sgn * 14.0)
		att.add_child(g)
		_holders[key] = g
	return _holders[key]


func _slim_thick_weapon_handle(m: Node3D, prop_id: String, p_kind: String) -> void:
	if p_kind not in ["spear", "staff", "polearm", "sword", "axe", "mace"]:
		return
	var is_shaft := p_kind in ["spear", "staff", "polearm"]
	var is_msh := prop_id.to_lower().begins_with("msh_")
	if not is_shaft and not is_msh:
		return
	var mn := Vector3(1e9, 1e9, 1e9)
	var mx := Vector3(-1e9, -1e9, -1e9)
	var found := false
	for pmi in m.find_children("*", "MeshInstance3D", true, false):
		var gmi := pmi as MeshInstance3D
		if gmi == null or gmi.mesh == null:
			continue
		var ab := gmi.mesh.get_aabb()
		mn = Vector3(minf(mn.x, ab.position.x), minf(mn.y, ab.position.y), minf(mn.z, ab.position.z))
		mx = Vector3(maxf(mx.x, ab.end.x), maxf(mx.y, ab.end.y), maxf(mx.z, ab.end.z))
		found = true
	if not found:
		return
	var sz := mx - mn
	# Find the primary length axis and slim the two transverse cross-section axes if chunky
	var long_ax := 1
	if sz.x >= sz.y and sz.x >= sz.z:
		long_ax = 0
	elif sz.z >= sz.x and sz.z >= sz.y:
		long_ax = 2
	var cross_min := minf(sz.x, sz.z) if long_ax == 1 else (minf(sz.y, sz.z) if long_ax == 0 else minf(sz.x, sz.y))
	var target_cross := 0.032 if is_shaft else 0.038
	if cross_min <= target_cross * 1.15:
		return
	var radial_s := clampf(target_cross / maxf(cross_min, 0.001), 0.56 if is_shaft else 0.72, 0.88)
	var sc := m.scale
	if long_ax == 0:
		m.scale = Vector3(sc.x, sc.y * radial_s, sc.z * radial_s)
	elif long_ax == 1:
		m.scale = Vector3(sc.x * radial_s, sc.y, sc.z * radial_s)
	else:
		m.scale = Vector3(sc.x * radial_s, sc.y * radial_s, sc.z)


func _grip_t(side: String) -> Transform3D:
	var gr: Array = skel["hands"][side]["grip"]
	return Transform3D(Basis(Quaternion(gr[3], gr[4], gr[5], gr[6])), Vector3(gr[0], gr[1], gr[2]))


const SHIELD_TURN := 50.0      # degrees a shield held in one hand turns about the thumb, from the grip frame (hold)
const SHIELD_ROLL := -10.0
const SHIELD_OUT := 0.02       # metres the board is set out along its face from the fist
const SHIELD_ROLL_TALL := -20.0  # a tall board (a tower shield, a scutum: SHIELD_TALL_R0..R1 m from grip to rim) rolls
const SHIELD_OUT_TALL := 0.06    # further and stands further out, or its foot swings into the thigh on the stride
const SHIELD_TALL_R0 := 0.50
const SHIELD_TALL_R1 := 0.62


## the reach of a held shield's board from its grip along its height or width (the board in the prop's YZ plane)
static func _shield_radius(m: Node3D) -> float:
	var b := _prop_box(m)
	return maxf(maxf(absf(b.position.y), absf(b.end.y)), maxf(absf(b.position.z), absf(b.end.z))) * absf(m.scale.y)


## a held prop's box in its own frame, from its meshes' boxes
static func _prop_box(m: Node3D) -> AABB:
	var out := AABB()
	var any := false
	for mi_v: Variant in m.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi.mesh == null:
			continue
		var tr := Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != m:
			if n is Node3D:
				tr = (n as Node3D).transform * tr
			n = n.get_parent()
		var bb: AABB = tr * mi.mesh.get_aabb()
		out = out.merge(bb) if any else bb
		any = true
	return out


const POT_AHEAD := 0.05        # metres from the fist to the middle of a pot held by its handle (0.10 and 0.13; a cup's is within 0.02)

# a prop is modelled in the right hand's grip frame, +Y past the thumb; the left hand's +Y is past the little finger, so there
# an upright prop (a cup) and a food with a bite of its own (props.json point) go half round the grip's X and come out at the
# thumb again: unturned, a skewer's first piece at the lips put the fist over the eyes. A food with a point_l stays as it is
# modelled: a flatbread lies along the fingers, and turned it lay over the wrist
func _half_round(side: String, id: Variant) -> bool:
	if side[0] != "L" or id == null:
		return false
	var p: Dictionary = props.get(id, {})
	if p.get("upright") != null:
		return float(p["upright"][1]) != 0.0
	return p.get("point") != null and p.get("point_l") == null and _is_food(p)


func _is_food(p: Dictionary) -> bool:
	return p.get("edible") is Dictionary and String((p["edible"] as Dictionary).get("kind", "")) == "food"


## `want` (as hold() takes it) with the two hands changed over when `clip` lifts the wrong one: a sip or a bite lifts the hand
## its face record names, and the drink or the food belongs there. An activity's row names one hand for every clip it is played
## with, and `drink` lifts the left where `sit_drink` lifts the right. Named nothing for either hand, the lifted one has what the
## clip is made round (its own hold's first: the conch of the islanders' call). Any other clip, and a prop held in both hands, as
## it was
func hold_for(clip: String, want: Dictionary) -> Dictionary:
	var fc: Variant = (clip_data.get(clip, {}) as Dictionary).get("face")
	if not fc is Dictionary or not String(fc["at"]) in ["sip", "mouth"] or bool(want.get("both", false)):
		return want
	var up := String(fc["hand"])
	var down := "L" if up == "R" else "R"
	var own: Array = (clip_data[clip].get("hold", {}) as Dictionary).get(up, [])
	if want.get(up) == null and want.get(down) == null and not own.is_empty():
		return {up: own[0]}
	if _for_mouth(clip, want.get(down)) <= _for_mouth(clip, want.get(up)):
		return want
	var out := want.duplicate()
	out[up] = want[down]
	out[down] = want.get(up)
	return out


# how well a prop suits a sip or a bite clip: 2 what the clip is for (its own hold names it for the lifted hand, or names others
# of its kind), 1 a food in a clip that drinks or a drink in one that eats, 0 anything else (a tray, a pot, an empty hand)
func _for_mouth(clip: String, id: Variant) -> int:
	var own: Array = (clip_data[clip].get("hold", {}) as Dictionary).get(clip_data[clip]["face"]["hand"], [])
	var kind := _edible_kind(id)
	if own.has(id) or (kind != "" and own.any(func(o: Variant) -> bool: return _edible_kind(o) == kind)):
		return 2
	return int(kind != "")


func _edible_kind(id: Variant) -> String:   # "food" or "drink", else ""
	return String((props.get(id, {}).get("edible", {}) as Dictionary).get("kind", ""))


## a prop's scene, read from its file the first time (a few milliseconds, a third of a second for a big one) and kept
static func prop_scene(path: String) -> Node:
	if not _prop_cache.has(path):
		_prop_cache[path] = _scene(path)
	return _prop_cache[path]


func hold(want: Dictionary) -> void:
	if not skel.has("hands"):
		return
	held["both"] = bool(want.get("both", false))
	for side in _hands():
		var id = want.get(side)
		if held[side] == id:
			continue
		held[side] = id
		var holder := _holder(side)
		for ch in holder.get_children():
			holder.remove_child(ch)
			ch.queue_free()
		var hip_key: String = "HipSheath_" + String(side)
		if _holders.has(hip_key):
			for hch in (_holders[hip_key] as Node3D).get_children():
				(_holders[hip_key] as Node3D).remove_child(hch)
				hch.queue_free()
		if side == "L":
			if not _bow.is_empty() and _bow.get("hand_arrow") != null and (_bow["hand_arrow"] as Node3D).get_parent() != null:
				(_bow["hand_arrow"] as Node3D).get_parent().remove_child(_bow["hand_arrow"])
			_bow = {}
		_hangs.erase(side)
		_tassel_map.erase(side)
		_edible_state[side] = {"step": 0, "was_at_mouth": false, "last_t": -1.0, "clip": ""}
		if id != null:
			var p_kind := String(props.get(id, {}).get("kind", "")).to_lower()
			var id_low := String(id).to_lower()
			var is_sheath := (p_kind == "sheath") or id_low.contains("scabbard") or id_low.contains("sheath")
			var rel_glb := String(props.get(id, {}).get("glb", "pieces/props/%s.glb" % id))
			var prop_path := "%s/%s" % [dir, rel_glb]
			var m: Node = prop_scene(prop_path).duplicate()
			if crowd_lite and m != null:
				for pmi in m.find_children("*", "MeshInstance3D", true, false):
					var gmi := pmi as MeshInstance3D
					gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					gmi.visibility_range_end = 58.0
					gmi.visibility_range_end_margin = 6.0
			if is_sheath:
				var hip_holder := _hip_sheath_holder(side)
				hip_holder.add_child(m)
				if m is Node3D:
					(m as Node3D).scale *= 0.85
				continue
			holder.add_child(m)
			if m is Node3D:
				_slim_thick_weapon_handle(m as Node3D, String(id), p_kind)
			var ts_root := m.find_child("Tassel_0", true, false) as Node3D if m != null else null
			var ts_tip := m.find_child("Tassel_0_tip", true, false) as Node3D if m != null else null
			if ts_root != null:
				var l1_v := ts_tip.position.z if (ts_tip != null and ts_tip.position.z > 0.01) else 0.132
				var l2_v := 0.205
				if ts_root.has_meta("extras") and typeof(ts_root.get_meta("extras")) == TYPE_DICTIONARY and ts_root.get_meta("extras").has("l2"):
					l2_v = float(ts_root.get_meta("extras")["l2"])
				_tassel_map[side] = {"root": ts_root, "tip": ts_tip, "l1": l1_v, "l2": l2_v, "init": false, "p0": Vector3.ZERO, "w1": Vector3.ZERO, "p1": Vector3.ZERO, "w2": Vector3.ZERO, "p2": Vector3.ZERO}
			# a prop that hangs (a bucket, a lantern) or stands level (a bowl) turns on a pivot at the grip (_hang)
			var hg = props.get(id, {}).get("hang")
			if hg != null and side.length() == 1 and m is Node3D:
				var pv := Node3D.new()
				holder.remove_child(m)
				pv.add_child(m)
				holder.add_child(pv)
				var ax := Vector3(hg[0], hg[1], hg[2]).normalized()
				var e1 := Vector3.UP.cross(ax)
				if e1.length_squared() < 1e-8:
					e1 = Vector3.RIGHT.cross(ax)
				e1 = e1.normalized()
				_hangs[side] = {"pivot": pv, "axis": ax, "e1": e1, "e2": ax.cross(e1), "clear": props.get(id, {}).get("hang_clear")}
			# in a lower hand a prop with low_turn turns about its handle (the shield stands up and faces out)
			var turn := float(props.get(id, {}).get("low_turn", 0))
			if side.length() > 1 and turn != 0.0 and m is Node3D:
				(m as Node3D).rotation.y = (1.0 if side[0] == "L" else -1.0) * deg_to_rad(turn)
			elif side.length() == 1 and String(props.get(id, {}).get("kind", "")) == "shield" and m is Node3D:
				# turned about the thumb so the forearm lies behind the board, and the board set out along its face by 2 cm
				# (the owner's review of 2026-12-14, "shield clips arm during walk": at 21 degrees the forearm stood 14 cm
				# through a 0.8 m board on every frame of the walk; tests/character/shield_clear_probe.gd sweeps the turn
				# against the forearm, the legs and the trunk, and 50 / -10 / 2 cm is clear of all three on the walk)
				# (a tall board takes SHIELD_ROLL_TALL / SHIELD_OUT_TALL: at -10 / 2 cm a 0.7 m tower shield's foot stood 8 cm
				# into the thigh on the stride; -20 / 6 cm clears arm and leg)
				var sh_sgn := 1.0 if side == "L" else -1.0
				var sh_r := _shield_radius(m as Node3D)
				var sh_t := smoothstep(SHIELD_TALL_R0, SHIELD_TALL_R1, sh_r)
				(m as Node3D).rotation_order = EULER_ORDER_XYZ
				(m as Node3D).rotation = Vector3(0.0, sh_sgn * deg_to_rad(SHIELD_TURN), sh_sgn * deg_to_rad(lerpf(SHIELD_ROLL, SHIELD_ROLL_TALL, sh_t)))
				(m as Node3D).position = Vector3(-0.015 * sh_sgn, 0.0, 0.0) + (m as Node3D).basis.orthonormalized() * Vector3(-lerpf(SHIELD_OUT, SHIELD_OUT_TALL, sh_t), 0.0, 0.0)
			elif _half_round(String(side), id) and m is Node3D:
				# a right hand's pot goes round the fingers' axis: its body stands ahead of the fist that has it by the handle, and
				# round X it lay back over the forearm (a drink or a food goes round X, as its contact point does: _own_point)
				if props[id].get("edible") == null and props[id].get("hand") == "R" and _prop_box(m as Node3D).get_center().z > POT_AHEAD:
					(m as Node3D).rotation.z = PI
				else:
					(m as Node3D).rotation.x = PI
			_edible_state[side] = {"step": 0, "was_at_mouth": false, "last_t": -1.0, "clip": ""}
			_apply_edible_step(side, 0)
			if side == "L" and props.get(id, {}).has("string"):
				_make_bow(holder, props[id])
	# (over the clip's own pose: the last step has bent him over it as he carries himself, and he was bent as far again, his shoulders by 34 degrees)
	if _in_clip() and not (lying or _lie != null or _in_a_fall()):
		_unturn(0.0)
		_unshift()
		_advance(0.0)
		skeleton.set_bone_pose_position(_hips, _hips_clip())
	_after_clip(-1.0)


# ---- detachable carrier slots (Slot_*) & progressive bite/sip edibles (Bite_*, Sip_*; twin of 50-figure.js) ----
# - For "food" (stages = ["Bite_0", "Bite_1", "Bite_2"], N = stages.size()): eaten = clampi(roundi((1.0 - fraction) * N), 0, N);
#   stages[0 .. eaten-1] are hidden and stages[eaten .. N-1] stay visible (1.0 whole -> 0.0 completely eaten).
# - For "drink" (stages = ["Sip_0", "Sip_1", "Sip_2"], N = stages.size()): drunk = clampi(roundi((1.0 - fraction) * N), 0, N);
#   ONLY stages[drunk] is visible when drunk < N, and ALL stages are hidden when drunk == N, eliminating internal
#   liquid-meniscus Z-fighting while stepping cleanly from full -> mid -> low -> empty glass.
func _walk_prop_nodes(root: Node, out: Array) -> void:
	if root == null:
		return
	for ch in root.get_children():
		if ch is Node3D:
			out.append(ch)
		_walk_prop_nodes(ch, out)


func set_prop_slot(side: String, slot_name: String, vis: bool) -> void:
	if not _holders.has(side) or slot_name == "":
		return
	var nodes: Array = []
	_walk_prop_nodes(_holders[side], nodes)
	for nd in nodes:
		if String((nd as Node3D).name) == slot_name:
			(nd as Node3D).visible = vis


func detach_prop_slot(side: String, slot_name: String) -> String:
	var found: Node3D = null
	if _holders.has(side) and slot_name != "":
		var nodes: Array = []
		_walk_prop_nodes(_holders[side], nodes)
		for nd in nodes:
			if String((nd as Node3D).name) == slot_name:
				(nd as Node3D).visible = false
				if found == null:
					found = nd as Node3D
	var id = held.get(side)
	var mapped := ""
	if id != null and props.has(id):
		var slots = props[id].get("slots", {})
		if slots is Dictionary:
			mapped = String(slots.get(slot_name, ""))
	if mapped == "" and found != null and found.has_meta("extras") and typeof(found.get_meta("extras")) == TYPE_DICTIONARY:
		mapped = String((found.get_meta("extras") as Dictionary).get("prop_id", ""))
	return mapped


func reset_prop_slots(side: String) -> void:
	if not _holders.has(side):
		return
	var nodes: Array = []
	_walk_prop_nodes(_holders[side], nodes)
	for nd in nodes:
		if String((nd as Node3D).name).begins_with("Slot_"):
			(nd as Node3D).visible = true


func _edible_spec(side: String) -> Dictionary:
	var id = held.get(side)
	if id != null and props.has(id):
		var ed = props[id].get("edible")
		if ed is Dictionary and ed.get("stages") is Array and not (ed["stages"] as Array).is_empty():
			return ed
	if not _holders.has(side):
		return {}
	var nodes: Array = []
	_walk_prop_nodes(_holders[side], nodes)
	var sips: Array = []
	var bites: Array = []
	for nd in nodes:
		var nm := String((nd as Node3D).name)
		if nm.begins_with("Sip_") and nm.substr(4).is_valid_int() and not (nm in sips):
			sips.append(nm)
		elif nm.begins_with("Bite_") and nm.substr(5).is_valid_int() and not (nm in bites):
			bites.append(nm)
	if not sips.is_empty():
		sips.sort_custom(func(a: String, b: String) -> bool: return int(a.substr(4)) < int(b.substr(4)))
		return {"kind": "drink", "stages": sips}
	if not bites.is_empty():
		bites.sort_custom(func(a: String, b: String) -> bool: return int(a.substr(5)) < int(b.substr(5)))
		return {"kind": "food", "stages": bites}
	return {}


func _apply_edible_step(side: String, step: int) -> void:
	if not _holders.has(side):
		return
	var ed := _edible_spec(side)
	var stages: Array = ed.get("stages", [])
	var n := stages.size()
	if n == 0:
		return
	var k := clampi(step, 0, n)
	var is_drink := String(ed.get("kind", "")) == "drink"
	var nodes: Array = []
	_walk_prop_nodes(_holders[side], nodes)
	for nd in nodes:
		var idx := stages.find(String((nd as Node3D).name))
		if idx >= 0:
			(nd as Node3D).visible = (k < n and idx == k) if is_drink else (idx >= k)


func set_prop_edible(side: String, fraction: float) -> void:
	var ed := _edible_spec(side)
	var stages: Array = ed.get("stages", [])
	var n := stages.size()
	if n == 0:
		return
	var f := clampf(fraction, 0.0, 1.0)
	var step := clampi(roundi((1.0 - f) * float(n)), 0, n)
	if not _edible_state.has(side):
		_edible_state[side] = {"step": step, "was_at_mouth": false, "last_t": -1.0, "clip": ""}
	else:
		_edible_state[side]["step"] = step
	_apply_edible_step(side, step)


func _update_auto_edible(side: String, w: float) -> void:
	var ed := _edible_spec(side)
	var stages: Array = ed.get("stages", [])
	var n := stages.size()
	if n == 0 or player == null or _clip == "":
		return
	var is_loop := bool(_clip_info().get("loop", false))
	var cur_t := player.current_animation_position
	if not _edible_state.has(side):
		_edible_state[side] = {"step": 0, "was_at_mouth": false, "last_t": cur_t, "clip": _clip}
	var st: Dictionary = _edible_state[side]
	if String(st.get("clip", "")) != _clip:
		st["clip"] = _clip
		st["was_at_mouth"] = false
		st["last_t"] = cur_t
	else:
		var prev_t := float(st.get("last_t", -1.0))
		if is_loop and prev_t >= 0.0 and cur_t < prev_t - 0.05:
			st["was_at_mouth"] = false
			if int(st.get("step", 0)) > n:
				st["step"] = 0
				_apply_edible_step(side, 0)
		st["last_t"] = cur_t
	var was_m := bool(st.get("was_at_mouth", false))
	if not was_m and w >= 0.78:
		st["was_at_mouth"] = true
	elif was_m and w < 0.45:
		st["was_at_mouth"] = false
		var cur_step := int(st.get("step", 0))
		st["step"] = mini(cur_step + 1, n + 1) if is_loop else mini(cur_step + 1, n)
		_apply_edible_step(side, mini(int(st["step"]), n))


# posture (50-figure.js posture): after each clip his back, neck and head are pitched and his shoulders dropped and drawn back, by data/posture.json's
# entry for this body (the man's when it has none), plus the playing clip's own change ('clips', under the same body), eased in over the 0.25 s
# cross-fade as the page's mixer weights blend it. kchar_posture.gd does it, for who is stepped in full and for a crowd alike
const SLOT_RANK := {"legs": 0, "torso": 1, "head": 2}
const POSTURE_FADE := 0.25
const DOWN_FADE := 0.6                  # and so long it takes down onto the ground, and up from it
var posture := {}:
	set(to):
		posture = to
		_poise_of = ""
var posture_frame := "figure":          # 'frame': 'self' (a spine joint's own side axis as the clip turned it), 'joint' (the parent's), 'figure'
	set(to):
		posture_frame = to
		_poise_of = ""
var posture_clip_frames := {}:          # 'clipFrames': per clip, the frame it takes instead
	set(to):
		posture_clip_frames = to
		_poise_of = ""
var posture_clips := {}:                # clip -> degrees added while it plays
	set(to):
		posture_clips = to
		_poise_of = ""
var _pose_from := KCharPosture.angles({})     # the clip's change when the last play() began (by KCharPosture.KEYS)
var _pose_fade := POSTURE_FADE          # clip seconds since then
var _fade_s := POSTURE_FADE             # and how many the change takes
var _hips_from := 1.0                   # and the hips_scale it went by then,
var _sat_from := Vector3.ZERO           # and how it sat (_seat_in),
var _down_from := 0.0                   # and how far it was down on the ground (_down)
var _poise: KCharPosture = null
var _poise_of := ""                     # the clip that it is worked out for, for good; "" while he goes over into another
var _poise_let := 0.0                   # and how much of it was let go then (_let)
var _shifted := []                      # [bone, position before, position set] of the joints a get-up moved in the last step (kchar_rise.gd)


# what the clip that plays changes now, on the way there from what the last one did
func _pose_change() -> PackedFloat32Array:
	var change := KCharPosture.angles(posture_clips.get(_clip, {}))
	var there := in_clip()
	if there < 1.0:
		for i in change.size():
			change[i] = lerpf(_pose_from[i], change[i], there)
	return change


# how he is to hold himself now, in _poise; false if nothing says (`forced`: on the pose as it is, and nothing of a clip's: the chains' rest)
func _poised(forced := false) -> bool:
	if posture.is_empty() or not forced and (not _in_clip() or _let >= 1.0):
		if _poise != null:
			_poise.let_go()
		return false                        # the rest pose (the A-pose clothes are fitted in) stays as it is, and one who lies as the ground has him
	if _poise == null:
		_poise = KCharPosture.new(skeleton)
	if forced:
		_poise.settle(KCharPosture.angles(posture), posture_frame)
		_poise_of = ""
	elif _poise_of != _clip or _poise_let != _let:
		var by := KCharPosture.angles(posture)
		var change := _pose_change()
		var some := 1.0 - maxf(_let, 0.0)
		for i in by.size():
			by[i] += change[i]
			if i != KCharPosture.OWN:         # (a share, and no angle)
				by[i] *= some
		_poise.settle(by, str(posture_clip_frames.get(_clip, posture_frame)))
		_poise_let = _let
		_poise_of = _clip if in_clip() >= 1.0 else ""
	return true


# (`hangs`: with what hangs from his back)
func _posture(forced := false, hangs := false) -> void:
	if not _shifted.is_empty():
		_unshift()
	if _poised(forced):
		_poise.hold()
		if hangs:
			_poise.hold_what_hangs()


# the like for one of a crowd, in one go with what _feet, _down_to and _feet_back do for who is stepped in full: his feet stay where the clip has them
func _posture_crowd(dt: float) -> void:
	if not _shifted.is_empty():
		_unshift()
	var poised := _poised()
	if poised and _treads(_clip):
		_let_down(_poise.hold(true), dt)
		_poise.stand(_sunk)
		return
	_sunk = 0.0
	if poised:
		_poise.hold()


## the like for another skeleton of this body, on which `clip` plays by itself (KratorSimCrowd's shared far poses); null if there is nothing to hold
func poise_on(sk: Skeleton3D, clip: String) -> KCharPosture:
	if posture.is_empty():
		return null
	var poise := KCharPosture.new(sk)
	poise.settle(KCharPosture.angles(posture, posture_clips.get(clip, {})), str(posture_clip_frames.get(clip, posture_frame)))
	return poise


## the joints that stand somewhere else than the body has them, the last one moved last: [bone, where it belongs, where it stands]
func shifts() -> Array:
	return (_poise.shifts() if _poise != null else []) + _shifted


## and all of them back where they belong
func unshifted() -> void:
	_unshift()
	if _poise != null:
		_poise.let_go()


# the clips turn bones and never place them: the joints a get-up moved go back first each frame, unless something else (a
# morph) has placed them since. (Those the posture moves it puts back itself: KCharPosture)
func _unshift() -> void:
	for i in range(_shifted.size() - 1, -1, -1):
		var e: Array = _shifted[i]
		if skeleton.get_bone_pose_position(e[0]).is_equal_approx(e[2]):
			skeleton.set_bone_pose_position(e[0], e[1])
	_shifted.clear()


# ... nor do they turn every joint (a fighter's fall leaves the shoulders be, walk_head_basket the head, most kk_* clips
# half the spine), and the player leaves such a joint as it stands: the passes turned it on from where they had left it,
# step after step (the shoulders of one thrown went round five times a second, and stopped with the arms in the air). It
# goes back to where they found it first, unless something else has turned it since. In a step that has no clip to
# start from (dt below 0) it stays, as the other joints do
const LOOSE := ["Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand",
		"RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftToeBase", "RightToeBase"]
var _loose := {}                        # bone -> [its turn before the passes, the one they left it in]


func _unturn(dt: float) -> void:
	if _loose.is_empty():
		for n: String in LOOSE:
			if skeleton.find_bone(n) >= 0:
				_loose[skeleton.find_bone(n)] = [null, null]
	for b: int in _loose:
		var e: Array = _loose[b]
		var q := skeleton.get_bone_pose_rotation(b)
		if e[1] == null or q != e[1]:
			e[0] = q
		elif dt >= 0.0 and _in_clip():
			skeleton.set_bone_pose_rotation(b, e[0])


func _leave_turns() -> void:
	for b: int in _loose:
		_loose[b][1] = skeleton.get_bone_pose_rotation(b)


func _turned(b: int) -> Quaternion:
	return _gp(b).basis.get_rotation_quaternion() * skeleton.get_bone_global_rest(b).basis.get_rotation_quaternion().inverse()


# One who stays down. The posture is how a body carries itself, and one that lies is carried by the ground: kept, it held
# the head of someone fallen 10 cm off it (18 at most). So where the clip is the one to stay in at its end (`looping`: a
# fall, krator/party/kparty_combat.gd) it goes as the trunk goes down, comes back as the body gets up, and between lies
# as the clip lays it, as the light step draws it too. In a clip that goes back to a loop, or is one, it stays
const LET_S := 0.3                      # it goes, or comes, over at least so long
const LET_AT := [0.35, 0.65]            # the way from the hips to the neck climbs less than this of its length: it is down; more: up
var _let := 0.0                         # how much of the posture is gone; below 0: what is due, at once
var _stays := false                     # the clip is the one it stays down in
var _give := 0.0                        # how far _let and what goes with it may move in this step


func _let_go(dt: float) -> void:
	var to := 0.0
	_stays = _in_a_fall()
	if _stays:
		var nk := skeleton.find_bone("Neck")
		if nk >= 0:
			to = 1.0 - smoothstep(LET_AT[0], LET_AT[1], (_gp(nk).origin - _gp(_hips).origin).normalized().y)
	_give = INF if _let < 0.0 else maxf(dt, 0.0) / LET_S
	_let = move_toward(maxf(_let, 0.0), to, _give)


# ... and it lies on the ground: the clips of the falls end a hand's breadth over it, or in it. How the joints give for
# the body to lie (kchar_lie.gd) is worked out as it goes down
const KCharLie := preload("res://krator/character/kchar_lie.gd")
var _lie: KCharLie = null
## it lies on the ground, at rest: a host may leave it unstepped from here on. (KRagdoll and KCharLie.settle set it too)
var lying := false
## a point of the world -> the ground's height under it there, in the world. A host whose ground slopes sets it, and one
## who stays down lies along the slope; without it the ground is this node's own floor
var ground := Callable()


## the clip it is in is one it stays in
func _in_a_fall() -> bool:
	return _clip != "" and _clip == looping and (_at_end or player.get_animation(_clip).loop_mode == Animation.LOOP_NONE)


## in a fall it will stay down in, and not at rest yet
func is_falling() -> bool:
	return _stays and not lying and not (_at_end and (_lie == null or not _lie.lies))


## its host has it from here on and poses it (bound, sat up): it lies no more, nor is it eased out of lying
func picked_up() -> void:
	if _lie != null:
		_lie.let_go(self)
		_lie = null
	_rise = null
	_sits = null
	_goes = {}
	lying = false
	_let = -1.0


func _lie_down(dt: float) -> void:
	lying = false
	if _rise != null and _rise.held:     # (its host has it get up, and the get-up has not begun)
		_rise.hold(self)
		return
	if _stays and (_lie == null or _lie.clip != _clip):
		_lie = KCharLie.new()
		_lie.fall(self, _clip)
	if _lie != null:
		if _stays:
			_lie.bring_down(self, _let, _give, _at_end)
			lying = _lie.rests and _rise == null
		elif _let <= 0.0:
			_lie.let_go(self)
			_lie = null
	if _rise != null and not _rise.step(self, dt):
		_rise = null


# ... and it gets up from there
const KCharRise := preload("res://krator/character/kchar_rise.gd")
var _rise: KCharRise = null


## the next clip begins from the pose it lies in, wherever its host stands its node until then. `thrown`: it was thrown loose, and lies anyhow
func gets_up(thrown := false) -> void:
	_rise = KCharRise.new(self, thrown)
	_droop = 0.0                         # (its head lay)
	_sits = null
	_goes = {}


## the yaw to stand its node with then: the get-ups lie with the head behind them
func lying_yaw() -> float:
	var on := skeleton.global_basis if is_inside_tree() else skeleton.basis
	var d := on * (_gp(_hips).origin - _gp(skeleton.find_bone("Head")).origin)
	return atan2(d.x, d.z)


# ---- a rider's seat (krator/party/kmount.gd; Godot only, off unless a game asks): the hips and the legs held as a seated
# clip has them, whatever clip plays, so a rider strikes, flinches and turns from the waist up in the saddle. The thighs
# keep their way in the world as the clip turns the hips (they are turned back by the hips' turn from the seat's)
const SEAT_BONES := ["LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]
var _seat: Dictionary = {}               # {hips_q, hips_p (or null), bones: {bone index: Quaternion}}


## hold the legs as `clip` has them at its middle ("" lets them go). -> false if the clip is not the figure's
func seat_legs(clip: String) -> bool:
	_seat = {}
	if clip == "" or skeleton == null or player == null or not player.has_animation(clip) or _hips < 0:
		return clip == ""
	var a := player.get_animation(clip)
	var t := a.length * 0.5
	var bones := {}
	var hips_q: Variant = null
	var hips_p: Variant = null
	for k in a.get_track_count():
		var bi := skeleton.find_bone(String(a.track_get_path(k).get_concatenated_subnames()))
		if bi < 0:
			continue
		match a.track_get_type(k):
			Animation.TYPE_ROTATION_3D:
				if bi == _hips:
					hips_q = a.rotation_track_interpolate(k, t)
				elif skeleton.get_bone_name(bi) in SEAT_BONES:
					bones[bi] = a.rotation_track_interpolate(k, t)
			Animation.TYPE_POSITION_3D:
				if bi == _hips:
					hips_p = a.position_track_interpolate(k, t)
	if bones.is_empty():
		return false
	_seat = {"hips_q": hips_q if hips_q != null else skeleton.get_bone_pose_rotation(_hips), "hips_p": hips_p, "bones": bones}
	return true


func seated_legs() -> bool:
	return not _seat.is_empty()


func _hold_seat() -> void:
	if _seat.is_empty():
		return
	var back := skeleton.get_bone_pose_rotation(_hips).inverse() * (_seat["hips_q"] as Quaternion)
	var bones: Dictionary = _seat["bones"]
	for bi: int in bones:
		var q := bones[bi] as Quaternion
		skeleton.set_bone_pose_rotation(bi, (back * q).normalized() if skeleton.get_bone_parent(bi) == _hips else q)
	if _seat["hips_p"] != null:
		skeleton.set_bone_pose_position(_hips, (_seat["hips_p"] as Vector3) + morph["d"][_hips])


# ---- one its host has sat down (krator/party/kcaptives.gd: in a cage, on the bench of a cell; krator/sim_crowd.gd: a town's
# people on the ground; Godot only, off unless a game asks): it sits on what is there, whatever its build (kchar_sit.gd)
const KCharSit := preload("res://krator/character/kchar_sit.gd")
const SIT_EASE := 0.25                   # seconds, as play() fades from a clip to the next
var _sits: KCharSit = null
var _leans := Quaternion.IDENTITY        # the skeleton's turn with the slope it sits on
## the ground's way up where its node stands, in the world: one who sits on the ground sits along it
var ground_up := Vector3.UP


## the coat or skirt of one who sits on the ground lies on its legs and round it as the crowd's step lays it (_chains_lap), in
## the full step too: swung, it flew up as the hips went down, and came to lie otherwise than it had from further off
func _lies_on_lap() -> bool:
	return _sits != null and _sits.goes_down and not spring_sim


## in `clip`, which is put on next and at once (hold_out_cold), it sits on something `high` metres over what its node stands
## on: 0 on the floor itself, whatever its actor sat on; `back`: its back is so many metres behind the node; `room`: its
## clothes may lie so many to each side of it. As long as it is in that clip
func sits_on(clip: String, high: float, back := INF, room := INF) -> void:
	_sits = KCharSit.new(clip, high, back, room)


## put into `clip`, begun `from` seconds in, on the ground its node stands on (along its slope: ground_up), whatever its actor sat
## on: it goes down there in `seconds`, with none it sits there at once, and the next play() has it get up
func sit_down(clip: String, seconds := 0.0, from := 0.0) -> void:
	var s: KCharSit = KCharSit.on_ground(clip)
	if _sits != null:
		s.from = _sits.from
		_sits = null
	_go_from(seconds)
	play(clip, from, 0.0 if seconds > 0.0 else CUT)
	_sits = s


func _sit(dt: float) -> void:
	if dt < 0.0:                         # (then it is in the pose the last step left)
		return
	var there := 1.0
	if not _goes.is_empty():
		_goes["gone"] += dt
		there = smoothstep(0.0, 1.0, _goes["gone"] / _goes["in"])
	if _sits != null:
		var on := _clip == _sits.clip
		if on and not _sits.worked:
			_sits.work(self)
		if _sits.goes_down:
			_sits.k = there if on else 1.0 - there
			if on:
				_sits.put(self, 1.0)
				_sits.put_legs(skeleton, _hips)
			elif there >= 1.0:
				_sits = null
		else:
			_sits.k = move_toward(_sits.k, 1.0 if on else 0.0, dt / SIT_EASE)
			if _sits.worked and _sits.k > 0.0:
				_sits.put(self, _sits.some())
			else:
				_sits = null
	if _sits != null and _sits.goes_down or _leans != Quaternion.IDENTITY:
		lean_on(ground_up, _sits.k if _sits != null and _sits.goes_down else 0.0)
	if not _goes.is_empty():
		_go_over(there)


## the limbs no clip moves, after the passes that do (`posed`): the light step has none
func _sit_own(posed: bool) -> void:
	if _sits != null and _sits.worked and (posed or _sits.goes_down):
		_sits.bring_own(self, _sits.some(), posed)


## how it would sit on the ground in a clip, for a pose that is not its own (KratorSimCrowd._far_pose)
func ground_seat(clip: String) -> KCharSit:
	var s: KCharSit = KCharSit.on_ground(clip)
	s.work(self)
	return s


## the skeleton leaned with ground that goes `up` that way in the world, `some` of the way from upright
func lean_on(up: Vector3, some := 1.0) -> void:
	var q := Quaternion.IDENTITY
	if some > 0.0 and up != Vector3.UP and is_inside_tree():
		q = q.slerp(KCharLie._to((global_basis.inverse() * up).normalized()), some)
	if q == _leans:
		return
	_leans = q
	skeleton.basis = Basis(q).scaled(Vector3.ONE * size)


# ---- a stair or a slope under one who walks (krator/sim_crowd.gd: a town's people; Godot only, off unless a game asks): its
# feet go on the treads (kchar_climb.gd)
const KCharClimb := preload("res://krator/character/kchar_climb.gd")
var _climb: KCharClimb = null
## what its node is on, set by its host before each step ({}: the level). A stair, as seen up it, in metres: {at: how far past
## its foot the node is, y: how high over it, deep, high: a tread's, treads: how many, heads: the yaw of the way up it, up: 1 it
## goes up, -1 down, 0 it stands there or goes across, ends: {n: how high over its foot tread n is, where that is not
## (n + 0.5) * high; -1 the ground before it, `treads` the landing past it}}: the node goes by the line through the treads'
## middles. A landing may reach out over the stair: edge: where it begins, metres past the stair's foot, mids: {n: how far past
## its middle a foot goes on a tread some of which is under it}. Or a slope: {slope: its rise over its run, heads: the yaw of the
## way that goes so}
var climbs := {}


## how much further the clip goes in a step
func _pace(dt: float) -> float:
	if _climb == null:
		if climbs.is_empty():
			return _loco_advance(dt)
		_climb = KCharClimb.new()
	return _climb.pace(self, dt)


func _climb_on(dt: float) -> void:
	if _climb == null:
		return
	_climb.put(self, dt)
	if climbs.is_empty() and _climb.over():
		_climb = null


# There is no clip of one who sits down on the ground or gets up from it, and in a cross-fade each joint goes the short way
# from the one clip's turn to the other's: a foot went 20 cm through the ground. So the pose it was in goes over into the
# clip's: the hips and the feet straight there, the legs bent between them; and all of it from where its node was to where
# that is by now, turning as far (its host may have it turn as it sits down, or walk off at once another way: it neither
# slides away sitting nor spins round)
const GOES_FAR := 0.5                    # metres its node goes in a step at most, or it is put somewhere else: no way there
var _goes := {}                          # {q: its joints' turns, hips, feet: where they were, from its node, from: where that was, turn: how far it has turned since, at: where it was a step ago, gone, in: seconds}


func _go_from(seconds: float) -> void:
	_goes = {}
	if seconds <= 0.0 or not is_inside_tree() or not _in_clip():
		return
	var q: Array[Quaternion] = []
	for b in (skel["joints"] as Array).size():
		q.append(skeleton.get_bone_pose_rotation(b))
	var on := skeleton.transform
	_goes = {"q": q, "hips": on * _gp(_hips), "feet": [on * _gp(skeleton.find_bone("LeftFoot")), on * _gp(skeleton.find_bone("RightFoot"))],
		"from": global_position, "turn": 0.0, "at": global_transform, "gone": 0.0, "in": seconds}


## `some` of the way over
func _go_over(some: float) -> void:
	var was_at: Transform3D = _goes["at"]
	if some >= 1.0 or global_position.distance_to(was_at.origin) > GOES_FAR:
		_goes = {}
		return
	_goes["turn"] += was_at.basis.z.signed_angle_to(global_basis.z, Vector3.UP)
	_goes["at"] = global_transform
	var on := skeleton.transform
	var here := on.affine_inverse()
	var feet := [_gp(skeleton.find_bone("LeftFoot")), _gp(skeleton.find_bone("RightFoot"))]
	var hips_to := skeleton.get_bone_pose_position(_hips)
	var q: Array[Quaternion] = _goes["q"]
	q[_hips] = (here * (_goes["hips"] as Transform3D)).basis.get_rotation_quaternion()
	for b in q.size():
		skeleton.set_bone_pose_rotation(b, q[b].slerp(skeleton.get_bone_pose_rotation(b), some))
	skeleton.set_bone_pose_position(_hips, (here * (_goes["hips"] as Transform3D).origin).lerp(hips_to, some))
	for i in 2:
		var s: String = ["Left", "Right"][i]
		var was := here * (_goes["feet"][i] as Transform3D)
		_reach_arm(skeleton.find_bone(s + "UpLeg"), skeleton.find_bone(s + "Leg"), skeleton.find_bone(s + "Foot"), was.origin.lerp(feet[i].origin, some),
			was.basis.get_rotation_quaternion().slerp(feet[i].basis.get_rotation_quaternion(), some))
	var behind := here * Transform3D(Basis(Vector3.UP, (some - 1.0) * _goes["turn"]), global_basis.inverse() * (_goes["from"] - global_position) * (1.0 - some)) * on
	skeleton.set_bone_pose_position(_hips, behind * skeleton.get_bone_pose_position(_hips))
	skeleton.set_bone_pose_rotation(_hips, behind.basis.get_rotation_quaternion() * skeleton.get_bone_pose_rotation(_hips))


# ---- one out cold, held upright (krator/party/kcaptives.gd: tied to a pole, shut in a cage; Godot only, off unless a game
# asks): the body stays as a clip has it at one moment, gone through the passes as any other pose, its head hangs on its
# chest and its eyes are shut. The next clip played is its coming to: it lifts the head in LIFT_S seconds and looks up
const HANG := 55.0                       # degrees the head goes down from its rest on the chest, half of them in the neck: on every
                                         # build the chin is on the chest then, and a muzzle or a beak stands before it
const LIFT_S := 0.9
var out_cold := false
var _droop := 0.0                        # how far the head hangs: 0 to 1


## held so, `at` of the way through `clip` (0 to 1), from now on
func hold_out_cold(clip: String, at: float) -> void:
	if not player.has_animation(clip):
		return
	if _sits != null and _sits.clip != clip:
		_sits = null
	_goes = {}
	player.stop()                        # (or it would stay in the fade from the clip before)
	play(clip)
	player.seek(player.get_animation(clip).length * clampf(at, 0.0, 1.0), true)
	settle()
	_bf_last = -1.0
	out_cold = true
	_droop = 1.0
	for key: String in _cloth:           # (the cloth from where it lies in this pose, not from where the last one had it)
		_cloth[key]["reset"] = true
	_process(0.0)


func _hang_head(dt: float) -> void:
	_droop = 1.0 if out_cold else maxf(_droop - maxf(dt, 0.0) / LIFT_S, 0.0)
	if _droop <= 0.0 or _head < 0:
		return
	var bones := [skeleton.get_bone_parent(_head), _head]
	var chest := _turned(skeleton.get_bone_parent(bones[0]))
	var to: Array[Quaternion] = []       # (both worked out before either is turned: the head goes with the neck)
	for i in 2:
		var down := chest * Quaternion(Vector3.RIGHT, deg_to_rad(HANG * 0.5 * (i + 1))) * _rest_q(bones[i])
		to.append(_gp(bones[i]).basis.get_rotation_quaternion().slerp(down, smoothstep(0.0, 1.0, _droop)))
	for i in 2:
		var on := _gp(skeleton.get_bone_parent(bones[i])).basis.get_rotation_quaternion()
		skeleton.set_bone_pose_rotation(bones[i], (on.inverse() * to[i]).normalized())
	_gaze()                              # (the eyes go with it)


# ---- locomotion (kchar_locomotion.gd, Godot only; nothing below runs unless a mover asks) ----
# A mover that knows its body's ground speed calls, each frame before the figure is stepped, one of:
#   loco_set(speed, blend)   the figure picks the clip (idle, walk, jog, run), its rate, and with blend a second clip
#   loco_match(speed)        the clip stays the mover's own; only its rate is matched (a crowd walker)
# and asks loco_natural_speed("walk") for the speed a gait wants. play() clears both.
const KCharLocomotionScript := preload("res://krator/character/kchar_locomotion.gd")
const KCharFootIKScript := preload("res://krator/character/kchar_foot_ik.gd")
const LOCO_ORIGIN_N := 16                # samples of a gait clip its phase origin is measured from
var clip_rate := 1.0                     # the clip's playback rate over cadence (a mover's speed match); 1 = as authored
var lean := 0.0                          # rad, a mover's lean into its turn (KCharLocomotion.lean_angle; + = to the left)
var _lean_now := 0.0
var _loco := {}                          # the blend asked for: {b, w, b_idle, dphase}; empty = none
var _loco_i := -1                        # the gait (pick) or pair (blend) in use: the hysteresis' memory
var _loco_w := 0.0                       # the second clip's weight as drawn (eased to the one asked for)
var _loco_tab := []                      # the body's gait table and what it was made for
var _loco_tab_key := ""
var _loco_sets := {}                     # clip -> {anim, rot: [[bone, track]], hips_pos: track or -1, origin: 0..1 or -1}
var _loco_idle_t := 0.0                  # the idle's own time while it is the second clip
var _clip_groups := {}                   # clip -> its skeleton.json group


## the body's gaits, slowest first: [{gait, clip, speed (m/s on the ground at rate 1), period (s)}]
func loco_table() -> Array:
	var key := "%s|%.4f|%.4f" % [body, stride, cadence]
	if key != _loco_tab_key and player != null:
		_loco_tab_key = key
		_loco_tab = KCharLocomotionScript.gaits(skel.get("clips", []), stride, cadence, player.has_animation)
		for g in _loco_tab:                  # the clip's own length, not the list's rounded seconds
			g["period"] = player.get_animation(String(g["clip"])).length / maxf(cadence, 1e-3)
	return _loco_tab


## the ground speed (m/s) this body's `gait` ("walk", "jog", "run", or a clip's name) wants; 0 if it has none
func loco_natural_speed(gait := "walk") -> float:
	var v: float = KCharLocomotionScript.natural_speed(loco_table(), gait)
	if v <= 0.0:
		v = KCharLocomotionScript.root_speed(skel.get("clips", []), gait) * stride * cadence
	return v if v >= KCharLocomotionScript.MIN_ROOT_SPEED else 0.0


## the clip in play kept, its rate matched to the body's ground speed (within KCharLocomotion's range). -> the rate
func loco_match(speed: float) -> float:
	_loco = {}
	clip_rate = KCharLocomotionScript.match_rate(speed, loco_natural_speed(_clip)) if _clip != "" else 1.0
	return clip_rate


## the clip and rate for the body's ground speed (m/s, measured by the mover), and with blend_on the second clip of
## the speed blend. -> KCharLocomotion.pick's or blend's result (slip: m/s the feet still slide)
func loco_set(speed: float, blend_on := false, idle_clip := "idle") -> Dictionary:
	if player == null:
		return {}
	var tab := loco_table()
	var idle := idle_clip if player.has_animation(idle_clip) else "idle"
	var r: Dictionary = KCharLocomotionScript.blend(tab, speed, _loco_i, idle) if blend_on \
		else KCharLocomotionScript.pick(tab, speed, _loco_i)
	_loco_i = int(r["index"])
	var a := String(r["a"] if blend_on else r["clip"])
	var old_b := String(_loco.get("b", ""))
	var ph := _loco_phase()
	if a == "":
		if blend_on and ph >= 0.0 and not _loco.is_empty() and player.has_animation(idle):
			# coming to a stand out of the blend: the idle eased over the gait, then the idle alone (no fade: the
			# body is already there)
			if old_b == idle and _loco_w >= 0.98:
				_loco_swap(idle, _loco_idle_t)
				return r
			if old_b != idle:
				_loco_w = 0.0
			var per := 1.0
			for g in tab:
				if String(g["clip"]) == _clip:
					per = float(g["period"])
			_loco = {"b": idle, "w": 1.0, "b_idle": true, "dphase": KCharLocomotionScript.RATE_LO / per}
			return r
		# standing, or a body with no gait data: its walk as authored while it moves
		a = "walk" if tab.is_empty() and absf(speed) >= KCharLocomotionScript.STOP_SPEED and player.has_animation("walk") else idle
		if _clip != a and player.has_animation(a):
			play(a)
		_loco = {}
		clip_rate = 1.0
		return r
	var b := String(r["b"]) if blend_on else ""
	if b != "" and not player.has_animation(b):
		b = ""
	var w := float(r["w"]) if blend_on and b != "" else 0.0
	if _clip != a:
		if ph >= 0.0 and blend_on and not _loco.is_empty():
			# gait to gait inside the blend, no fade: the pair above starts with none of its upper clip, the pair
			# below with all of it (the clip that was the player's), and the weight eases from there
			var sa := _loco_set_of(a, true)
			var was := _clip
			_loco_swap(a, KCharLocomotionScript.clip_time(ph, (sa["anim"] as Animation).length, float(sa["origin"])))
			_loco_w = 1.0 if b == was else 0.0
		else:
			if _clip == idle and player.is_playing():
				_loco_idle_t = player.current_animation_position
			play(a)
			if ph >= 0.0:                   # gait to gait: the fade starts on the same foot
				var st := _loco_set_of(a, true)
				_loco_place(KCharLocomotionScript.clip_time(ph, (st["anim"] as Animation).length, float(st["origin"])))
			_loco_w = w
	elif b != old_b:
		_loco_w = 0.0
	clip_rate = float(r["rate"])
	_loco = {}
	if blend_on:
		_loco = {"b": b, "w": w, "b_idle": bool(r["b_idle"]), "dphase": float(r["dphase"])}
	return r


# the clip seconds to advance the player by this frame
func _loco_advance(dt: float) -> float:
	if _loco.is_empty() or _clip == "" or not player.has_animation(_clip):
		return dt * cadence * clip_rate
	return float(_loco["dphase"]) * dt * player.get_animation(_clip).length


# a clip's tracks by bone, and (a gait's) where in its cycle the left foot is furthest ahead
func _loco_set_of(clip: String, gait: bool) -> Dictionary:
	var st: Dictionary = _loco_sets.get(clip, {})
	if st.is_empty():
		var a := player.get_animation(clip)
		var rot := []
		var hp := -1
		for k in a.get_track_count():
			var bi := skeleton.find_bone(String(a.track_get_path(k).get_concatenated_subnames()))
			if bi < 0:
				continue
			match a.track_get_type(k):
				Animation.TYPE_ROTATION_3D:
					rot.append([bi, k])
				Animation.TYPE_POSITION_3D:
					if bi == _hips:
						hp = k
		st = {"anim": a, "rot": rot, "hips_pos": hp, "origin": -1.0}
		_loco_sets[clip] = st
	if gait and float(st["origin"]) < 0.0:
		var a2: Animation = st["anim"]
		var by_bone := {}
		for e in st["rot"]:
			by_bone[int(e[0])] = int(e[1])
		var lf := skeleton.find_bone("LeftFoot")
		var rf := skeleton.find_bone("RightFoot")
		var sig := PackedFloat32Array()
		if lf >= 0 and rf >= 0:
			for k in LOCO_ORIGIN_N:
				var t := a2.length * float(k) / float(LOCO_ORIGIN_N)
				sig.append(_loco_fk(a2, by_bone, lf, t).z - _loco_fk(a2, by_bone, rf, t).z)
		st["origin"] = KCharLocomotionScript.phase_origin(sig)
	return st


# a bone's place under the hips at time t of a clip, by the clip's own rotations (rest for a bone it leaves alone)
func _loco_fk(a: Animation, by_bone: Dictionary, bone: int, t: float) -> Vector3:
	var p := skeleton.get_bone_rest(bone).origin
	var b := skeleton.get_bone_parent(bone)
	while b >= 0:
		var q: Quaternion = a.rotation_track_interpolate(int(by_bone[b]), t) if by_bone.has(b) \
			else skeleton.get_bone_rest(b).basis.get_rotation_quaternion()
		p = q * p
		if b == _hips:
			break
		p += skeleton.get_bone_rest(b).origin
		b = skeleton.get_bone_parent(b)
	return p


# the gait phase (0..1) of the clip in play, -1 when it is no gait of this body's
func _loco_phase() -> float:
	if _clip == "" or not player.is_playing() or player.current_animation != _clip:
		return -1.0
	for g in loco_table():
		if String(g["clip"]) == _clip:
			var st := _loco_set_of(_clip, true)
			return KCharLocomotionScript.phase_of(player.current_animation_position, (st["anim"] as Animation).length, float(st["origin"]))
	return -1.0


# the player's clip changed for another loop at time t of it, with no fade (the blend already has the body there)
func _loco_swap(clip: String, t: float) -> void:
	var a := player.get_animation(clip)
	_change_to(clip)
	_clip = clip
	looping = clip
	_loco = {}
	clip_rate = 1.0
	_loops(a, true)
	player.play(clip, 0.0)
	_loco_place(fposmod(t, maxf(a.length, 1e-3)))
	_at_end = false


# the player's clip goes on from time t of it: the clocks that go by the clip's time (_body_fix, a fade a host moves on)
# start there, or they take the way there for time gone by and let every turn go at once
func _loco_place(t: float) -> void:
	player.seek(t, false)
	_fade_at = player.current_animation_position
	if _bf_last >= 0.0:
		_bf_last = _fade_at


# the second clip of the speed blend laid over what the player wrote: read at the player's clip's own gait phase
# (the idle at its own time), each bone slerped by the weight, the hips' place with them. Before the hips' morph
# and every pass of _after_clip, so those run on the blended pose
func _loco_blend(dt: float) -> void:
	var b := String(_loco.get("b", ""))
	# the weight eases to what the mover asked for, so a body that stops or starts at once does not snap
	_loco_w = KCharLocomotionScript.ease_to(_loco_w, float(_loco.get("w", 0.0)) if b != "" else 0.0, maxf(dt, 0.0), 12.0)
	var w := clampf(_loco_w, 0.0, 1.0)
	if b == "" or w <= 0.001 or b == _clip or not player.is_playing():
		return
	var idle := bool(_loco.get("b_idle", false))
	var sb := _loco_set_of(b, not idle)
	var ab: Animation = sb["anim"]
	var t := 0.0
	if idle:
		_loco_idle_t = fposmod(_loco_idle_t + maxf(dt, 0.0) * cadence, maxf(ab.length, 1e-3))
		t = _loco_idle_t
	else:
		var sa := _loco_set_of(_clip, true)
		var ph: float = KCharLocomotionScript.phase_of(player.current_animation_position, (sa["anim"] as Animation).length, float(sa["origin"]))
		t = KCharLocomotionScript.clip_time(ph, ab.length, float(sb["origin"]))
	for e in sb["rot"]:
		var bi := int(e[0])
		skeleton.set_bone_pose_rotation(bi, skeleton.get_bone_pose_rotation(bi).slerp(ab.rotation_track_interpolate(int(e[1]), t), w))
	var hp := int(sb["hips_pos"])
	var pb: Vector3 = ab.position_track_interpolate(hp, t) if hp >= 0 else KChar._v(skel["joints"][_hips]["t"])
	skeleton.set_bone_pose_position(_hips, skeleton.get_bone_pose_position(_hips).lerp(pb, w))


# the lean into a turn: the lower spine rolled about the body's forward axis, eased (half on Spine, half on Spine1)
func _lean_pass(dt: float) -> void:
	if lean == 0.0 and _lean_now == 0.0:
		return
	if dt < 0.0 or not _in_clip():
		_lean_now = 0.0
		return
	_lean_now = KCharLocomotionScript.ease_to(_lean_now, lean, dt, 6.0)
	if absf(_lean_now) < 1e-3:
		if lean == 0.0:
			_lean_now = 0.0
		return
	# a turn of +a about +Z tips the head toward -X (the body's right): the lean is to the left for a positive value
	for nm in ["Spine", "Spine1"]:
		var bi := skeleton.find_bone(nm)
		if bi >= 0:
			_turn(bi, Quaternion(Vector3(0.0, 0.0, 1.0), -0.5 * _lean_now))


# ---- foot placement (kchar_foot_ik.gd): near humans on stairs and slopes; off unless a host sets foot_ik and
# foot_ground. The pelvis comes down by the lower foot, the other ankle is lifted with the arms' own two-bone solve
# (_reach_arm), each foot pitched to the slope; the amounts ease in and out
var foot_ik := false                     # a host turns it on: the player, a figure within KCharFootIK.NEAR of the viewer
var foot_ik_hold := false                # a host's veto while it rides, swims or is thrown (the ragdoll)
var foot_ground := Callable()            # Callable(world: Vector3) -> float: the ground's height (world y) there, NAN for none
var foot_ik_state := {"engaged": false, "pelvis": 0.0, "lift": [0.0, 0.0], "pitch": [0.0, 0.0]}
var _fik_bones := []                     # [[up leg, leg, foot, toe] left, right]; [-1] when the body has no such legs
var _fik_live := false                   # something is still eased in (the pass runs until it is out)


func _clip_group() -> String:
	if not _clip_groups.has(_clip):
		var g := String(_clip_info().get("group", ""))
		for c in skel.get("clips", []):
			if c["name"] == _clip:
				g = String(c.get("group", g))
		_clip_groups[_clip] = g
	return _clip_groups[_clip]


func _ragdoll_live() -> bool:
	for c in skeleton.get_children():
		if c is PhysicalBoneSimulator3D and (c as PhysicalBoneSimulator3D).is_simulating_physics():
			return true
	return false


func _foot_ik(dt: float) -> void:
	if not foot_ik and not _fik_live:
		return
	var st := foot_ik_state
	if skeleton == null or player == null or _hips < 0 or not is_inside_tree():
		return
	if _fik_bones.is_empty():
		for sd in ["Left", "Right"]:
			var row := [skeleton.find_bone(sd + "UpLeg"), skeleton.find_bone(sd + "Leg"), skeleton.find_bone(sd + "Foot"), skeleton.find_bone(sd + "ToeBase")]
			if row.min() < 0:
				_fik_bones = [-1]
				break
			_fik_bones.append(row)
	if _fik_bones.size() != 2:
		return
	var ok: bool = dt >= 0.0 and foot_ik and foot_ground.is_valid() and _in_clip() and KCharFootIKScript.allowed({
		"on": true, "seated": seated_legs() or _sits != null or _is_down(), "riding": foot_ik_hold or _climb != null, "ragdoll": lying or _lie != null or _ragdoll_live(),
		"digitigrade": not _dg.is_empty(), "group": _clip_group()})
	var gx := skeleton.global_transform
	var inv := gx.affine_inverse()
	var floor_y := (inv * global_position).y       # the root's plane in the skeleton's space
	var feet := [_gp(int(_fik_bones[0][2])), _gp(int(_fik_bones[1][2]))]
	var fwd := [Vector3.ZERO, Vector3.ZERO]
	var off := [NAN, NAN]
	var want_pitch := [0.0, 0.0]
	const RUN := 0.12
	if ok:
		for k in 2:
			var a: Vector3 = (feet[k] as Transform3D).origin
			off[k] = _foot_ground_off(gx, inv, floor_y, a)
			var f: Vector3 = _gp(int(_fik_bones[k][3])).origin - a
			f.y = 0.0
			if f.length_squared() > 1e-8:
				fwd[k] = f.normalized()
	var s: Dictionary = KCharFootIKScript.solve(off[0], off[1], st["engaged"]) if ok else KCharFootIKScript.solve(0.0, 0.0)
	st["engaged"] = s["engaged"]
	if s["engaged"]:
		for k in 2:
			if fwd[k] != Vector3.ZERO and not is_nan(off[k]):
				var ahead := _foot_ground_off(gx, inv, floor_y, (feet[k] as Transform3D).origin + (fwd[k] as Vector3) * RUN)
				want_pitch[k] = KCharFootIKScript.slope_pitch(float(off[k]), ahead, RUN)
	var snap := dt < 0.0
	st["pelvis"] = _fik_ease(float(st["pelvis"]), float(s["pelvis"]), dt, snap)
	st["lift"][0] = _fik_ease(float(st["lift"][0]), float(s["lift_l"]), dt, snap)
	st["lift"][1] = _fik_ease(float(st["lift"][1]), float(s["lift_r"]), dt, snap)
	st["pitch"][0] = _fik_ease(float(st["pitch"][0]), float(want_pitch[0]), dt, snap)
	st["pitch"][1] = _fik_ease(float(st["pitch"][1]), float(want_pitch[1]), dt, snap)
	var pelvis := float(st["pelvis"])
	_fik_live = bool(st["engaged"]) or pelvis != 0.0 or float(st["lift"][0]) != 0.0 or float(st["lift"][1]) != 0.0 \
		or float(st["pitch"][0]) != 0.0 or float(st["pitch"][1]) != 0.0
	if pelvis != 0.0:
		var up := Vector3(0.0, pelvis, 0.0)
		var hp := skeleton.get_bone_parent(_hips)
		if hp >= 0:
			up = _gp(hp).basis.get_rotation_quaternion().inverse() * up
		skeleton.set_bone_pose_position(_hips, skeleton.get_bone_pose_position(_hips) + up)
	for k in 2:
		var lift := float(st["lift"][k])
		var pitch := float(st["pitch"][k])
		if lift == 0.0 and pitch == 0.0:
			continue                          # the lower foot: the clip's own leg, come down with the hips
		var ft: Transform3D = feet[k]
		var q := ft.basis.get_rotation_quaternion()
		if pitch != 0.0 and fwd[k] != Vector3.ZERO:
			q = Quaternion((fwd[k] as Vector3).cross(Vector3.UP).normalized(), pitch) * q
		_reach_arm(int(_fik_bones[k][0]), int(_fik_bones[k][1]), int(_fik_bones[k][2]), ft.origin + Vector3(0.0, pelvis + lift, 0.0), q)


# the ground under a point of the skeleton's space, as a height over the root's plane (NAN for none)
func _foot_ground_off(gx: Transform3D, inv: Transform3D, floor_y: float, p: Vector3) -> float:
	var wp := gx * p
	var gy = foot_ground.call(wp)
	if not (gy is float or gy is int) or is_nan(float(gy)):
		return NAN
	return (inv * Vector3(wp.x, float(gy), wp.z)).y - floor_y


static func _fik_ease(v: float, target: float, dt: float, snap: bool) -> float:
	var out: float = target if snap else KCharLocomotionScript.ease_to(v, target, dt, KCharFootIKScript.EASE)
	return 0.0 if target == 0.0 and absf(out) < 5e-4 else out


# whether his feet are put where they go by himself (KCharTurn), and not by his clip
func _goes_round() -> bool:
	return goes_round != null and gait == null and _on_legs() and bool(goes_round.call("poses"))


# how he carries himself over what the clip has him do, his feet, and the hands that lie on his legs, staying where that has them, or his feet where he puts
# them himself as he turns round (`rounds`); and how one who falls, lies or gets up does. -> his feet as they were, [] if they went with him
func _bears_itself(dt: float, rounds: bool, hangs := false) -> Array:
	# (the feet and hands as the clip has them, for one who stands, walks or sits by its clip: _on_legs)
	var own := gait == null and _on_legs()
	var feet := _feet(not rounds) if own and (rounds or _treads(_clip) or _sat.x > 0.0) else []
	if rounds:
		for foot: Array in feet:
			foot.resize(3)
		goes_round.call("feet", feet, dt)
	var laid := _hands_laid() if _down > 0.0 and _on_legs() else []
	var kneels := 0.0 if rounds or feet.is_empty() or _sat.x > 0.0 else _kneels()
	var hips := _hip_joints() if kneels > 0.0 else []
	_posture(false, hangs)
	_lie_down(dt)
	_lean_pass(dt)
	_hands_laid_back(laid)
	if feet.is_empty():
		_sunk = 0.0
		if _mix < 1.0 and own:
			_feet_back(_feet())
		return feet
	if kneels > 0.0:
		_hips_back(hips, kneels)
	_down_to(feet, dt)
	if rounds:
		_feet_back(feet, true)
	else:
		_legs_back(feet)
	return feet


func _after_clip(dt: float) -> void:
	# (a thing put in its hands or taken from them: over the pose the last step left. One who lies, or goes down, stays in
	# that: laid down over again it went under the ground, and a body being stripped is stepped no more)
	if dt < 0.0 and (lying or _lie != null or _in_a_fall()):
		return
	_unturn(dt)
	_let_go(dt)
	var feet := _bears_itself(dt, _goes_round(), true)
	if gait != null and dt >= 0.0:
		gait.call("pose")
	_look(dt)
	_hang_head(dt)
	_nictitating_step(dt)
	_arms2(dt)
	# (the limbs of one who lies are where they lie: a robot's broad chest put its arms in the ground, and one thrown with
	# its legs across each other had them part in the first step of its get-up)
	var down := (0.0 if _rise.loose and not _rise.held else smoothstep(0.0, 1.0, _rise.left)) if _rise != null else (_let if _lie != null and _lie.lies else 0.0)
	var as_it_lies := {}
	if down > 0.0:
		for n: String in BF_TURNS:
			var b := skeleton.find_bone(n)
			as_it_lies[b] = skeleton.get_bone_pose_rotation(b)
	_body_fix(feet)
	for b: int in as_it_lies:
		skeleton.set_bone_pose_rotation(b, skeleton.get_bone_pose_rotation(b).slerp(as_it_lies[b], down))
	if gait != null and dt >= 0.0:
		gait.call("hold")
	if _rise != null:
		_rise.lift(self)                 # (an arm pushed out of the body: the hand went into the ground)
	_hold_seat()
	_sit(dt)
	_climb_on(maxf(0.0, dt))
	if gait == null:
		_toes_flat()                         # it lays them along the ground itself
		_foot_ik(dt)
	_grip(dt)
	_blade_clear(dt)
	_stock_arm(dt)
	_on_ground()
	_two_hands(dt)
	_off_hand(dt)
	_to_face()
	_stand_up()
	_hands_on(dt)
	if dt > 0.0:
		_nh_t += dt
	if _rise != null:
		_rise.roll(self)
	_go_along(dt)


# what goes with the bones as they stand: an animal's legs, the clothes, a tail, the jaw, what is in the hands
func _go_along(dt: float) -> void:
	_digitigrade(dt)
	if _lie != null:
		_lie.bring_own(self, _let, true)
	_sit_own(true)
	if not _kx.is_empty():
		KCharExtraplanar.pre_cloth(self, dt)
	if not _lies_on_lap():
		_cloth_step(dt)
	elif dt > 0.0:
		_crowd_cloth(dt, true)
	_tail(dt)
	_jaw()
	_leg_caps()
	_bow_string(dt)
	_hang(dt)
	_tassels(dt)
	if not _kx.is_empty():
		KCharExtraplanar.update(self, dt)
	_leave_turns()


# twin of look in 50-figure.js: the head and the eyes turned toward a target ahead (clips.json look): look.ahead metres
# in front of the hips at the chest's height at rest (the Spine2 joint, morphed), or look_at (a point in the skeleton's
# space a game sets) whatever the clip. The head (Neck and Head, neck_share of it on the neck) turns head.share of the
# way, within head yaw and pitch; the eyes make up the rest within theirs (kchar_eye.gdshader turns each eyeball about
# its centre, faces eyes). A target further off the chest's forward than off[0] degrees is looked toward less, none
# past off[1]; the weight eases over LOOK_EASE s as clips change. All in the skeleton's (unscaled) space
const KCharRagdollScript := preload("res://krator/character/kchar_ragdoll.gd")
const KCharSpringClothScript := preload("res://krator/character/kchar_spring_cloth.gd")
const LOOK_EASE := 0.2
var look := {}                           # data/clips.json look
var look_at = null                       # a target point (skeleton space), or null for the data's
var look_state := {"w": 0.0, "off": 0.0, "head": [0.0, 0.0], "eyes": [0.0, 0.0]}
var _look_w := 0.0
var _look_chest = null                   # the target's base (the chest at rest, over the hips), per morph
var _eye_mats := []                      # the eyes' ShaderMaterials (kchar_eye.gdshader)
var saccades_on := true                  # involuntary micro-saccade eye darts (0.5..2.0 deg)
var blink_on := true                     # procedural asymmetric eyelid blinks + vertical-gaze upper-lid follow
var blink_hold = null                    # optional float 0..1 override for deterministic screenshots/tests
var blink_open := 0.0                    # live eyelid closure fraction (0 = open, 1 = closed)
var saccade_eyes := Vector2.ZERO         # live (yaw, pitch) radians from micro-saccades
var _sac_target := Vector2.ZERO
var _sac_timer := 0.45
var _sac_rng: int = 0
var _blink_mis: Array = []
var _blink_mis_ready := false


func _sac_rand01() -> float:
	if _sac_rng == 0:
		_sac_rng = int(abs(get_instance_id()) % 2147483645) + 1337
	_sac_rng = int((_sac_rng * 1103515245 + 12345) & 0x7fffffff)
	return float(_sac_rng) / 2147483647.0


func _saccade_and_blink_step(dt: float) -> void:
	if dt < 0.0:
		saccade_eyes = Vector2.ZERO
		_sac_target = Vector2.ZERO
		blink_open = float(blink_hold) if blink_hold != null else 0.0
		return
	if saccades_on and dt > 0.0:
		_sac_timer -= dt
		if _sac_timer <= 0.0:
			var prev_t: Vector2 = _sac_target
			var amp_y: float = deg_to_rad(2.1 if _sac_rand01() < 0.25 else 0.95)
			var amp_p: float = deg_to_rad(1.25 if _sac_rand01() < 0.25 else 0.60)
			_sac_target = Vector2((_sac_rand01() * 2.0 - 1.0) * amp_y, (_sac_rand01() * 2.0 - 1.0) * amp_p)
			_sac_timer = 0.38 + _sac_rand01() * 1.05
			if blink_on and _blink_t < _blink_at and _blink_at - _blink_t < 1.8 and _sac_target.distance_to(prev_t) > deg_to_rad(1.7):
				blink()
		saccade_eyes = saccade_eyes.lerp(_sac_target, 1.0 - exp(-dt / 0.028))
	elif not saccades_on:
		saccade_eyes = Vector2.ZERO

	# one blink clock: _blinks (speech-aware, blink(), blink_hold) sets _blink_b; the skin shader's lids follow it
	if blink_hold != null:
		blink_open = clampf(float(blink_hold), 0.0, 1.0)
	elif blink_on:
		blink_open = _blink_b
	else:
		blink_open = 0.0


func build_ragdoll(collision_layer: int = 1, collision_mask: int = 1) -> PhysicalBoneSimulator3D:
	return KCharRagdollScript.build(self, collision_layer, collision_mask)


func describe_ragdoll_capsules() -> Array:
	return KCharRagdollScript.describe_capsules(self)


func build_spring_cloth(
	stiffness: float = 0.72,
	drag: float = 0.28,
	gravity_amount: float = 0.32,
	extra_roots: PackedStringArray = PackedStringArray()
) -> SpringBoneSimulator3D:
	return KCharSpringClothScript.build(self, stiffness, drag, gravity_amount, extra_roots)


func describe_spring_cloth_colliders() -> Array:
	return KCharSpringClothScript.describe_colliders(self)


func _rest_q(b: int) -> Quaternion:
	return skeleton.get_bone_global_rest(b).basis.get_rotation_quaternion()


func _look_on() -> float:
	if _sits != null and _clip == _sits.clip and _sits.off_a_bench():      # (the clip there leans forward, its nose in the air)
		return 1.0
	if look.is_empty() or _clip == "" or look.get("not", []).has(_clip):
		return 0.0
	return 1.0 if look.get("groups", []).has(_clip_info().get("group", "")) or look.get("clips", []).has(_clip) else 0.0


# the target in the skeleton's space
func look_target() -> Vector3:
	if look_at != null:
		return look_at
	if _look_chest == null:
		var J: Array = skel["joints"]
		var P := []
		for i in J.size():
			var par := int(J[i]["parent"])
			var t: Vector3 = morph["t"][i]
			P.append(t if par < 0 else (P[par] as Vector3) + _rest_q(par) * t)
		var sp := skeleton.find_bone("Spine2")
		if sp < 0:
			sp = skeleton.find_bone("Spine1")
		_look_chest = Vector3((P[_hips] as Vector3).x, (P[sp] as Vector3).y, (P[_hips] as Vector3).z)
	return (_look_chest as Vector3) + Vector3(0.0, 0.0, float(look.get("ahead", 2.5)))


# the face's forward (the head's rest forward, as the clip and the passes turned it), skeleton space
func face_forward() -> Vector3:
	return _gp(_head).basis.get_rotation_quaternion() * (_rest_q(_head).inverse() * Vector3(0, 0, 1))


# the eyes' midpoint, and the head's turn from its rest (skeleton space <- the head's own figure frame)
func _look_from() -> Array:
	var e: Array = faces.get("eyes", [])
	var o := Vector3((float(e[0][0]) + float(e[1][0])) / 2.0, (float(e[0][1]) + float(e[1][1])) / 2.0, (float(e[0][2]) + float(e[1][2])) / 2.0)
	var h := _gp(_head)
	var r := h.basis.get_rotation_quaternion() * _rest_q(_head).inverse()
	return [h.origin + r * o * head_k, r]


func _look(dt: float) -> void:
	look_state = {"w": 0.0, "off": 0.0, "head": [0.0, 0.0], "eyes": [0.0, 0.0]}
	_saccade_and_blink_step(dt)
	var want := 1.0 if look_at != null else _look_on()
	_look_w = want if dt < 0.0 else _look_w + (want - _look_w) * (1.0 - exp(-dt / LOOK_EASE))
	var nk := skeleton.find_bone("Neck")
	if look.is_empty() or faces.get("eyes", []).size() < 2 or _head < 0 or nk < 0 or _look_w < 1e-3:
		_gaze()
		return
	var T := look_target()
	var fr := _look_from()
	var C := skeleton.find_bone("Spine2")
	if C < 0:
		C = skeleton.find_bone("Spine1")
	var cf := _gp(C).basis.get_rotation_quaternion() * (_rest_q(C).inverse() * Vector3(0, 0, 1))
	var off := rad_to_deg(cf.angle_to(T - (fr[0] as Vector3)))
	var dh := (fr[1] as Quaternion).inverse() * (T - (fr[0] as Vector3)).normalized()
	var lo: Array = look["off"]
	var w := _look_w * (1.0 - smoothstep(float(lo[0]), float(lo[1]), off))
	look_state["w"] = w
	look_state["off"] = off
	if w < 1e-3:
		_gaze()
		return
	var hd: Dictionary = look["head"]
	var ey: Dictionary = look["eyes"]
	var yaw := atan2(dh.x, dh.z)
	var pitch := asin(clampf(dh.y, -1.0, 1.0))
	var hy := clampf(float(hd["share"]) * yaw, -deg_to_rad(float(hd["yaw"])), deg_to_rad(float(hd["yaw"]))) * w
	var hp := clampf(float(hd["share"]) * pitch, -deg_to_rad(float(hd["pitch"])), deg_to_rad(float(hd["pitch"]))) * w
	look_state["head"] = [hy, hp]
	var r: Quaternion = fr[1]
	var q := Quaternion(r * Vector3(0, 0, 1), r * Vector3(sin(hy) * cos(hp), sin(hp), cos(hy) * cos(hp)))
	var qn := Quaternion().slerp(q, float(hd["neck_share"]))
	_turn(nk, qn)
	_turn(_head, q * qn.inverse())
	fr = _look_from()
	dh = (fr[1] as Quaternion).inverse() * (T - (fr[0] as Vector3)).normalized()
	look_state["eyes"] = [clampf(atan2(dh.x, dh.z), -deg_to_rad(float(ey["yaw"])), deg_to_rad(float(ey["yaw"]))) * w,
			clampf(asin(clampf(dh.y, -1.0, 1.0)), -deg_to_rad(float(ey["pitch"])), deg_to_rad(float(ey["pitch"]))) * w]
	_gaze()


# the eye shader's uniforms: the gaze turn (given in the head's rest frame) as the head now carries it, and each eye's
# centre where the head has carried it (faces eyes, from the head joint), plus coupled skin-shader eyelid blink & follow
func _gaze() -> void:
	if _head < 0:
		return
	var e: Array = faces.get("eyes", [])
	var ey_yaw: float = float(look_state["eyes"][0]) + saccade_eyes.x
	var ey_pitch: float = float(look_state["eyes"][1]) + saccade_eyes.y
	var G := Basis(Vector3.UP, ey_yaw) * Basis(Vector3.RIGHT, -ey_pitch)
	var h := _gp(_head)
	var r := h.basis.get_rotation_quaternion() * _rest_q(_head).inverse()
	var Rb := Basis(r)
	var Gs := Rb * G * Rb.inverse()
	var el := h.origin + r * Vector3(float(e[0][0]), float(e[0][1]), float(e[0][2])) * head_k if e.size() > 1 else Vector3.ZERO
	var er := h.origin + r * Vector3(float(e[1][0]), float(e[1][1]), float(e[1][2])) * head_k if e.size() > 1 else Vector3.ZERO
	for sm in _eye_mats:
		var sm_eye: ShaderMaterial = sm as ShaderMaterial
		sm_eye.set_shader_parameter("gaze", Gs)
		sm_eye.set_shader_parameter("eye_l", el)
		sm_eye.set_shader_parameter("eye_r", er)
		sm_eye.set_shader_parameter("eye_ax", r * Vector3(1, 0, 0))
		sm_eye.set_shader_parameter("eye_up", r * Vector3(0, 1, 0))

	if e.size() > 1:
		if not _blink_mis_ready:
			_blink_mis.clear()
			for id_k: String in _live:
				var mi_c := _live[id_k] as MeshInstance3D
				if mi_c == null or mi_c.mesh == null:
					continue
				for s_i in mi_c.mesh.get_surface_count():
					var m_s := mi_c.get_surface_override_material(s_i)
					if m_s is ShaderMaterial and (m_s as ShaderMaterial).shader == SKIN_SHADER:
						_blink_mis.append(mi_c)
						break
			_blink_mis_ready = true
		var blink_rad: float = blink_open * 0.46
		var lid_follow_rad: float = clampf(-ey_pitch * 0.24, -0.11, 0.11)
		var up_v: Vector3 = r * Vector3.UP
		var fwd_v: Vector3 = r * Vector3(0.0, 0.0, 1.0)
		for mi_b_v: Variant in _blink_mis:
			if is_instance_valid(mi_b_v):
				var mi_b := mi_b_v as MeshInstance3D
				mi_b.set_instance_shader_parameter("blink_eye_l", Vector4(el.x, el.y, el.z, blink_rad))
				mi_b.set_instance_shader_parameter("blink_eye_r", Vector4(er.x, er.y, er.z, lid_follow_rad))
				mi_b.set_instance_shader_parameter("blink_up", up_v)
				mi_b.set_instance_shader_parameter("blink_fwd", fwd_v)


func _nictitating_step(dt: float) -> void:
	if _eye_mats.is_empty():
		return
	var is_dive_clip: bool = (
		_clip.begins_with("cflit_moonpool")
		or _clip.begins_with("cflit_trench")
		or _clip.begins_with("cflit_rib_fold")
	)
	for sm_v in _eye_mats:
		var sm_eye: ShaderMaterial = sm_v as ShaderMaterial
		if sm_eye == null or not bool(sm_eye.get_meta("cflit_eye", false)):
			continue
		var base_n: float = float(sm_eye.get_meta("base_nictitating", 0.42))
		var want_n: float = maxf(base_n, 0.88) if is_dive_clip else base_n
		var prev_n: float = float(sm_eye.get_meta("cur_nictitating", base_n))
		var cur_n: float = want_n if dt < 0.0 else prev_n + (want_n - prev_n) * (1.0 - exp(-dt / 0.16))
		sm_eye.set_meta("cur_nictitating", cur_n)
		sm_eye.set_shader_parameter("nictitating", cur_n)


# twin of onGround: a prop with props.json ground stands on the ground (a cart): the hand turned so the grip has the
# prop's +Y and +Z along ground y and z in the skeleton's frame, and lifted or lowered (the arm's two-bone solve) so the
# grip stands ground.height over the ground; the wrist turns rather than the prop, so _two_hands finds the bar
func _on_ground() -> void:
	if not skel.has("hands"):
		return
	for side in ["R", "L"]:
		var id = held[side]
		var gd = props.get(id, {}).get("ground") if id != null else null
		if gd == null or not skel["hands"].has(side) or not skel["hands"][side].has("arm") or not _holders.has(side):
			continue
		var arm: Array = skel["hands"][side]["arm"]
		var hand := int(arm[2])
		var Y := Vector3(gd["y"][0], gd["y"][1], gd["y"][2]).normalized()
		var Z := Vector3(gd["z"][0], gd["z"][1], gd["z"][2])
		Z = (Z - Y * Z.dot(Y)).normalized()
		var gt := _grip_t(side)
		var qh := Basis(Y.cross(Z), Y, Z).get_rotation_quaternion() * gt.basis.get_rotation_quaternion().inverse()
		var g := _gp(int(skel["hands"][side]["bone"])) * gt
		var at := Vector3(g.origin.x, -skeleton.position.y / size + float(gd["height"]), g.origin.z)
		_reach_arm(int(arm[0]), int(arm[1]), hand, at - qh * gt.origin, qh)


var _curled := {}                       # side -> { curl: the curl _grip lays on its fingers, w: how far (0..1), own: while on the way, finger bone -> [its own pose, the one set] }


# a thumb round the haft of a two-handed weapon, over the index finger: how HandThumb1 to 3 turn from their rest, for a man's hand
# and a woman's. (The curls of skeleton.json swing it straight out of the palm: its tip stood 7 cm off the haft's middle.)
# Fitted to the base meshes: the skin lies on a haft 3 cm thick, and goes into no finger. The right's are the left's mirrored
# (not number for number: the two thumbs' bones are not rolled alike)
const ROUND := {
	"L": [
		[Quaternion(-0.0959, 0.3693, -0.2877, 0.8784), Quaternion(-0.3392, 0, 0.274, 0.8999), Quaternion(-0.4132, 0, 0.1248, 0.9021)],
		[Quaternion(-0.1528, 0.3057, -0.363, 0.8669), Quaternion(-0.3427, 0, 0.2768, 0.8977), Quaternion(-0.3605, 0, 0.1089, 0.9264)]],
	"R": [
		[Quaternion(-0.1306, -0.3693, 0.2738, 0.8784), Quaternion(-0.3799, 0, -0.214, 0.8999), Quaternion(-0.4299, 0, -0.0378, 0.9021)],
		[Quaternion(-0.1963, -0.3057, 0.3414, 0.8669), Quaternion(-0.3839, 0, -0.2162, 0.8977), Quaternion(-0.3751, 0, -0.033, 0.9264)]]}
const THUMBS := [0.0344, 0.028]         # metres from the first joint to the second in those two hands
var _round := {}                        # side -> [the curl, that curl with that thumb], for this body


func _round_haft(side: String, curl: Array) -> Array:
	var had: Array = _round.get(side, [])
	if had.size() > 0 and is_same(had[0], curl):
		return had[1]
	var J: Array = skel["joints"]
	var bone: String = ("Left" if side == "L" else "Right") + "HandThumb1"
	var first := J.find_custom(func(j: Dictionary) -> bool: return j["name"] == bone)
	if first < 0:
		return curl
	var small := clampf(inverse_lerp(THUMBS[0], THUMBS[1], KChar._v(J[first + 1]["t"]).length()), 0.0, 1.0)
	var out := []
	for c in curl:
		var k := int(c[0]) - first
		if k >= 0 and k < 3:
			var q: Quaternion = (ROUND[side][0][k] as Quaternion).normalized().slerp((ROUND[side][1][k] as Quaternion).normalized(), small)
			c = [c[0], q.x, q.y, q.z, q.w]
		out.append(c)
	_round[side] = [curl, out]
	return out


func _grip(dt: float) -> void:
	if not skel.has("hands"):
		return
	# a step of no time with the clip at another moment is a still of it (the lab's slider, a strip of stills): the hands as
	# they are at that moment, not where the still before had them. (With the clip where it was, a pause: nothing moves.)
	# And one laid down at once has its hold at once: its host may step it once and no more
	var at := player.current_animation_position if player.is_animation_active() else -1.0
	if is_nan(_seen_at) or dt == 0.0 and (_clip != _seen or at != _seen_at):
		dt = -1.0
	_seen = _clip
	_seen_at = at
	_slide(dt)
	var J: Array = skel["joints"]
	for side in _hands():
		if side.length() > 1 and _holders.has(side):
			_holders[side].visible = four_arms
		var id = held[side]
		if id == null and side == "L" and _support().size() > 0 and _onto > 0.3:      # (nearly there as it closes)
			id = held["R"]
		var curl = null
		# an empty hand closes into a fist where the clip says so (clips.json fist), as in grip() in 50-figure.js
		if id != null or side in _clip_info().get("fist", []):
			var h: Dictionary = skel["hands"][side]
			var style: String = props.get(id, {}).get("grip", "fist") if id != null and held[side] != null else "fist"
			if style != "flat":                 # flat: an open hand under a bowl, the clip's own fingers
				curl = h["curls"].get(style, h["curls"]["fist"]) if h.has("curls") else h["curl"]
				if id != null and (held[side] == null or side == "R" and _support().size() > 0):
					curl = _round_haft(side, curl)
		var was: Dictionary = _curled.get(side, {})
		if curl == null and was.is_empty():
			continue
		# closed and opened over OVER seconds (in one step the fingertips went 7 to 9 cm); at once with a thing put in the
		# hand or taken from it (hold)
		var to := 0.0 if curl == null else 1.0
		var w := to if dt < 0.0 else move_toward(float(was.get("w", 0.0)), to, dt / OVER)
		if curl == null:
			curl = was["curl"]
		var own: Dictionary = was.get("own", {})
		for c in curl:
			var i: int = int(c[0])
			var rest_q := KChar._q(J[i]["r"])
			var q := rest_q * Quaternion(c[1], c[2], c[3], c[4])
			if w < 1.0:
				# what the curl lies over: the clip's own pose where the clip has written the finger since the step before,
				# else what lay under it then, or rest. A clip without finger tracks (Meshy's) does not write them, so they
				# stayed a fist after a strike (the page starts every bone from the clip each frame); and all of them put
				# to rest, the hands of a punch with fingers of its own (UAL's) opened flat for one frame as it ended
				var now := skeleton.get_bone_pose_rotation(i)
				var had: Array = own.get(i, [rest_q, q])
				var under: Quaternion = had[0] if now.is_equal_approx(had[1]) else now
				q = under.slerp(q, w)
				own[i] = [under, q]
			skeleton.set_bone_pose_rotation(i, q)
		if w <= 0.0:
			_curled.erase(side)
		else:
			_curled[side] = {"curl": curl, "w": w, "own": own if w < 1.0 else {}}


# a bone's pose in the skeleton's space, from the local poses (Skeleton3D's global cache refreshes on its own time)
func _gp(b: int) -> Transform3D:
	var t := skeleton.get_bone_pose(b)
	var p := skeleton.get_bone_parent(b)
	while p >= 0:
		t = skeleton.get_bone_pose(p) * t
		p = skeleton.get_bone_parent(p)
	return t


func _support() -> Array:
	if not held["both"] or held["R"] == null or not _holders.has("R"):
		return []
	return props.get(held["R"], {}).get("support", [])


# turn bone b by q (in the skeleton's space) about its own origin
# twin of toesFlat in 50-figure.js: a foot on its ball (the heel up) rolls there, its toe joint turned up until a point
# TOE ahead of it along the toes' rest direction is no lower than the ground (they went into it, and a sole with them)
const TOE := 0.06
var _toe_local := {}


func _toes_flat() -> void:
	if not _in_clip():
		return
	if _toe_local.is_empty():
		for sd in ["Left", "Right"]:
			var ti := skeleton.find_bone(sd + "ToeBase")
			var fi := skeleton.find_bone(sd + "Foot")
			if ti < 0 or fi < 0:
				continue
			var rt := skeleton.get_bone_global_rest(ti)
			var fwd := rt.origin - skeleton.get_bone_global_rest(fi).origin
			fwd.y = 0.0
			_toe_local[sd] = rt.basis.get_rotation_quaternion().inverse() * fwd.normalized()
	var ground := 0.004 / size - skeleton.position.y
	for sd in _toe_local:
		var b := skeleton.find_bone(sd + "ToeBase")
		var g := _gp(b)
		var d: Vector3 = g.basis.get_rotation_quaternion() * (_toe_local[sd] as Vector3)
		var dy := (ground - g.origin.y) / TOE
		if g.origin.y + d.y * TOE >= ground or absf(dy) >= 1.0:
			continue
		var t := Vector3(d.x, 0.0, d.z)
		if t.length_squared() < 1e-8:
			continue
		t = t.normalized() * sqrt(1.0 - dy * dy)
		t.y = dy
		_turn(b, Quaternion(d.normalized(), t.normalized()))


func _turn(b: int, q: Quaternion) -> void:
	var par := skeleton.get_bone_parent(b)
	var pq := _gp(par).basis.get_rotation_quaternion() if par >= 0 else Quaternion()
	skeleton.set_bone_pose_rotation(b, (pq.inverse() * q * pq * skeleton.get_bone_pose_rotation(b)).normalized())


## how far the left hand is on its way onto the thing or off it, `k` of the time for that gone by: at an even pace, and slower at the end
static func _on_its_way(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	var pace := 1.0 / (1.0 - 0.5 * EASES)
	return pace * k if k < 1.0 - EASES else 1.0 - 0.5 * pace * (1.0 - k) * (1.0 - k) / EASES


# twin of twoHands in 50-figure.js: the left hand onto the right's prop at the point of its support segment nearest
# where the clip has it (within the arm's reach, a hand's width from the right hand), its handle axis along the
# segment, fingers away from the shoulder; the right arm brings the prop in when the left cannot reach; a clip that
# keeps the hands too far apart eases the arms back to its own pose.
# The page's hand takes its place on the haft afresh each frame. This one keeps to the side of the right hand it was on,
# and goes to the other over OVER seconds, off the haft and round the right hand (dt < 0: at once, nothing remembered)
# The page's is turned round the haft to suit the clip's own forearm, this one to suit the arm as it will lie (_roll)
# One who gets up leans on it first, and it comes onto the haft from there in ONTO_S (_left_free, _onto_haft)
# And neither it nor the arms spin round themselves from one step to the next (_ease)
func _two_hands(dt: float) -> void:
	if _afresh:                          # (this step's hold is put in place at once, a still's too: _grip)
		dt = -1.0
	if dt < 0.0:
		_forget_turns()
	var sp := _support()
	if sp.is_empty():
		_hold2 = 1.0
		jaw_need = 0.0
		_no_hold()
		return
	# a clip with two_when holds with both hands only in those spans (eased over 0.25 s): Pistol quick draw
	var info := _clip_info()
	var w2 := _span_weight(info["two_when"], 0.25, player.current_animation_position, player.current_animation_length) if info.has("two_when") else 1.0
	# this and clear_jaw (below) are read from the new clip while the pose has only begun to fade to it: they go over from what
	# they were as it began. At once (the page), a hand went half a metre in the step a clip began or ended
	var since := _since if dt >= 0.0 else INF
	w2 = lerpf(_begun[0], w2, _on_its_way(since / OFF_BY if w2 < _begun[0] else (since - ON_FROM) / (ON_BY - ON_FROM)))
	var own := smoothstep(0.0, CLEAR_OVER, since)
	var cj := bool(info.get("clear_jaw", false))
	_both = w2
	_jaw_clear = lerpf(_begun[1], 1.0 if cj else 0.0, own)
	if w2 <= 0.0 or _onto <= 0.0:        # (as one gets up it leans on the ground)
		_no_hold()
		return
	var h: Dictionary = skel["hands"]["L"]
	var arm: Array = h["arm"]
	var r_arm: Array = skel["hands"]["R"]["arm"]
	var up: int = int(arm[0])
	var fore: int = int(arm[1])
	var hand: int = int(arm[2])
	_chest = _gp(skeleton.get_bone_parent(skeleton.get_bone_parent(up))).basis.get_rotation_quaternion()
	var all := arm + r_arm
	# (over the arms as the last hold left them, hold() again with what is held: it begins from the pose that began from, or the
	# thing would be carried out of the trunk from where that already had it)
	if is_nan(_clear) and not _laid and not _carried.is_empty() and range(all.size()).all(func(k: int) -> bool: return skeleton.get_bone_pose_rotation(int(all[k])) == _carried[1][k]):
		for k in all.size():
			skeleton.set_bone_pose_rotation(int(all[k]), _carried[0][k])
	_saved.clear()
	for b in all:
		_saved.append(skeleton.get_bone_pose_rotation(int(b)))
	var hr := _gp(int(r_arm[2]))
	var R := hr * _grip_t("R")
	var A := R * Vector3(sp[0], sp[1], sp[2])
	var B := R * Vector3(sp[3], sp[4], sp[5])
	var O := R.origin
	var gl := _grip_t("L")
	var M := _gp(hand) * gl
	var S := _gp(up).origin
	var l1 := _gp(fore).origin.distance_to(S)
	var l2 := _gp(hand).origin.distance_to(_gp(fore).origin)
	var far := l1 + l2 + 0.05
	var Y := B - A
	var L := Y.length()
	var P := A
	var out := 0.0                       # how far out from the haft the hand is, on its way round the right one
	if L < 1e-4:
		# one point to hold at: below the right hand, and as far above it in a clip with lead_left (_lead)
		Y = R.basis.y.normalized()
		P = O + (A - O) * cos(PI * _lead)
		out = A.distance_to(O) * sin(PI * _lead)
		_two_way = NAN
	else:
		Y /= L
		var o := (O - A).dot(Y)
		var t := clampf((M.origin - A).dot(Y), 0.0, L)
		var ts := (S - A).dot(Y)
		var off := ((S - A) - Y * ts).length()
		if off < far:
			var hw := sqrt(far * far - off * off)
			# (the page lets go of this limit in the step the whole haft comes out of reach: 14 to 17 cm along a mace's in the idle)
			t = lerpf(clampf(clampf(t, ts - hw, ts + hw), 0.0, L), t, smoothstep(far - BAND, far, off))
		# the side of the right hand it was on, until the clip has it GAP past on the other; and never a side with less
		# than GAP of haft (to a millimetre: a mace's butt is just GAP from the hand, and a rounding error chose for it)
		var kept := dt >= 0.0 and not is_nan(_two_way)
		var side := 1.0 if (_two_way if kept else t - o) >= 0.0 else -1.0
		if (t - o) * side < 1e-3 - GAP:
			side = -side
		var room := o if side < 0.0 else L - o
		if room < GAP - 1e-3 and room < L - room:
			side = -side
		# its way there: along the haft from GAP outward, and between the two sides round the right hand on a circle of GAP
		var goal := side * (maxf((t - o) * side, GAP) - GAP + TURN)
		if kept:
			_two_way = move_toward(_two_way, goal, dt * (SLIDE if absf(_two_way) > TURN + 1e-3 else 2.0 * TURN / OVER))
		else:
			_two_way = goal
		var along := signf(_two_way) * (absf(_two_way) - TURN + GAP)
		if absf(_two_way) < TURN:
			along = GAP * sin(_two_way / GAP)
			out = GAP * cos(_two_way / GAP)
		P = A + Y * clampf(o + along, 0.0, L)
	if out > 0.0:
		# round the side the right palm faces, where the left arm comes from: round the hand's back the forearms met
		P += (R.basis.x - Y * R.basis.x.dot(Y)).normalized() * out
	# the left grip frame is the right's mirrored (its +Y the little finger's side): Y runs back toward the butt, so
	# the left hand's index side faces the head as the right's does. Taken from the clip's left hand it came out either
	# way by body and by the clip before (the hand upside down round the haft)
	Y = -Y
	# out of the trunk: the elbow, and the thing held with both hands, from where the left arm reaches it
	var own_l := _gp(fore).origin - S
	var side_l := own_l
	var Z0 := _roll(Y, P, gl, S, l1, l2, side_l)
	var aside := _come(P + Basis(Y.cross(Z0), Y, Z0) * gl.affine_inverse().origin, S, l1 + l2)
	var out_of := _clear_trunk(Y, P + aside, gl, S, l1, l2, side_l, hr.origin + aside, r_arm, dt)
	side_l = _to_side(own_l, out_of[0], (P + aside + out_of[1] - S).normalized(), out_of[2])
	aside = (aside + out_of[1]) * _there()
	P += aside
	# round the handle, the roll the wrist bends least in; the forearm then takes the twist (_untwist)
	var Z := _ease(HAND, Y, _roll(Y, P, gl, S, l1, l2, side_l), dt * ROLL)
	var on := Transform3D(Basis(Y.cross(Z), Y, Z), P)
	if _onto < 1.0:
		on = _onto_haft(on, M)
	var target := on * gl.affine_inverse()
	var W := target.origin
	var qa := target.basis.get_rotation_quaternion()
	var dW := W.distance_to(S)
	var d := aside + _come(W, S, l1 + l2)
	# the right arm is the clip's own but while it brings the prop in, and until its elbow is back from there
	if d != Vector3.ZERO or _brings:
		_brings = not _reach_eased(ELBOW_R, r_arm, hr.origin + d, hr.basis.get_rotation_quaternion(), dt) or d != Vector3.ZERO
		W += d - aside
	else:                                # (it sets out from where the clip had it: that and the clip's own turn came in one step)
		var top := _gp(int(r_arm[0]))
		var line := (hr.origin - top.origin).normalized()
		_ease(ELBOW_R, line, _square(top.basis * skeleton.get_bone_pose_position(int(r_arm[1])), line), INF)
	_reach_eased(ELBOW, arm, W, qa, dt, _to_side(own_l, out_of[0], (W - S).normalized(), out_of[2]))
	var out_l := _gp(fore).origin - S
	var out_r := _gp(int(r_arm[1])).origin - _gp(int(r_arm[0])).origin
	var had := _hands_low - LET_UP * cadence * maxf(dt, 0.0)      # (how far down they still are at the least, from the last step)
	# both hands come up again from where clear_jaw had them in the clip before, no further from the left shoulder than its arm reaches
	_hands_low = _begun[2] * (1.0 - own)
	if _hands_low > 0.0:
		W += _bring(r_arm, Vector3.DOWN * _hands_low, out_r)
		W += _bring(r_arm, (S - W).normalized() * clampf(W.distance_to(S) - (l1 + l2 - 0.01), 0.0, MOVE), out_r)
		_reach_arm(up, fore, hand, W, qa, out_l, 1.0)
	# twin of the page: a clip with clear_jaw, the support arm in the jaw: both hands come down (twice the depth, five times over, FWD in all,
	# no further than the left arm reaches), then the elbow swings clear of what is left. Each time over has the elbows out where they were
	# before the first: a hand goes close by its shoulder, and from the time before an elbow came out on either side of it
	var still := _elbow_down(up, fore, hand, qa, 0.0) if cj else 0.0
	var most := lerpf(_begun[2], FWD, own)
	var go := 0
	while go < 5 and still > 0.0 and _hands_low < most - 1e-4:
		# no further than the left arm reaches (|W + s d - S| = l1 + l2 - 0.01), or than it already stretches; and only as far as the clip
		# has come in (own): the arm brushes past the jaw as a chop begins, and had both hands go down and straight back up for it
		var dn := Vector3.DOWN
		var lim2 := l1 + l2 - 0.01
		var bq := (W - S).dot(dn)
		var cq := minf(0.0, (W - S).length_squared() - lim2 * lim2)
		var smax := -bq + sqrt(bq * bq - cq)
		var step := minf(minf(2.0 * still * own, most - _hands_low), smax)
		if step < 1e-4:
			break
		_hands_low += step
		W += _bring(r_arm, dn * step, out_r)
		_reach_arm(up, fore, hand, W, qa, out_l, 1.0)
		still = _elbow_down(up, fore, hand, qa, 0.0)
		go += 1
	# and they are not let go of at once: as a chop's next stroke begins the arm is out of the jaw within two steps, and they went up by as
	# much as 28 cm in one of them and straight back down, for the clip brings them down there. (After the loop, which begins afresh in every
	# step as before: begun from where the last one had them it ran ahead of the clip, 22 cm in a step of 1/144 s, and went on in a pause)
	if _hands_low < had:
		W += _bring(r_arm, Vector3.DOWN * (had - _hands_low), out_r)
		W += _bring(r_arm, (S - W).normalized() * clampf(W.distance_to(S) - (l1 + l2 - 0.01), 0.0, MOVE), out_r)
		_reach_arm(up, fore, hand, W, qa, out_l, 1.0)
		_hands_low = had
	jaw_need = _elbow_down(up, fore, hand, qa, _jaw_clear) if _jaw_clear > 0.0 else 0.0
	if dW > l1 + l2 - 0.01 and _jaw_clear > 0.0:
		var rh3: int = int(r_arm[2])
		_elbow_down(int(r_arm[0]), int(r_arm[1]), rh3, _gp(rh3).basis.get_rotation_quaternion(), _jaw_clear)
	_untwist(fore, hand, qa, smoothstep(0.0, 1.0, _onto), dt)
	reach = _gp(hand).origin.distance_to(W)
	var want := clampf((0.16 - reach) / 0.1, 0.0, 1.0)
	_hold2 = want if dt < 0.0 else _hold2 + clampf(want - _hold2, -dt * 4.0, dt * 4.0)
	_part_hold(arm, r_arm, minf(_hold2, w2), dt)
	if not _laid:
		_carried = [_saved.duplicate(), []]
		for b in all:
			_carried[1].append(skeleton.get_bone_pose_rotation(int(b)))


# the hold only so far (hw, 0..1)
func _part_hold(arm: Array, r_arm: Array, hw: float, dt: float) -> void:
	if hw >= 1.0 and _going.is_empty():
		return
	# it lets go, or takes hold again: the arms part of the way from where the clip has them
	var late := false
	for k in arm.size():
		var j := int(arm[k])
		skeleton.set_bone_pose_rotation(j, _part_way(j, _saved[k], skeleton.get_bone_pose_rotation(j), hw, dt))
		late = late or _going[j][1] != Quaternion.IDENTITY
	if hw >= 1.0:
		if not late:
			_going.clear()
	elif _brings:
		# the right hand turned as the clip has it all the way (joint by joint it turned the weapon off that, by as much as 53 degrees)
		var come := _gp(int(r_arm[2])).origin
		for k in r_arm.size():
			skeleton.set_bone_pose_rotation(int(r_arm[k]), _saved[arm.size() + k])
		var rt := _gp(int(r_arm[2]))
		_reach_arm(int(r_arm[0]), int(r_arm[1]), int(r_arm[2]), rt.origin.lerp(come, hw), rt.basis.get_rotation_quaternion(), _chest * (_eased[ELBOW_R][1] as Vector3), hw)


func _no_hold() -> void:                 # (the next step with one begins afresh)
	_two_way = NAN
	_forget_turns()


# the next step has the arms turned as its pose has them, at once, and both hands no further down than that asks for
func _forget_turns() -> void:
	_eased.clear()
	_going.clear()
	_brings = false
	_clear = NAN
	_hands_low = 0.0


# how far the right arm brings the prop in for a left wrist at W, from the shoulder at S with an arm so long. A prop standing on the
# ground (_on_ground: the cart) comes in level, its bar kept at its height
func _come(W: Vector3, S: Vector3, long: float) -> Vector3:
	var short := W.distance_to(S) - (long - 0.01)
	if short <= 0.0:
		return Vector3.ZERO
	var d := (S - W).normalized() * minf(short, MOVE)
	if held["R"] != null and props.get(held["R"], {}).get("ground") != null:
		d.y = 0.0
	return d


# joint j of the left arm part of the way from the clip's turn to the hold's, the shorter way round. Near half a turn that is now this way,
# now that, and the hand jumped by up to a metre: it is behind by as much then, and catches up
func _part_way(j: int, from: Quaternion, to: Quaternion, part: float, dt: float) -> Quaternion:
	var way := from.inverse() * to
	if way.w < 0.0:
		way = -way
	var q := from * Quaternion.IDENTITY.slerpni(way, part)
	var behind := Quaternion.IDENTITY
	if _going.has(j):
		behind = _going[j][1]
		if way.dot(_going[j][0]) < 0.0:
			behind = (q.inverse() * from * Quaternion.IDENTITY.slerpni(-way, part) * behind).normalized()
		var by := behind.angle_to(Quaternion.IDENTITY)
		behind = behind.slerp(Quaternion.IDENTITY, dt * ROLL / by) if by > dt * ROLL else Quaternion.IDENTITY
	_going[j] = [way, behind]
	return (q * behind).normalized()


# the way `to` that a part of the arms points, square to the line ax it turns round (both unit): no more than `most` radians from where
# the last step had it. Each has a dead spot where the pose says nothing of that way, and the least move there sent it round, by half a
# turn in one step: the hand on the haft with the clip's forearm along that, an elbow with the clip's in line with the hold, the forearm
# with the hand half a turn round on it
func _ease(what: int, ax: Vector3, to: Vector3, most: float) -> Vector3:
	if _eased.has(what):
		var was := _was(what, ax)
		var by := was.signed_angle_to(to, ax)
		if absf(by) > most:
			to = was.rotated(ax, signf(by) * most)
	var c := _chest.inverse()
	_eased[what] = [c * ax, c * to]
	return to


# where the last step had it, taken along by the chest (one may spin, or roll over) and by the swing of its line to ax
func _was(what: int, ax: Vector3) -> Vector3:
	var was: Array = _eased[what]
	return _square(Quaternion(_chest * (was[0] as Vector3), ax) * (_chest * (was[1] as Vector3)), ax)


func _square(v: Vector3, ax: Vector3) -> Vector3:
	return (v - ax * v.dot(ax)).normalized()


# _reach_arm, the elbow eased, and out to `side` if one is given. Whether that is where the clip has it
func _reach_eased(what: int, arm: Array, w: Vector3, q: Quaternion, dt: float, side := Vector3.ZERO) -> bool:
	var S := _gp(int(arm[0])).origin
	var ax := (w - S).normalized()
	var own := _square(_gp(int(arm[1])).origin - S, ax)
	var to := _ease(what, ax, own if side == Vector3.ZERO else _square(side, ax), dt * ROLL)
	_reach_arm(int(arm[0]), int(arm[1]), int(arm[2]), w, q, to, 0.0 if to == own else 1.0)
	return to == own


# the left arm out of the trunk, which it went through wherever a clip has the right hand low by the hip and the shoulder well back: the elbow
# goes over to CLEAR_ELBOW by as much as the arm lies in there and has less of it on that side, and both hands carry the thing
# CLEAR_WAY until no more than CLEAR_LEFT is in, or the right arm is in as deep, or CLEAR_MOST. [CLEAR_ELBOW as the chest has it, how far
# the thing goes, and the elbow (0..1)]
# Each step goes on from how far the last one had it, so nothing jumps
func _clear_trunk(Y: Vector3, P: Vector3, gl: Transform3D, S: Vector3, l1: float, l2: float, own: Vector3, hr: Vector3, r_arm: Array, dt: float) -> Array:
	var cu := _cap_of("LeftArm")
	var cf := _cap_of("LeftForeArm")
	var chest := _cap_of("Spine1")
	if cu.is_empty() or cf.is_empty() or chest.is_empty() or clear_off:
		return [own, Vector3.ZERO, 0.0]
	var pts := _trunk_now(chest, true)
	if pts.size() < 3:
		return [own, Vector3.ZERO, 0.0]
	var F: Vector3 = pts[1]["F"]
	var L: Vector3 = pts[1]["S"]
	var U := F.cross(L)
	var out := L * CLEAR_ELBOW.x + F * CLEAR_ELBOW.y + U * CLEAR_ELBOW.z
	var way := (L * CLEAR_WAY.x + F * CLEAR_WAY.y + U * CLEAR_WAY.z).normalized()
	var ru := float(cu["rb"])
	var ra := float(cf["ra"])
	var rb := float(cf["rb"])
	# no further than the right arm reaches, or than it already stretches (as for clear_jaw), and a thing on the ground stays
	var Sr := _gp(int(r_arm[0])).origin
	var Er := _gp(int(r_arm[1])).origin
	var r1 := Er.distance_to(Sr)
	var r2 := _gp(int(r_arm[2])).origin.distance_to(Er)
	var most := 0.0
	if not _laid and props.get(held["R"], {}).get("ground") == null:
		var lim := r1 + r2 - 0.01
		var bq := (hr - Sr).dot(way)
		most = clampf(-bq + sqrt(bq * bq + maxf(0.0, lim * lim - (hr - Sr).length_squared())), 0.0, CLEAR_MOST)
	var stretch := most
	var palm := gl.affine_inverse().origin
	var cuts := _cuts(pts)
	var arm := [cuts, Y, gl, S, l1, l2, own, out, palm, ru, ra, rb]
	var got := []
	var at_once := is_nan(_clear)
	if at_once:
		_clear = 0.0
	for k in 24 if at_once else 1:
		got = _arm_at(arm, P + way * minf(_clear, most))
		var deep: float = got[1]
		if most <= 0.0 or deep <= CLEAR_LEFT and _clear <= 0.0:
			break
		if k == 0:
			# not where that takes the arm no further out: a hand down by the belly goes up through it
			var wrist: Vector3 = got[2]
			most *= smoothstep(-0.01, 0.02, float(_arm_at(arm, P, wrist)[1]) - float(_arm_at(arm, P + way * most, wrist)[1]))
		var need := deep - CLEAR_LEFT
		if need > 0.0:
			# (with the right one in deeper it comes back to where they are in alike: left where a swing had it, it stood off by how it came there)
			var Wr := hr + way * minf(_clear, most)
			need = deep - maxf(CLEAR_LEFT, _arm_in(cuts, Sr, Wr, r1, r2, Er - Sr, ru, ra, rb))
		if at_once:
			_clear = clampf(_clear + need, 0.0, most)
		else:
			_clear = move_toward(_clear, clampf(_clear + need * CLEAR_RATE * dt, 0.0, most), CLEAR_S * dt)
	return [out, way * minf(_clear, stretch), got[0]]


# how far over the elbow goes (0..1) with the left hand's place on the haft at P, and how deep the arm then is in the trunk (_clear_trunk, _arm_in)
# and where the wrist is from there (`wrist`, if that is known: near enough)
func _arm_at(arm: Array, P: Vector3, wrist := Vector3.ZERO) -> Array:
	var Y: Vector3 = arm[1]
	var S: Vector3 = arm[3]
	var own: Vector3 = arm[6]
	var out: Vector3 = arm[7]
	if wrist == Vector3.ZERO:
		var Z := _roll(Y, P, arm[2], S, arm[4], arm[5], own)
		wrist = Basis(Y.cross(Z), Y, Z) * (arm[8] as Vector3)
	var W := P + wrist
	var deep := _arm_in(arm[0], S, W, arm[4], arm[5], own, arm[9], arm[10], arm[11])
	if deep <= 0.0:
		return [0.0, deep, wrist]
	var there := _arm_in(arm[0], S, W, arm[4], arm[5], out, arm[9], arm[10], arm[11])
	var share := smoothstep(0.0, 0.04, deep) * smoothstep(-0.01, 0.02, deep - there) * _there()
	if share <= 0.0:
		return [0.0, deep, wrist]
	return [share, _arm_in(arm[0], S, W, arm[4], arm[5], _to_side(own, out, (W - S).normalized(), share), arm[9], arm[10], arm[11]), wrist]


# an elbow's way from the line ax between shoulder and wrist: that share of the way round it from `own` to `out`
func _to_side(own: Vector3, out: Vector3, ax: Vector3, share: float) -> Vector3:
	var from := _square(own, ax)
	return from if share <= 0.0 else from.rotated(ax, from.signed_angle_to(_square(out, ax), ax) * share)


# how deep an arm from the shoulder at S to the wrist at W, its elbow out toward `out`, lies in the trunk (cuts: _cuts), its thickness
# (ru at the elbow, ra to rb along the forearm) counted: the upper arm's end as in _body_fix, and the forearm. OUT_BY clear is enough
const OUT_BY := 0.05
func _arm_in(cuts: Array, S: Vector3, W: Vector3, l1: float, l2: float, out: Vector3, ru: float, ra: float, rb: float) -> float:
	var v := W - S
	var d := clampf(v.length(), absf(l1 - l2) + 1e-3, l1 + l2 - 0.01)
	var ax := v.normalized()
	var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var E := S + ax * x + _square(out, ax) * sqrt(l1 * l1 - x * x)
	W = S + ax * d
	var worst := -OUT_BY
	for i in cuts.size():
		worst = _limb_in(cuts[i], E, W, ra, rb, worst)
		if i < cuts.size() - 1:            # (not the top of the chest: the shoulder is there)
			worst = _limb_in(cuts[i], S.lerp(E, UPLOW), E, ru, ru, worst)
	return worst


# the trunk's sections (_trunk_now) for _limb_in: from one's middle, how far to the next one's, that squared, the widest it is, and the two
func _cuts(pts: Array) -> Array:
	var cuts := []
	for i in range(1, pts.size()):
		var u: Dictionary = pts[i - 1]
		var o: Dictionary = pts[i]
		var by: Vector3 = o["p"] - u["p"]
		cuts.append([u["p"], by, by.length_squared(), maxf(maxf(u["w"], o["w"]), maxf(u["d"], o["d"])), u, o])
	return cuts


# how deep a limb from p to q, ra to rb thick, is in one of them; `least` if that is more (_closest and _rad in one, for the crowd's sake)
func _limb_in(cut: Array, p: Vector3, q: Vector3, ra: float, rb: float, least: float) -> float:
	var d1 := q - p
	var d2: Vector3 = cut[1]
	var r: Vector3 = p - (cut[0] as Vector3)
	var a := d1.length_squared()
	var e: float = cut[2]
	var f := d2.dot(r)
	var c := d1.dot(r)
	var b := d1.dot(d2)
	var den := a * e - b * b
	var s := clampf((b * f - c * e) / den, 0.0, 1.0) if den > 1e-12 else 0.0
	var t := (b * s + f) / e
	if t < 0.0:
		t = 0.0
		s = clampf(-c / a, 0.0, 1.0)
	elif t > 1.0:
		t = 1.0
		s = clampf((b - c) / a, 0.0, 1.0)
	var g := r + d1 * s - d2 * t
	var far := lerpf(ra, rb, s) - g.length()
	if far + float(cut[3]) <= least:
		return least
	var u: Dictionary = cut[4]
	var o: Dictionary = cut[5]
	var w := lerpf(u["w"], o["w"], t)
	var h := lerpf(u["d"], o["d"], t)
	var x := g.dot((u["S"] as Vector3).lerp(o["S"], t).normalized())
	var z := g.dot((u["F"] as Vector3).lerp(o["F"], t).normalized())
	var n := x * x + z * z
	return maxf(least, far + (w * h * sqrt(n / (h * h * x * x + w * w * z * z)) if n > 1e-18 else h))


# which way the left grip's +Z points, turned round a handle at P (its +Y along Y), for the wrist to bend least: the hand's own axis (wrist to
# knuckles) along the forearm as the arm will lie, from the shoulder at S, l1 and l2 long, its elbow out toward `out`. (Along the forearm the
# clip has, it was bent by 67 degrees on average, folded back: that one hangs down in many a clip in which the arm then goes to the handle.)
# The elbow lies as the wrist does, and that as the hand is turned: each round of the two comes some twelve times nearer
func _roll(Y: Vector3, P: Vector3, gl: Transform3D, S: Vector3, l1: float, l2: float, out: Vector3) -> Vector3:
	if _h_ax == Vector3.ZERO:
		_h_ax = gl.basis.get_rotation_quaternion().inverse() * skeleton.get_bone_rest(skeleton.find_bone("LeftHandMiddle1")).origin.normalized()
	var wrist := gl.affine_inverse().origin          # from the handle, in the grip's frame,
	var ahead := Vector2(_h_ax.z, _h_ax.x).normalized().cross(Vector2(wrist.z, wrist.x))        # and how far the handle lies out of the hand's line
	var from := Vector3.ZERO
	var Z := Vector3.ZERO
	for k in ROUNDS:
		var w := P + from - S
		var d := clampf(w.length(), absf(l1 - l2) + 1e-3, l1 + l2 - 0.01)        # (the right arm brings the thing in from further off)
		var ax := w.normalized()
		var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
		var elbow := ax * x + _square(out, ax) * sqrt(l1 * l1 - x * x)
		var v := (ax * d - from - elbow).slide(Y)     # from the elbow to the handle, across it
		Z = v * _h_ax.z + v.cross(Y) * _h_ax.x
		if Z.length_squared() < 1e-8:
			Z = Quaternion(Vector3.UP, Y) * Vector3.BACK
		Z = Z.normalized().rotated(Y, asin(clampf(ahead / maxf(v.length(), 1e-4), -1.0, 1.0)))
		from = Basis(Y.cross(Z), Y, Z) * wrist
	return Z


# how far that is on its way from the ground onto the haft
func _there() -> float:
	return smoothstep(0.0, 1.0, _onto)


# as one gets up, the left grip on its way from where the clip has it (M) into the hold (on: its Y along the haft)
func _onto_haft(on: Transform3D, M: Transform3D) -> Transform3D:
	# the way round it began with: near half a turn the shorter one is now this, now that
	var there := _there()
	var q := on.basis.get_rotation_quaternion()
	var turn := (M.basis.get_rotation_quaternion() * q.inverse()).normalized()
	_onto_turn = turn if turn.dot(_onto_turn) >= 0.0 else -turn
	return Transform3D(Basis(Quaternion.IDENTITY.slerpni(_onto_turn, 1.0 - there) * q), M.origin.lerp(on.origin, there))


# the right hand moved by v, or as far as its arm goes, its turn kept and its elbow out to `out`: how far it went (_two_hands brings the left one along)
func _bring(arm: Array, v: Vector3, out: Vector3) -> Vector3:
	var hand := int(arm[2])
	var t := _gp(hand)
	_reach_arm(int(arm[0]), int(arm[1]), hand, t.origin + v, t.basis.get_rotation_quaternion(), out, 1.0)
	return _gp(hand).origin - t.origin


# twin of untwist: the forearm takes TWIST of the hand's turn about the forearm's line away from its rest turn on it, and
# the hand keeps its turn q (skeleton space). share: of that, for a hand still on its way onto the haft. dt: eased (_ease), for the left one.
# mid: the hand's turn is counted from half a turn short of this to half a turn past it (by the shorter way, but for a hand held near that)
func _untwist(fore: int, hand: int, q: Quaternion, share := 1.0, dt := NAN, mid := 0.0) -> void:
	var J: Array = skel["joints"]
	var qg := q * (_gp(fore).basis.get_rotation_quaternion() * KChar._q(J[hand]["r"])).inverse()
	var fl := (_gp(hand).origin - _gp(fore).origin).normalized()
	var ang := 2.0 * atan2(qg.x * fl.x + qg.y * fl.y + qg.z * fl.z, qg.w)
	if ang > mid + PI:
		ang -= TAU
	elif ang < mid - PI:
		ang += TAU
	var by := ang * TWIST * share
	if not is_nan(dt):
		var side := _square(_gp(fore).basis.x, fl)
		var to := side.rotated(fl, by)
		# the hand turned past half way round on it: the forearm's share is one to the other side now. It stays on its own up to WRING
		if _eased.has(FORE) and _was(FORE, fl).dot(to) < 0.0 and TAU - absf(ang) < WRING:
			by = (ang - signf(ang) * TAU) * TWIST * share
			to = side.rotated(fl, by)
		var eased := _ease(FORE, fl, to, dt * ROLL_FORE)
		if eased != to:
			by = side.signed_angle_to(eased, fl)
	_turn(fore, Quaternion(fl, by))
	var par := skeleton.get_bone_parent(hand)
	skeleton.set_bone_pose_rotation(hand, (_gp(par).basis.get_rotation_quaternion().inverse() * q).normalized())


# the two-bone solve: the elbow opens or closes to the distance, the upper arm swings onto the target with the elbow
# turned back to the side it was on, and the hand turns to q (all in the skeleton's space)
# pole_dir (a direction, optional): the elbow goes that way from the shoulder-to-target line instead, by pw (0..1)
func _reach_arm(up: int, fore: int, hand: int, w: Vector3, q: Quaternion, pole_dir := Vector3.ZERO, pw := 0.0) -> void:
	var S := _gp(up).origin
	var E := _gp(fore).origin
	var T := _gp(hand).origin
	var l1 := E.distance_to(S)
	var l2 := T.distance_to(E)
	var d := clampf(w.distance_to(S), absf(l1 - l2) + 1e-3, l1 + l2 - 1e-3)
	var u := S - E
	var v := T - E
	var cur := u.angle_to(v)
	var want := acos(clampf((l1 * l1 + l2 * l2 - d * d) / (2.0 * l1 * l2), -1.0, 1.0))
	var k := u.cross(v)
	if k.length_squared() < 1e-10:
		k = Vector3(0, 0, 1).cross(u)
	_turn(fore, Quaternion(k.normalized(), want - cur))
	var pole := E
	T = _gp(hand).origin
	_turn(up, Quaternion((T - S).normalized(), (w - S).normalized()))
	E = _gp(fore).origin
	var ax := (w - S).normalized()
	var eu := (E - S) - ax * ax.dot(E - S)
	var pu := (pole - S) - ax * ax.dot(pole - S)
	if eu.length_squared() > 1e-8 and pu.length_squared() > 1e-8:
		var a := eu.angle_to(pu)
		if eu.cross(pu).dot(ax) < 0.0:
			a = -a
		if pw > 0.0 and pole_dir != Vector3.ZERO:
			var p2 := pole_dir - ax * ax.dot(pole_dir)
			if p2.length_squared() > 1e-8:
				var a2 := eu.angle_to(p2)
				if eu.cross(p2).dot(ax) < 0.0:
					a2 = -a2
				a += pw * wrapf(a2 - a, -PI, PI)
		_turn(up, Quaternion(ax, a))
	var par := skeleton.get_bone_parent(hand)
	skeleton.set_bone_pose_rotation(hand, (_gp(par).basis.get_rotation_quaternion().inverse() * q).normalized())


# twin of elbowDown: an arm _two_hands solved has its elbow swung about the shoulder-to-wrist line (the hand stays,
# turned to q) until the upper arm, from ELB_FROM of its length to the elbow, is out of the jaw and the skull (faces
# jaw, head). Returns the depth left (swing 0: only measures it; between 0 and 1 so much of the turn, a clip with clear_jaw
# beginning or ending). It goes toward where the arm is farthest out, the nearer way round, and no further than it takes. (The
# page turns it away from the deepest place, three times by as much as ELB_MAX, and on the way it went first: an arm nearly
# stretched it took from 5 cm in to 10)
const ELB_FROM := 0.4
const ELB_LOOKS := 12                    # places round that line looked at for the one farthest out
const ELB_BACK := deg_to_rad(150.0)      # with that farther round than this, the elbow goes the way it went in the last step
const FWD := 0.4
var _elb_s := {}


func _elbow_down(up: int, fore: int, hand: int, q: Quaternion, swing: float) -> float:
	if _head < 0:
		return 0.0
	var nm := skeleton.get_bone_name(up)
	var cu := _cap_of(nm)
	if cu.is_empty():
		return 0.0
	var balls := []                      # the jaw and the skull, as wide as they are with the arm's thickness
	for n: String in ["jaw", "head"]:
		var fp := _face_point(n)
		if fp.size() >= 2 and float(fp[1]) > 0.0:
			balls.append([fp[0], float(fp[1]) + float(cu["r"]) + BF])
	var S := _gp(up).origin
	var E := _gp(fore).origin
	var need := _in_face(balls, S, E)
	if need <= 0.0:
		if swing > 0.0:
			_elb_s.erase(nm)
		return 0.0
	if swing <= 0.0:
		return need
	var K := (_gp(hand).origin - S).normalized()
	var M := S + K * K.dot(E - S)
	var T := E - M
	if T.length() < 0.005:               # (stretched: there is no way round to go)
		return need
	var deep := func(a: float) -> float: return _in_face(balls, S, M + T.rotated(K, a))
	var gap := TAU / ELB_LOOKS
	var looks := range(ELB_LOOKS).map(func(k: int) -> float: return deep.call(k * gap))
	var k := looks.find(looks.min())
	var a: float = looks[k - 1]
	var b: float = looks[(k + 1) % ELB_LOOKS]
	var best := wrapf((k + 0.5 * (a - b) / maxf(1e-9, a + b - 2.0 * looks[k])) * gap, -PI, PI)
	if absf(best) > ELB_BACK and _elb_s.has(nm) and signf(best) != _elb_s[nm]:
		best += TAU * _elb_s[nm]
	_elb_s[nm] = signf(best)
	if deep.call(best) < 0.0:
		var near := 0.0
		for go in 8:
			var half := (near + best) * 0.5
			if deep.call(half) > 0.0:
				near = half
			else:
				best = half
	_turn(up, Quaternion(K, best * swing))
	var par := skeleton.get_bone_parent(hand)
	skeleton.set_bone_pose_rotation(hand, (_gp(par).basis.get_rotation_quaternion().inverse() * q).normalized())
	return maxf(0.0, _in_face(balls, S, _gp(fore).origin))


# how deep an upper arm from S to E is in the deepest of those (below 0: how far out of the nearest)
func _in_face(balls: Array, S: Vector3, E: Vector3) -> float:
	var most := -INF
	var P := S.lerp(E, ELB_FROM)
	var seg := E - P
	for b: Array in balls:
		var c: Vector3 = b[0]
		var t := clampf((c - P).dot(seg) / maxf(1e-9, seg.length_squared()), 0.0, 1.0)
		most = maxf(most, float(b[1]) - c.distance_to(P + seg * t))
	return most


# the playing clip's data/clips.json entry
func _clip_info() -> Dictionary:
	return clip_data.get(_clip, {}) if _clip != "" else {}


## how much of the left hand the clip leaves for the haft (0..1). One who gets up has it on the ground: put on the haft from the
## first step on, it jumped by as much as 80 cm, and the arm went after the weapon through the ground and the other arm
func _left_free() -> float:
	if _rise != null:
		return 0.0
	if not KCharRise.LEFT_FREE.has(_clip) or not player.is_animation_active():
		return 1.0
	return clampf((player.current_animation_position - float(KCharRise.LEFT_FREE[_clip])) / ONTO_S, 0.0, 1.0)


# twin of leadLeft and slide in 50-figure.js: a clip with lead_left takes a prop with a one-point support the other
# way round (the prop slides half the support's offset up through the right hand; the left hand holds above it). It goes
# over into that hold in LEAD_IN seconds and back out of it in LEAD_OUT (the page's in one step), the left hand round the right one
func _lead_left() -> bool:
	var sp := _support()
	return sp.size() == 6 and bool(_clip_info().get("lead_left", false)) and sp[0] == sp[3] and sp[1] == sp[4] and sp[2] == sp[5]


func _slide(dt: float) -> void:
	var to := 1.0 if _lead_left() else 0.0
	_lead = to if dt < 0.0 or _afresh else move_toward(_lead, to, dt / (LEAD_IN if to > 0.0 else LEAD_OUT))
	# (one who lay holding on has the hold in the pose it lay in, and lets go of it with that)
	var free := _left_free()
	_onto = free if dt < 0.0 or _afresh or _rise != null else move_toward(_onto, free, dt / ONTO_S)
	if dt < 0.0 or _afresh or _onto <= 0.0:
		_onto_turn = Quaternion.IDENTITY
	if _afresh:                          # (hold() went by the pose the step before had left, not the clip's)
		_forget_turns()
	_since = INF if dt < 0.0 or _afresh else _since + dt * cadence
	_afresh = dt < 0.0
	if not _holders.has("R") or _holders["R"].get_child_count() == 0:
		return
	var m := _holders["R"].get_child(0) as Node3D
	if m == null:
		return
	var sp := _support()
	if _lead > 0.0 and sp.size() == 6:
		m.position = Vector3(sp[0], sp[1], sp[2]) * -0.5 * _lead
	else:
		m.position = Vector3.ZERO


# the face's points (data/clips.json faces, metres from the head joint in the skeleton's frame at rest): turned with
# the head. Returns [point, radius] (the radius 0 when the entry has none), or [] for a point the body lacks
## the hips where the clip put them, its motion from the rest scaled to a child's legs (hips_k: a 4-year-old's sit drops
## less than half as far as a man's), and up or down by what the sliders do to the legs. Not so on a chair: the worlds
## put the seat as high for one as for another, so there a grown figure's hips are as high as the clip has them
func _hips_clip() -> Vector3:
	var t := in_clip()
	var r := KChar._v(skel["joints"][_hips]["t"])
	var p := skeleton.get_bone_pose_position(_hips)
	var k := lerpf(_hips_from, hips_scale(_clip), t)
	_hips_as = p.y
	# (one its host has sat down has its seat worked out on the clip as it is: KCharSit)
	var own := 1.0 - _sits.k if _sits != null else 1.0
	_sat = _sat_from.lerp(_seat_in(_clip, _now()), t) * own
	_down = lerpf(_down_from, 1.0 if _on_floor(_clip) else 0.0, t) * own
	return (p if k == 1.0 else r + (p - r) * k) + (morph["d"][_hips] as Vector3) - Vector3(0.0, _sat.y, 0.0)


const DEEPER := 0.06                    # of what its legs are longer by: so much thicker the body is, too, from the hips' joints down to the seat
var _sat := Vector3.ZERO                # how much of the pose sits on a chair, 0 to 1, how much lower the hips are for it than the legs would have them, and
                                        # how much higher than on a chair of KSeats.CLIP_SEAT
var _hips_as := NAN                     # how high the clip has just put the hips; none once the feet have been brought to the floor for that


# whether `clip` sits on a chair, for a figure with other legs than the clip was made on or on a seat of another height. In a saddle
# (seat_legs), or on strides of its own, it does not
func _takes_seat(clip: String) -> bool:
	return (legs_up != 0.0 or not is_nan(seat_h)) and gait == null and _seat.is_empty() and player.has_animation(clip) and player.get_animation(clip).has_meta(KCharTread.SEAT)


## how much higher the seat is than the one `clip` has this figure on, metres (lower: less than 0; none where it does not sit). That one is as high as
## the clip was made for, in the figure's own size, and a child's lower still
func seat_up(clip: String) -> float:
	if is_nan(seat_h) or not player.has_animation(clip) or not player.get_animation(clip).has_meta(KCharTread.SEAT):
		return 0.0
	var young := (morph["d"][_hips] as Vector3).y - legs_up + (1.0 - hips_scale(clip)) * (float(player.get_animation(clip).get_meta(KCharTread.SEAT)) + KCharTread.KSeats.HIP_OVER)
	return seat_h - (KCharTread.KSeats.made_for(clip) + young) * size


# what _sat is in `clip` at `t`: lower by nothing while it still stands, by all of it once it is down
func _seat_in(clip: String, t: float) -> Vector3:
	if not _takes_seat(clip):
		return Vector3.ZERO
	var down := KChar._v(skel["joints"][_hips]["t"]).y - _hips_in(clip, t).y
	var on := smoothstep(0.0, float(player.get_animation(clip).get_meta(KCharTread.SEAT)), down)
	var up := seat_up(clip) / size
	var over := maxf(0.0, up + KCharTread.KSeats.made_for(clip) - KCharTread.KSeats.CLIP_SEAT)
	return Vector3(1.0, (legs_up * (1.0 - DEEPER) - up) * on, over * smoothstep(0.6, 1.0, on))


# where `clip` has the hips at `t`, on the body it was made on
func _hips_in(clip: String, t: float) -> Vector3:
	var a := player.get_animation(clip)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	return a.position_track_interpolate(place, t) if place >= 0 else KChar._v(skel["joints"][_hips]["t"])


## how far ahead (z) and to its left (x) of where the figure stands `clip` first has the hips, metres
func hips_off(clip: String) -> Vector3:
	if not player.has_animation(clip):
		return Vector3.ZERO
	var r := KChar._v(skel["joints"][_hips]["t"])
	var p := r + (_hips_in(clip, 0.0) - r) * hips_scale(clip) + (morph["d"][_hips] as Vector3)
	return Vector3(p.x, 0.0, p.z) * size


# how far on the clip is
func _now() -> float:
	if player.is_playing():
		return player.current_animation_position
	return player.get_animation(_clip).length if player.has_animation(_clip) else 0.0


## how much of him is in the clip that plays, and no longer in the one before: 1, all
func in_clip() -> float:
	return clampf(_pose_fade / maxf(_fade_s, 1e-3), 0.0, 1.0)


## how high the hips are, in the skeleton's frame, `at` seconds into `clip`,
func hips_in(clip: String, at := 0.0) -> float:
	var rest: float = KChar._v(skel["joints"][_hips]["t"]).y
	var up := (_hips_in(clip, at).y - rest) * hips_scale(clip) if player.has_animation(clip) else 0.0
	return (morph["t"][_hips] as Vector3).y + up


## and as he was posed last
func hips_now() -> float:
	return skeleton.get_bone_pose_position(_hips).y


## how much of `clip`'s hips motion this figure takes. A clip whose soles lie on the floor (KCharTread) keeps them there on legs of
## any length only if its hips go up and down in the legs' own measure, and so does one that sits on the ground (KCharGround); the
## others go by hips_k
func hips_scale(clip: String) -> float:
	return legs_k if _treads(clip) or _on_floor(clip) else hips_k


func _treads(clip: String) -> bool:
	return player.has_animation(clip) and player.get_animation(clip).has_meta(KCharTread.MENDED)


# does it sit on the ground?
func _on_floor(clip: String) -> bool:
	return player.has_animation(clip) and player.get_animation(clip).has_meta(KCharGround.MARK)


var _down := 0.0                         # how far the figure is down there, 0 to 1


# the hands that lie on a leg of one who sits on the ground: they stay there as the trunk above them takes the figure's own posture. Of each
# [its arm's three bones, where it is, how it is turned, how much it lies there, 0 to 1, where the elbow points]
func _hands_laid() -> Array:
	var out := []
	for i in 2:
		var side: String = ["Left", "Right"][i]
		var arm := ["Arm", "ForeArm", "Hand"].map(func(b: String) -> int: return skeleton.find_bone(side + b))
		var g := _gp(arm[2])
		var palm := g * (skeleton.get_bone_rest(skeleton.find_bone(side + "HandMiddle1")).origin * 0.7)
		var off := INF
		for leg: String in ["LeftUpLeg", "LeftLeg", "RightUpLeg", "RightLeg"]:
			var from := skeleton.find_bone(leg)
			var to := skeleton.find_bone(leg.replace("UpLeg", "Leg") if leg.contains("Up") else leg.replace("Leg", "Foot"))
			off = minf(off, palm.distance_to(Geometry3D.get_closest_point_to_segment(palm, _gp(from).origin, _gp(to).origin)))
		var on := (1.0 - smoothstep(KCharTread.LIES_ON[0], KCharTread.LIES_ON[1], off)) * smoothstep(0.4, 1.0, _down)
		if on > 0.0:
			var up := _gp(arm[0]).origin
			var bends := (_gp(arm[1]).origin - up).slide((g.origin - up).normalized())
			out.append(arm + [g.origin, g.basis.get_rotation_quaternion(), on, KCharGround.elbow_way(i, bends)])
	return out


## ... and back to where they lay, once the trunk is held another way
func _hands_laid_back(laid: Array) -> void:
	for h: Array in laid:
		var at := _gp(h[2])
		_reach_arm(h[0], h[1], h[2], at.origin.lerp(h[3], h[5]), at.basis.get_rotation_quaternion().slerp(h[4], h[5]), h[6], h[5])


# the ankles as the clip has them, how the feet are turned, and how far the hips are from them. On the way from one clip into another the soles are
# held to the ground (`soles`; not for one who sets his feet down himself: KCharTurn)
func _feet(soles := true) -> Array:
	var out := []
	for side: String in ["Left", "Right"]:
		var g := _gp(skeleton.find_bone(side + "Foot"))
		out.append([g.origin, g.basis.get_rotation_quaternion(), g.origin.distance_to(_gp(skeleton.find_bone(side + "UpLeg")).origin)])
	if _sat.x > 0.0 and not is_nan(_hips_as):
		_feet_sat(out)
	if soles and _mix < 1.0:
		_on_soles(out)
	return out


# on a chair the hips are as high as on the body the clip was made on, over longer or shorter legs: each sole goes as high over the floor
# as that body has it, its bones turned as these are. A foot crossed over the other leg goes up or down with that one's. A leg too short
# for so far out puts its foot down nearer, back to under the knee; where the seat is too high even for that, it hangs.
# On a seat higher than the clips' the thighs come to lie on its edge: they slope no further, the heel comes up, and then the foot hangs
const OVER_FOOT := [0.06, 0.14]          # metres over the other foot: crossed from there on, and wholly so
const SEATED := 0.3                      # of _sat: the feet are the chair's from there on, for the legs are bent before the hips are down
const SLOPES := 12.5                     # degrees: so far down a thigh may slope on a high seat, or as far as it does on one of KSeats.CLIP_SEAT
const TIPTOE := 30.0                     # and the most a foot points down from it
func _feet_sat(feet: Array) -> void:
	var high := []
	var up := []
	for i in 2:
		var side: String = ["Left", "Right"][i]
		var at: Vector3 = feet[i][0] + Vector3(0.0, _hips_as - skeleton.get_bone_pose_position(_hips).y, 0.0)
		for b: String in ["UpLeg", "Leg", "Foot"]:
			var bone := skeleton.find_bone(side + b)
			at -= _gp(skeleton.get_bone_parent(bone)).basis.get_rotation_quaternion() * ((morph["t"][bone] as Vector3) - KChar._v(skel["joints"][bone]["t"]))
		high.append(_sole_high(side, at, feet[i][1], false))
		up.append(high[i] - _sole_high(side, feet[i][0], feet[i][1]))
	for i in 2:
		var side: String = ["Left", "Right"][i]
		var shin := skeleton.find_bone(side + "Leg")
		var hip := _gp(skeleton.find_bone(side + "UpLeg")).origin
		var to: Vector3 = feet[i][0] - hip
		to.y += lerpf(up[i], up[1 - i], smoothstep(OVER_FOOT[0], OVER_FOOT[1], high[i] - high[1 - i]))
		var thigh_long := (morph["t"][shin] as Vector3).length()
		var shin_long := (morph["t"][skeleton.find_bone(side + "Foot")] as Vector3).length()
		if _sat.z > 0.0:
			var ahead := Vector2(to.x, to.z).length() - thigh_long * cos(deg_to_rad(SLOPES))
			var reach := thigh_long * sin(deg_to_rad(SLOPES)) + sqrt(maxf(0.0, shin_long * shin_long - ahead * ahead))
			var heel := maxf(0.0, -to.y - maxf(-to.y - _sat.z, reach))
			to.y += heel + maxf(0.0, -high[i])         # (with the heel up _on_soles would not see that it was under the floor)
			var tip := _on_ball(side, feet[i][1], heel)
			feet[i][1] = tip[0]
			feet[i].append(tip[1])
		var long := maxf(feet[i][2], (thigh_long + shin_long) * KCharTread.BENT)
		if to.length_squared() > long * long:
			var knee := _gp(shin).origin - hip
			var out := Vector2(to.x, to.z).length()
			var near := maxf(Vector2(knee.x, knee.z).length(), sqrt(maxf(0.0, long * long - to.y * to.y)))
			if near < out:
				to = Vector3(to.x * near / out, to.y, to.z * near / out)
		feet[i][0] = (feet[i][0] as Vector3).lerp(hip + to, smoothstep(0.0, SEATED, _sat.x))
	_hips_as = NAN


# a foot turned as `q`, its ankle `up` higher than the sole needs to lie on the floor, pointed down until the ball of it does, or as far as it goes:
# how it is turned then, and its toes, which stay flat on the floor for as long as they reach it
func _on_ball(side: String, q: Quaternion, up: float) -> Array:
	var s := _sole(side)
	var about := (q * (s[2] as Vector3)).normalized()
	var ball := q * (s[1] as Vector3)
	var out := Vector2(Vector2(ball.x, ball.z).length(), -ball.y)
	var down := clampf(asin(minf(1.0, (out.y + up) / out.length())) - out.angle(), 0.0, deg_to_rad(TIPTOE))
	var over := maxf(0.0, out.y + up - out.length() * sin(out.angle() + down))
	var toes := q * skeleton.get_bone_pose_rotation(skeleton.find_bone(side + "ToeBase"))
	var dips := asin(clampf(-(toes * (s[5] as Vector3)).y, -1.0, 1.0))
	return [Quaternion(about, down) * q, Quaternion(about, minf(down, asin(minf(1.0, over / KCharTread.TOES)) - dips)) * toes]


# how much of the figure's weight is on a knee: one on the floor, the hip well over it
func _kneels() -> float:
	var out := 0.0
	for side: String in ["Left", "Right"]:
		var knee := _gp(skeleton.find_bone(side + "Leg")).origin.y
		out = maxf(out, (1.0 - smoothstep(0.06, 0.1, knee + skeleton.position.y / size))
			* smoothstep(0.1, 0.25, _gp(skeleton.find_bone(side + "UpLeg")).origin.y - knee))
	return out


# where the thighs hang from the hips: [the left one's joint, the right one's]
func _hip_joints() -> Array:
	return ["LeftUpLeg", "RightUpLeg"].map(func(b: String) -> Vector3: return _gp(skeleton.find_bone(b)).origin)


# there the posture leans the pelvis about its own side axis, not the figure's: the joints `was` go back to where the clip has them (`by` so much),
# and with them the knees, both of them. The thighs and the back keep their ways
func _hips_back(was: Array, by: float) -> void:
	var now := _hip_joints()
	var turns := {}
	for b: String in ["Spine", "LeftUpLeg", "RightUpLeg"]:
		turns[b] = _gp(skeleton.find_bone(b)).basis.get_rotation_quaternion()
	var back := Quaternion().slerp(Quaternion((now[0] - now[1]).normalized(), (was[0] - was[1]).normalized()), by)
	_turn(_hips, back)
	for b: String in turns:
		skeleton.set_bone_pose_rotation(skeleton.find_bone(b), (_gp(_hips).basis.get_rotation_quaternion().inverse() * (turns[b] as Quaternion)).normalized())
	now = _hip_joints()
	skeleton.set_bone_pose_position(_hips, skeleton.get_bone_pose_position(_hips) + (was[0] + was[1] - now[0] - now[1]) / 2.0 * by)


# the posture leans the pelvis about the figure's own side axis, so where a clip has the hips turned to one side (crouch_walk, idle_5, a
# fighter's stance) one hip goes up by as much as 3 cm and the other down. The hips are let down until the leg of a foot that stands is
# no straighter than the clip has it: in LETS seconds or so, for a lunge puts its foot down within a frame. Not on a chair, which has them up.
# Who puts his feet himself (goes_round) goes down no faster than he would
const LETS := 0.06
const LETS_BY := 0.8                     # metres a second
var _sunk := 0.0                         # how far they are let down


func _down_to(feet: Array, dt: float) -> void:
	var down := 0.0
	for i in 2:
		var side: String = ["Left", "Right"][i]
		var hip := _gp(skeleton.find_bone(side + "UpLeg")).origin
		var knee := _gp(skeleton.find_bone(side + "Leg")).origin
		var long := maxf(feet[i][2], (hip.distance_to(knee) + knee.distance_to(_gp(skeleton.find_bone(side + "Foot")).origin)) * KCharTread.BENT)
		var to: Vector3 = hip - feet[i][0]
		var level := to.x * to.x + to.z * to.z
		if to.length_squared() > long * long and level < long * long:
			var high: float = (feet[i][0] as Vector3).y + skeleton.position.y / size
			down = maxf(down, (to.y - sqrt(long * long - level)) * (1.0 - smoothstep(0.12, 0.2, high)))
	down *= 1.0 - _sat.x
	_let_down(down, dt)
	if _sunk > 1e-5:
		skeleton.set_bone_pose_position(_hips, skeleton.get_bone_pose_position(_hips) - Vector3(0.0, _sunk, 0.0))


func _let_down(down: float, dt: float) -> void:
	var to := lerpf(down, _sunk, exp(-dt / LETS)) if dt > 0.0 else down
	_sunk = move_toward(_sunk, to, LETS_BY * dt) if goes_round != null and dt > 0.0 else to


# while one clip gives way to the next the joints' turns are mixed, and feet that stand in both of them come out as much as 20 cm under the
# floor, on their edge. A sole goes no deeper, and near the floor leans no more, than on a straight way from the one clip to the other
const LEVEL_OFF := [0.02, 0.08]          # metres over the floor: near it up to there, and from there on not at all
const LAID_OFF := [0.35, 0.55]           # metres the hips are over it: under that the figure lies or sits there, its feet on their sides however high
var _mix := 1.0                          # the new clip's part in the pose (_fade)
var _sole_from := {}                     # side -> how deep the sole was under the floor as it began, metres, and how it leant, radians
var _sole_to := {}                       # side -> and as it ends
var _soles := {}                         # side -> from the ankle, in the foot's own frame: to under the heel and under the ball; its left, up and ahead;
                                         # and ahead in the toes' own
var _soles_as := {}                      # side -> and to under the heel and the ball of the body the clips were made on
var _soles_of := [null, 0.0]             # the morph those are for, and how high the figure stands on its boots


func _sole(side: String) -> Array:
	if not is_same(_soles_of[0], morph) or _soles_of[1] != skeleton.position.y:
		_soles_of = [morph, skeleton.position.y]
		_soles_as = {}
		var rest := KChar.fk(skel, morph["t"])
		for sd: String in ["Left", "Right"]:
			var back := (rest["R"][skeleton.find_bone(sd + "Foot")] as Quaternion).inverse()
			var toes := (rest["R"][skeleton.find_bone(sd + "ToeBase")] as Quaternion).inverse()
			_soles[sd] = _under(rest, sd) + [back * Vector3.RIGHT, back * Vector3.UP, back * Vector3.BACK, toes * Vector3.BACK]
	return _soles[side]


func _sole_as(side: String) -> Array:
	_sole(side)
	if _soles_as.is_empty():
		var rest := KChar.fk(skel, skel["joints"].map(func(j: Dictionary) -> Vector3: return KChar._v(j["t"])))
		for sd: String in ["Left", "Right"]:
			_soles_as[sd] = _under(rest, sd)
	return _soles_as[side]


func _under(rest: Dictionary, side: String) -> Array:
	var f := skeleton.find_bone(side + "Foot")
	var back := (rest["R"][f] as Quaternion).inverse()
	var ball: Vector3 = rest["P"][skeleton.find_bone(side + "ToeBase")] - rest["P"][f]
	var under: float = -skeleton.position.y / size - (rest["P"][f] as Vector3).y
	return [back * Vector3(0.0, under, -KCharTread.HEEL), back * Vector3(ball.x, under, ball.z)]


# how high the lowest of a sole is over the floor, its ankle at `at`, turned by `q` (not `own`: on the body the clips were made on)
func _sole_high(side: String, at: Vector3, q: Quaternion, own := true) -> float:
	var s := _sole(side) if own else _sole_as(side)
	return at.y + minf((q * (s[0] as Vector3)).y, (q * (s[1] as Vector3)).y) + skeleton.position.y / size


# and how it leans to a side
func _sole_lean(side: String, q: Quaternion) -> float:
	return asin(clampf((q * (_sole(side)[2] as Vector3)).y, -1.0, 1.0))


# both as `clip` has them at `t`, on this figure's legs (on a chair, _feet_sat, as on those the clip was made on): how deep it is, and how it
# leans if it is down there
func _sole_in(clip: String, t: float, side: String) -> Vector2:
	if not player.has_animation(clip):
		return Vector2.ZERO
	var a := player.get_animation(clip)
	var own := not _takes_seat(clip)
	var at := _hips_in(clip, t)
	if own:
		var r := KChar._v(skel["joints"][_hips]["t"])
		at = r + (at - r) * hips_scale(clip) + (morph["d"][_hips] as Vector3)
	var laid := 1.0 - smoothstep(LAID_OFF[0], LAID_OFF[1], at.y + skeleton.position.y / size)
	var q := Quaternion()
	for b: String in ["Hips", side + "UpLeg", side + "Leg", side + "Foot"]:
		var bone := skeleton.find_bone(b)
		if bone != _hips:
			at += q * (morph["t"][bone] as Vector3 if own else KChar._v(skel["joints"][bone]["t"]))
		var turns := a.find_track(NodePath("Skeleton3D:" + b), Animation.TYPE_ROTATION_3D)
		q = q * (a.rotation_track_interpolate(turns, t) if turns >= 0 else KChar._q(skel["joints"][bone]["r"]))
	var high := _sole_high(side, at, q, own)
	return Vector2(maxf(0.0, -high), _sole_lean(side, q) * (1.0 if high < LEVEL_OFF[1] else laid))


# and on the way from the clip before to this one
func _sole_way(side: String) -> Vector2:
	var now := _now()
	var long := player.get_animation(_clip).length if player.has_animation(_clip) else 0.0
	if _mix >= 1.0:
		return _sole_in(_clip, now, side)
	if _sole_to.is_empty():
		var end := now + _fade._to_go
		for sd: String in ["Left", "Right"]:
			_sole_to[sd] = _sole_in(_clip, fposmod(end, long) if _clip == looping and long > 0.0 else minf(end, long), sd)
	return (_sole_from[side] as Vector2).lerp(_sole_to[side], _mix)


## the change over at once, for a clip that is looked at frame by frame
func settle() -> void:
	_pose_fade = _fade_s
	_fade_is(null)
	_since = INF                         # (nor anything for the hands to come over from)


# feet that are both under the floor come up with the whole body, for on bent knees alone those would jut out; one alone bends its own
func _on_soles(feet: Array) -> void:
	var up := []
	for i in 2:
		var side: String = ["Left", "Right"][i]
		var way := _sole_way(side)
		var s := _sole(side)
		var q: Quaternion = feet[i][1]
		var by := smoothstep(0.0, 0.5, (q * (s[3] as Vector3)).y) * (1.0 - smoothstep(LEVEL_OFF[0], LEVEL_OFF[1], _sole_high(side, feet[i][0], q)))
		var tilt := Vector2((q * (s[3] as Vector3)).y, (q * (s[2] as Vector3)).y)      # (it turns about its own length)
		var lean := sin(clampf(_sole_lean(side, q), minf(way.y, 0.0), maxf(way.y, 0.0)))
		q = Quaternion((q * (s[4] as Vector3)).normalized(), (asin(clampf(lean / maxf(tilt.length(), 0.01), -1.0, 1.0)) - tilt.angle()) * by) * q
		up.append(maxf(0.0, -way.x - _sole_high(side, feet[i][0], q)))
		feet[i][0] += Vector3(0.0, up[i], 0.0)
		feet[i][1] = q
	skeleton.set_bone_pose_position(_hips, skeleton.get_bone_pose_position(_hips) + Vector3(0.0, minf(up[0], up[1]), 0.0))


# and the legs brought back to the feet, each knee going the way it did; a leg near straight hardly says, and has it from its thigh. Where the
# feet go another way than the clip's (`far`) a leg may swing by more than a quarter turn, from under one who kneels, and its knee goes round with it
func _feet_back(feet: Array, far := false) -> void:
	for i in 2:
		var side: String = ["Left", "Right"][i]
		var thigh := skeleton.find_bone(side + "UpLeg")
		var shin := skeleton.find_bone(side + "Leg")
		var foot := skeleton.find_bone(side + "Foot")
		if feet[i].size() > 3:
			skeleton.set_bone_pose_rotation(skeleton.find_bone(side + "ToeBase"), ((feet[i][1] as Quaternion).inverse() * (feet[i][3] as Quaternion)).normalized())
		var to: Vector3 = feet[i][0]
		var g := _gp(thigh)
		var knee := _gp(shin).origin
		var ankle := _gp(foot).origin
		var out := (knee - g.origin).slide((ankle - g.origin).normalized())
		var own := smoothstep(0.25 * KCharTread.BOWED, KCharTread.BOWED, out.length())
		if own == 1.0 and ankle.distance_squared_to(to) < 1e-7 and absf(_gp(foot).basis.get_rotation_quaternion().dot(feet[i][1])) > 0.999999:
			continue
		var faces := (g.basis.get_rotation_quaternion() * skeleton.get_bone_global_rest(thigh).basis.get_rotation_quaternion().inverse()) * Vector3(0, 0, 1)
		faces = faces.lerp(out.normalized(), own)
		if far:
			faces = Quaternion((ankle - g.origin).normalized(), (to - g.origin).normalized()) * faces
		var turns := KCharTread.bend(g.origin, knee, ankle, to, faces)
		_turn(thigh, turns[0])
		_turn(shin, turns[1])
		skeleton.set_bone_pose_rotation(foot, (_gp(shin).basis.get_rotation_quaternion().inverse() * (feet[i][1] as Quaternion)).normalized())


# the poses in the skeleton's space of `bones`, each the next one's parent, the first a child of the one that has `from`
func _along(from: Transform3D, bones: Array) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for b: int in bones:
		from *= skeleton.get_bone_pose(b)
		out.append(from)
	return out


# and the hands that lie on a leg (KCharTread.LIES_ON) go with it and turn with it, as they would sink into it on a low seat
func _legs_back(feet: Array) -> void:
	if is_nan(seat_h) or _sat.x == 0.0:
		_feet_back(feet)
		return
	var hips := _gp(_hips)
	var legs := []
	var was := []
	for side: String in ["Left", "Right"]:
		legs.append(["UpLeg", "Leg", "Foot"].map(func(b: String) -> int: return skeleton.find_bone(side + b)))
		was.append(_along(hips, legs[-1]))
	_feet_back(feet)
	var went := []                       # [the bone as it was, where it ended, and how it has gone since], of either thigh and shin
	for i in 2:
		var now := _along(hips, legs[i].slice(0, 2))
		for k in 2:
			went.append([was[i][k].origin, was[i][k + 1].origin, now[k] * (was[i][k] as Transform3D).affine_inverse()])
	for side: String in ["Left", "Right"]:
		var bones := [skeleton.find_bone(side + "Hand")]
		for up in 2:
			bones.push_front(skeleton.get_bone_parent(bones[0]))
		var over := _gp(skeleton.get_bone_parent(bones[0]))
		var at := _along(over, bones)
		var palm := at[2] * (skeleton.get_bone_rest(skeleton.find_bone(side + "HandMiddle1")).origin * 0.7)
		var near := INF
		var sum := 0.0
		var by := Vector3.ZERO
		var turn := Quaternion()
		for leg: Array in went:
			var off := palm.distance_to(Geometry3D.get_closest_point_to_segment(palm, leg[0], leg[1]))
			near = minf(near, off)
			var w := pow(maxf(0.0, KCharTread.LIES_ON[1] - off), 2.0)
			if w > 0.0:
				sum += w
				by = by.lerp((leg[2] as Transform3D) * palm - palm, w / sum)
				turn = turn.slerp((leg[2] as Transform3D).basis.get_rotation_quaternion(), w / sum)
		if sum == 0.0:
			continue
		var on := 1.0 - smoothstep(KCharTread.LIES_ON[0], KCharTread.LIES_ON[1], near)
		turn = Quaternion().slerp(turn, on)
		var wrist := palm + by * on - turn * (palm - at[2].origin)
		var turns := KCharTread.bend(at[0].origin, at[1].origin, at[2].origin, wrist, at[1].origin - at[0].origin.lerp(at[2].origin, 0.5))
		var upper: Quaternion = turns[0] * at[0].basis.get_rotation_quaternion()
		var fore: Quaternion = turns[1] * turns[0] * at[1].basis.get_rotation_quaternion()
		skeleton.set_bone_pose_rotation(bones[0], (over.basis.get_rotation_quaternion().inverse() * upper).normalized())
		skeleton.set_bone_pose_rotation(bones[1], (upper.inverse() * fore).normalized())
		skeleton.set_bone_pose_rotation(bones[2], (fore.inverse() * turn * at[2].basis.get_rotation_quaternion()).normalized())


func _face_point(nm: String) -> Array:
	if _head < 0:
		return []
	var r_mods: Array = record.get("mods", []) if record is Dictionary else []
	var lz_faces: Dictionary = all_faces.get("mod_head_lizard", {}) if r_mods.has("mod_head_lizard") else {}
	var o = lz_faces.get(nm) if lz_faces.has(nm) else faces.get(nm)
	if o == null:
		return []
	if not _face_off.has(nm):
		_face_off[nm] = skeleton.get_bone_global_rest(_head).basis.get_rotation_quaternion().inverse() * Vector3(o[0], o[1], o[2])
	var h := _gp(_head)
	# in the head's own size (a child's head_k: the points are the adult's)
	return [h.origin + h.basis.get_rotation_quaternion() * (_face_off[nm] as Vector3) * head_k, (float(o[3]) if o.size() > 3 else 0.0) * head_k]


# twin of bladeClear: a weapon's striking part (props.json blade) swung through the head, the neck or the trunk turns
# the wrist until it passes them, pushing on from the turn kept from the frame before (easing back to the clip's)
const NECK_R := 0.065
const EDGE := 0.035
const RELAX := 0.3
const STOCK_UP := 0.35                  # a gun's stock keeps out of the upper arm from this far down it (the shoulder's pocket above)


func _blade_clear(dt: float) -> void:
	blade_need = []
	stock_need = []
	var neck := skeleton.find_bone("Neck")
	var hips_i := skeleton.find_bone("Hips")
	var sp1 := skeleton.find_bone("Spine1")
	for side in ["R", "L"]:
		var id = held[side]
		var bl = props.get(id, {}).get("blade") if id != null else null
		var st = props.get(id, {}).get("stock") if id != null else null
		if (bl == null and st == null) or not _holders.has(side) or _holders[side].get_child_count() == 0 or _clip == "" or neck < 0:
			_blade_kept.erase(side)
			continue
		var m := _holders[side].get_child(0) as Node3D
		var hand: int = int(skel["hands"][side]["bone"])
		var kept: Quaternion = _blade_kept.get(side, Quaternion())
		if dt > 0.0:
			kept = kept.slerp(Quaternion(), 1.0 - exp(-dt / RELAX))
		var q0 := skeleton.get_bone_pose_rotation(hand)
		skeleton.set_bone_pose_rotation(hand, (q0 * kept).normalized())
		var trunk := []
		for cp in _caps:
			if cp.get("pa") == null and (cp["a"] == hips_i or cp["a"] == sp1):
				trunk.append(cp)
		var arms := []
		if st != null:
			for nm in ["LeftArm", "RightArm"]:
				var ai := skeleton.find_bone(nm)
				for cp in _caps:
					if cp.get("pa") == null and cp["a"] == ai:
						arms.append(cp)
						break
		for k in 3:
			var M := _gp(hand) * _grip_t(side) * m.transform
			# groups of spheres, each against its own segment of the prop: the stock against the upper arms (from STOCK_UP
			# down from the shoulder), the blade against the neck, the skull and the trunk
			var groups := []
			if st != null:
				var sa := M * Vector3(st[0], st[1], st[2])
				var ss := []
				for cp in arms:
					var ea := _gp(cp["a"]).origin
					var eb := _gp(cp["b"]).origin
					for q in 5:
						ss.append([ea.lerp(eb, STOCK_UP + (1.0 - STOCK_UP) * q / 4.0), float(cp["r"]) + float(st[6])])
				groups.append(["stock", sa, M * Vector3(st[3], st[4], st[5]) - sa, ss])
			var fp := _face_point("head") if bl != null else []
			if not fp.is_empty() and float(fp[1]) > 0.0:
				var ba := M * Vector3(0, float(bl[0]), 0)
				var bs := []
				var N := _gp(neck).origin
				for q in 5:
					bs.append([N.lerp(fp[0], q / 4.0), lerpf(NECK_R, float(fp[1]), q / 4.0) + EDGE])
				for cp in trunk:
					var ea := _gp(cp["a"]).origin
					var eb := _gp(cp["b"]).origin
					for q in 5:
						bs.append([ea.lerp(eb, q / 4.0), float(cp["r"]) + EDGE])
				groups.append(["blade", ba, M * Vector3(0, float(bl[1]), 0) - ba, bs])
			var need := 0.0
			var P := Vector3.ZERO
			var E := Vector3.ZERO
			for g in groups:
				var A: Vector3 = g[1]
				var U: Vector3 = g[2]
				var gn := 0.0
				for sph in g[3]:
					var c: Vector3 = sph[0]
					var s := clampf((c - A).dot(U) / maxf(1e-9, U.length_squared()), 0.0, 1.0)
					var w := A + U * s
					var d := w.distance_to(c)
					gn = maxf(gn, float(sph[1]) - d)
					if float(sph[1]) - d > need and d > 1e-6:
						need = float(sph[1]) - d
						P = w
						E = c
				if g[0] == "stock":
					stock_need.append(gn)
				else:
					blade_need.append(gn)
			if need <= 0.0:
				break
			var K := P - _gp(hand).origin
			var X := K.cross(P - E)
			if K.length() < 1e-4 or X.length_squared() < 1e-12:
				break
			_turn(hand, Quaternion(X.normalized(), minf(0.8, need / K.length())))
		_blade_kept[side] = (q0.inverse() * skeleton.get_bone_pose_rotation(hand)).normalized()


# twin of stockArm: the right forearm beside a gun's stock (props.json stock: its segment along the prop's z, the keep-out's
# half thickness, the butt's half width and half height). The elbow swings about the shoulder-to-wrist line (the hand and
# the gun stay) by the least of STK_STEPS that keeps the forearm, from the elbow to STK_TO of the way to the wrist, out of
# the butt's box: of the two ways the one that lowers the elbow, then the way it went while out (never across: from +90 to
# -80 it swept back through the butt), eased, and straight at up to STK_SPEED while the eased one is still in
const STK_STEPS := 9
const STK_TO := 0.6
const STK_SPEED := 10.0
var _stk_a := 0.0
var stock_arm_need := 0.0                # tools: how deep the forearm still is in the butt
var stock_arm_swing := [0.0, 0.0]        # tools: the swing and the one it heads for


func _stock_at(up: int, fore: int, W: Vector3, q0: Quaternion, kx: Vector3, a: float, Mi: Transform3D, st: Array, rf: float, z0: float, z1: float) -> Array:
	skeleton.set_bone_pose_rotation(up, q0)
	if a != 0.0:
		_turn(up, Quaternion(kx, a))
	var E := _gp(fore).origin
	var worst := -INF
	for i in 7:
		var p := Mi * E.lerp(W, STK_TO * i / 6.0)
		var ax := absf(p.x - float(st[0])) - float(st[7])
		var ay := absf(p.y - float(st[1])) - float(st[8])
		var az := maxf(z0 - p.z, p.z - z1)
		var dist := Vector3(maxf(ax, 0.0), maxf(ay, 0.0), maxf(az, 0.0)).length() if (ax > 0.0 or ay > 0.0 or az > 0.0) else maxf(ax, maxf(ay, az))
		worst = maxf(worst, rf - dist)
	return [worst, E.y]


func _stock_arm(dt: float) -> void:
	stock_arm_need = 0.0
	var id = held["R"]
	var st = props.get(id, {}).get("stock") if id != null else null
	if st == null or (st as Array).size() < 9 or not _holders.has("R") or _holders["R"].get_child_count() == 0 or not skel["hands"]["R"].has("arm") or _clip == "":
		_stk_a = 0.0
		return
	var arm: Array = skel["hands"]["R"]["arm"]
	var up := int(arm[0])
	var fore := int(arm[1])
	var hand := int(arm[2])
	var rf := 0.035
	for cp in _caps:
		if cp.get("pa") == null and cp["a"] == fore:
			rf = float(cp["r"])
			break
	var m := _holders["R"].get_child(0) as Node3D
	var M := _gp(int(skel["hands"]["R"]["bone"])) * _grip_t("R") * m.transform
	var Mi := M.affine_inverse()
	rf /= M.basis.get_scale().x
	var z0 := minf(float(st[2]), float(st[5]))
	var z1 := maxf(float(st[2]), float(st[5]))
	var S := _gp(up).origin
	var W := _gp(hand).origin
	var qh := _gp(hand).basis.get_rotation_quaternion()
	var kx := (W - S).normalized()
	var q0 := skeleton.get_bone_pose_rotation(up)
	var side := 1 if _stk_a > 0.05 else (-1 if _stk_a < -0.05 else 0)
	var want = null
	var least := INF
	var best := 0.0
	for k in range(0, 2 * STK_STEPS + 1):
		if want != null:
			break
		var cands := []
		if k == 0:
			cands = [0]
		elif side != 0:
			cands = [side * k * 10] if k <= STK_STEPS else []
		elif k <= STK_STEPS:
			cands = [k * 10, -k * 10]
		else:
			break
		var low_y := INF
		for c in cands:
			var a := deg_to_rad(float(c))
			var r := _stock_at(up, fore, W, q0, kx, a, Mi, st, rf, z0, z1)
			if float(r[0]) <= 0.0 and float(r[1]) < low_y:
				low_y = float(r[1])
				want = a
			elif float(r[0]) > 0.0 and float(r[0]) < least:
				least = float(r[0])
				best = a
	if want == null:
		want = best
	var s0 := _stk_a
	_stk_a = s0 + (float(want) - s0) * (1.0 - exp(-dt / 0.12)) if dt > 0.0 else float(want)
	if dt > 0.0 and float(_stock_at(up, fore, W, q0, kx, _stk_a, Mi, st, rf, z0, z1)[0]) > 0.0:
		_stk_a = s0 + clampf(float(want) - s0, -STK_SPEED * dt, STK_SPEED * dt)
	stock_arm_need = maxf(0.0, float(_stock_at(up, fore, W, q0, kx, _stk_a, Mi, st, rf, z0, z1)[0]))
	stock_arm_swing = [_stk_a, float(want)]
	var par := skeleton.get_bone_parent(hand)
	skeleton.set_bone_pose_rotation(hand, (_gp(par).basis.get_rotation_quaternion().inverse() * qh).normalized())

# twin of offHand: the empty hand keeps out of the other hand's weapon (props.json blade from HILT below it to its tip,
# widened by EDGE): its forearm, hand and two fingers are tested against the blade's segment and the wrist moves out by
# the two-bone solve (the hand keeps its turn), by the depth over how far along the forearm the contact is; the move is
# kept from frame to frame and eases back over RELAX, at most OFF_MAX
const HILT := 0.12
const OFF_MAX := 0.3
const OFF_HAND := 0.03
const OFF_FINGER := 0.012
var _off_kept := {}


func _off_deepest(segs: Array, A: Vector3, B: Vector3) -> Array:
	var worst := 0.0
	var way := Vector3.ZERO
	var wf := 1.0
	for sg in segs:
		var p1 := _gp(int(sg[0])).origin
		var q1 := _gp(int(sg[1])).origin
		var cp := Geometry3D.get_closest_points_between_segments(p1, q1, A, B)
		var d := cp[0].distance_to(cp[1])
		var dep := float(sg[2]) + EDGE - d
		if dep > worst and d > 1e-6:
			worst = dep
			way = (cp[0] - cp[1]) / d
			var L2 := (q1 - p1).length_squared()
			wf = maxf(0.3, (cp[0] - p1).dot(q1 - p1) / L2) if bool(sg[3]) and L2 > 1e-12 else 1.0
	return [worst, way, wf]


func _off_hand(dt: float) -> void:
	off_need = 0.0
	for side in ["R", "L"]:
		var other := "L" if side == "R" else "R"
		var id = held[side]
		var bl = props.get(id, {}).get("blade") if id != null else null
		var hs: Dictionary = skel["hands"].get(other, {}) if skel.has("hands") else {}
		if bl == null or not _holders.has(side) or _holders[side].get_child_count() == 0 or not hs.has("arm") or held[other] != null or (other == "L" and not _support().is_empty()) or _clip == "":
			_off_kept.erase(other)
			continue
		var S := "Left" if other == "L" else "Right"
		var arm: Array = hs["arm"]
		var up := int(arm[0])
		var fore := int(arm[1])
		var hand := int(arm[2])
		var m1 := skeleton.find_bone(S + "HandMiddle1")
		var m3 := skeleton.find_bone(S + "HandMiddle3")
		var i1 := skeleton.find_bone(S + "HandIndex1")
		var i3 := skeleton.find_bone(S + "HandIndex3")
		if m1 < 0 or m3 < 0 or i1 < 0 or i3 < 0:
			continue
		var rf := 0.035
		for cp in _caps:
			if cp.get("pa") == null and cp["a"] == fore:
				rf = float(cp["r"])
				break
		var segs := [[fore, hand, rf, true], [hand, m1, OFF_HAND, false], [m1, m3, OFF_FINGER, false], [i1, i3, OFF_FINGER, false]]
		var m := _holders[side].get_child(0) as Node3D
		var kept: Vector3 = _off_kept.get(other, Vector3.ZERO)
		if dt > 0.0:
			kept *= exp(-dt / RELAX)
		var C := _gp(hand).origin
		var qh := _gp(hand).basis.get_rotation_quaternion()
		var tot := kept
		if tot.length_squared() > 1e-10:
			_reach_arm(up, fore, hand, C + tot, qh)
		var M := _gp(int(skel["hands"][side]["bone"])) * _grip_t(side) * m.transform
		var res := _off_deepest(segs, M * Vector3(0, float(bl[0]) - HILT, 0), M * Vector3(0, float(bl[1]), 0))
		for it in 3:
			if float(res[0]) <= 0.0:
				break
			tot += (res[1] as Vector3) * (float(res[0]) / float(res[2]) + 0.002)
			if tot.length() > OFF_MAX:
				tot = tot.normalized() * OFF_MAX
			_reach_arm(up, fore, hand, C + tot, qh)
			M = _gp(int(skel["hands"][side]["bone"])) * _grip_t(side) * m.transform
			res = _off_deepest(segs, M * Vector3(0, float(bl[0]) - HILT, 0), M * Vector3(0, float(bl[1]), 0))
		off_need = maxf(off_need, float(res[0]))
		_off_kept[other] = tot

# twin of toFace: a clip that brings a hand to the face (clips.json face) has the hand's point moved onto the face's
# point by the arm's two-bone solve, the hand keeping its turn: in the spans face.when (eased), or as near as the clip
# brings it (face.near); face.level caps a bow's arrow pitch (the bow arm lowers)
const NEAR := [0.12, 0.3]


# the weight of spans of clip seconds at t: easing in over e from a span's start and out over e after its end; a span
# from a loop's start or to its end runs on round the loop
func _span_weight(when: Array, e: float, t: float, dur: float) -> float:
	var w := 0.0
	for s in when:
		var a := 1.0 if float(s[0]) <= 0.0 else smoothstep(float(s[0]), float(s[0]) + e, t)
		var b := 1.0 if float(s[1]) >= dur - 1e-3 else 1.0 - smoothstep(float(s[1]), float(s[1]) + e, t)
		w = maxf(w, minf(a, b))
	return w


func _face_weight(fc: Dictionary, t: float, dur: float, d: float) -> float:
	if fc.has("when"):
		return _span_weight(fc["when"], float(fc.get("ease", 0.2)), t, dur)
	var n: Array = fc.get("near", NEAR)
	return smoothstep(0.0, float(n[1]) - float(n[0]), float(n[1]) - d)


# the held prop's own contact (props.json point) in the hand's grip frame: the edge of its rim that meets the lips, its
# spout's tip, its first bite; null for a prop without one
func _own_point(side: String) -> Variant:
	var id: Variant = held.get(side)
	if id == null or props.get(id, {}).get("point") == null:
		return null
	var p: Dictionary = props[id]
	if side[0] == "L" and p.get("point_l") != null:
		var q: Array = p["point_l"]
		return Vector3(q[0], q[1], q[2])
	var pt: Array = p["point"]
	if not _half_round(side, id):
		return Vector3(pt[0], pt[1], pt[2])
	# turned over in the left hand, a bite goes round with its food; a round rim is met at the edge on the face's side again,
	# which is the right hand's mirrored (a horn's or a spout's mouth, beside the handle, has its own point_l)
	return Vector3(pt[0], -float(pt[1]), -float(pt[2]) if _is_food(p) else float(pt[2]))


func _to_face() -> void:
	face_w = 0.0
	var fc = _clip_info().get("face")
	if fc == null or not skel.has("hands") or not skel["hands"].has(fc["hand"]):
		return
	var h: Dictionary = skel["hands"][fc["hand"]]
	if not h.has("arm"):
		return
	# a sip or a bite takes the held prop's own contact to the lips themselves; a prop without one has the clip's point (the
	# middle of a plain cup or a bite) at the clip's place (sip: a cup's radius off the lips)
	var own: Variant = _own_point(String(fc["hand"])) if String(fc["at"]) in ["sip", "mouth"] else null
	var fp := _face_point("mouth" if own != null else String(fc["at"]))
	if fp.is_empty():
		return
	var local := Vector3.ZERO
	if own != null:
		local = own
	else:
		var pt: Array = fc.get("point", [0, 0, 0])
		var flip_l := String(fc["hand"]) == "L" and held.get("L") != null and props.get(held["L"], {}).get("upright") != null and float(props[held["L"]]["upright"][1]) != 0.0
		local = Vector3(pt[0], -float(pt[1]) if flip_l else float(pt[1]), pt[2])
	var P := (_gp(int(h["bone"])) * _grip_t(fc["hand"])) * local
	var T: Vector3 = fp[0]
	var w := _face_weight(fc, player.current_animation_position, player.current_animation_length, P.distance_to(T))
	face_w = w
	if auto_edible:
		_update_auto_edible(String(fc["hand"]), w)
	if w <= 0.0:
		return
	var arm: Array = h["arm"]
	var hand := int(arm[2])
	var ht := _gp(hand)
	# a bow's string hand: the elbow back along the arrow and out, level with the line, not up, by the face's weight
	var bw := 0.0
	var bpole := Vector3.ZERO
	if fc["hand"] == "R" and held["L"] != null and props.get(held["L"], {}).has("string") and _holders.has("L"):
		bpole = ht.origin - (_gp(int(skel["hands"]["L"]["bone"])) * _grip_t("L")).origin
		bpole.y = 0.0
		if bpole.length_squared() > 1e-8:
			bpole = bpole.normalized()
			bw = w
	_reach_arm(int(arm[0]), int(arm[1]), hand, ht.origin + (T - P) * w, ht.basis.get_rotation_quaternion(), bpole, bw)
	if fc.get("level") != null and fc["hand"] == "R" and held["L"] != null and _holders.has("L"):
		_level(float(fc["level"]) + (1.0 - w) * 90.0)


# the bow arm lowers (about its shoulder) until the arrow, string hand to bow hand, points up no more than deg
func _level(deg: float) -> void:
	var arm = skel["hands"]["L"].get("arm")
	if arm == null:
		return
	var up := int(arm[0])
	for k in 2:
		var A := (_gp(int(skel["hands"]["R"]["bone"])) * _grip_t("R")).origin
		var B := (_gp(int(skel["hands"]["L"]["bone"])) * _grip_t("L")).origin
		var U := B - A
		var ln := U.length()
		var pitch := asin(clampf(U.y / maxf(ln, 1e-6), -1.0, 1.0))
		var over := pitch - deg_to_rad(deg)
		if over <= 1e-3:
			return
		var K := B - _gp(up).origin
		var X := K.cross(Vector3(0, -1, 0))
		if X.length_squared() < 1e-10:
			return
		var drop := ln * (sin(pitch) - sin(pitch - over))
		var lever := maxf(0.1, Vector2(K.x, K.z).length())
		_turn(up, Quaternion(X.normalized(), minf(0.6, drop / lever)))


# twin of carry: a prop with props.json carry (a bowl) is held in front of the belly: the wrist goes to carry (metres
# from the lower spine joint in the skeleton's frame, mirrored for the left hand) by the arm's two-bone solve, the
# collarbone first brought down to at most CARRY_SHRUG above its rest elevation (Eat hiked the bowl's shoulder)
const CARRY_SHRUG := 5.0 * PI / 180.0
var _clav_rest := {}
var _clav_m = null


func _clav_down(arm: Array) -> void:
	var cl := skeleton.get_bone_parent(int(arm[0]))
	if cl < 0 or not skeleton.get_bone_name(cl).ends_with("Shoulder"):
		return
	if not is_same(_clav_m, morph) or not _clav_rest.has(cl):
		if not is_same(_clav_m, morph):
			_clav_rest = {}
			_clav_m = morph
		var P: Array = KChar.fk(skel, morph["t"])["P"]
		_clav_rest[cl] = asin(clampf(((P[int(arm[0])] as Vector3) - (P[cl] as Vector3)).normalized().y, -1.0, 1.0))
	var d := (_gp(int(arm[0])).origin - _gp(cl).origin).normalized()
	var over := asin(clampf(d.y, -1.0, 1.0)) - float(_clav_rest[cl]) - CARRY_SHRUG
	if over <= 0.0:
		return
	var K := Vector3.UP.cross(d)
	if K.length_squared() < 1e-10:
		return
	_turn(cl, Quaternion(K.normalized(), over))


func _carry() -> void:
	var spine := skeleton.find_bone("Spine")
	if spine < 0:
		return
	for side in ["R", "L"]:
		var id = held[side]
		var c = props.get(id, {}).get("carry") if id != null else null
		if c == null or not skel["hands"].has(side) or not skel["hands"][side].has("arm"):
			continue
		var arm: Array = skel["hands"][side]["arm"]
		var hand := int(arm[2])
		_clav_down(arm)
		var target := _gp(spine).origin + Vector3((1.0 if side == "R" else -1.0) * float(c[0]), float(c[1]), float(c[2]))
		_reach_arm(int(arm[0]), int(arm[1]), hand, target, _gp(hand).basis.get_rotation_quaternion())


# hands laid on something in the world (a load carried between two, the end of a chest): `hands_on` gives a hand a point
# in WORLD space for its wrist, and the arm reaches it over the clip's pose (the two-bone solve, the hand keeping the
# clip's turn), eased in and out over HANDS_EASE s. Empty, the default, does nothing: only what moves a load sets it
# (krator/party). `hands_short` is how far each wrist fell short of its point, metres.
const HANDS_EASE := 0.3
var hands_on := {}                       # "R" / "L" -> Vector3 (world)
var hands_short := {"R": 0.0, "L": 0.0}
var _hands_w := {"R": 0.0, "L": 0.0}
var _hands_at := {}
var _hands_bow := Quaternion()           # how far the trunk has come round to them (_hands_lean),
var _hands_spare := 0.0                  # and what the arms have had to spare since, at the least


## the trunk turned about the vertical by `rad` (positive: the left shoulder forward), over the clip's pose, spread over
## the spine's joints, and the neck turned back as far so the head keeps its way: a host's, before it lays a prop on her
## (aim_hold: the shoulder launcher's bladed stance, so the left hand reaches the forend)
func turn_trunk(rad: float) -> void:
	if not skeleton.is_inside_tree():
		return
	var up := (skeleton.global_transform.affine_inverse().basis * Vector3.UP).normalized()
	var bs: Array[int] = []
	for nm: String in ["Spine", "Spine1", "Spine2"]:
		var b := skeleton.find_bone(nm)
		if b >= 0:
			bs.append(b)
	if bs.is_empty():
		return
	for b in bs:
		_turn(b, Quaternion(up, -rad / float(bs.size())))
	var nk := skeleton.find_bone("Neck")
	if nk >= 0:
		_turn(nk, Quaternion(up, rad))


## the right hand's held prop laid at `xf` (world: where its grip frame is to be, the frame props are modelled in), over
## the clip's pose: the right arm reaches it, its elbow toward `pole` (a world direction) if one is given, the hand turned
## so the prop lies so; then the left hand takes the prop's support again (_two_hands, at once). A host calls it after
## the figure's frame, each frame it wants the prop so (krator/destruct: the shoulder launcher, its pad on the shoulder).
## `pole_l` (a world direction, optional): the left elbow swung that way about its shoulder-to-wrist line after, the hand
## kept where it holds (an elbow dropped so the forearm comes up under a prop held high, clear of the chin).
## `support_at` (0..1, optional): where along the prop's support the left hand holds (0 its first point, 1 its second),
## slid there after _two_hands; below 0, where _two_hands put it. With either, it is turned round that to suit the arm (_roll).
## Returns how far the right wrist fell short, metres (INF with nothing to pose)
func aim_hold(xf: Transform3D, pole := Vector3.ZERO, pole_l := Vector3.ZERO, support_at := -1.0) -> float:
	if not skel.has("hands") or not skel["hands"].has("R") or not skel["hands"]["R"].has("arm") or not skeleton.is_inside_tree():
		return INF
	var arm: Array = skel["hands"]["R"]["arm"]
	var hand := int(arm[2])
	var to_skel := skeleton.global_transform.affine_inverse()
	var gt := _grip_t("R")
	# the holder is skeleton * hand * grip: the hand turned so, its origin back from the grip's by the grip's offset
	var q := ((to_skel.basis * xf.basis).orthonormalized() * gt.basis.inverse()).get_rotation_quaternion()
	var w := to_skel * xf.origin - Basis(q) * gt.origin
	var pl := (to_skel.basis * pole).normalized() if pole != Vector3.ZERO else Vector3.ZERO
	_reach_arm(int(arm[0]), int(arm[1]), hand, w, q, pl, 1.0 if pl != Vector3.ZERO else 0.0)
	_untwist(int(arm[1]), hand, q)
	var short := _gp(hand).origin.distance_to(w) * size
	# (laid over the figure's own hold: its next step goes on from that, not from this)
	var own := [_hold2, _two_way, _eased, _going, _brings, _clear, _both, _jaw_clear, _hands_low]
	_eased = {}
	_going = {}
	_laid = true
	_two_hands(-1.0)
	_laid = false
	_hold2 = own[0]
	_two_way = own[1]
	_eased = own[2]
	_going = own[3]
	_brings = own[4]
	_clear = own[5]
	_both = own[6]
	_jaw_clear = own[7]
	_hands_low = own[8]
	if (pole_l != Vector3.ZERO or support_at >= 0.0) and skel["hands"].has("L") and skel["hands"]["L"].has("arm"):
		var al: Array = skel["hands"]["L"]["arm"]
		var hl := int(al[2])
		var gl := _grip_t("L")
		var on := _gp(hl) * gl
		var sp := _support()
		if support_at >= 0.0 and sp.size() == 6:
			var rt := _gp(hand) * gt
			on.origin = (rt * Vector3(sp[0], sp[1], sp[2])).lerp(rt * Vector3(sp[3], sp[4], sp[5]), clampf(support_at, 0.0, 1.0))
		var pl_l := (to_skel.basis * pole_l).normalized() if pole_l != Vector3.ZERO else Vector3.ZERO
		var S := _gp(int(al[0])).origin
		var el := _gp(int(al[1])).origin
		var Y := on.basis.y.normalized()
		var Z := _roll(Y, on.origin, gl, S, el.distance_to(S), _gp(hl).origin.distance_to(el), pl_l if pl_l != Vector3.ZERO else el - S)
		on = Transform3D(Basis(Y.cross(Z), Y, Z), on.origin) * gl.affine_inverse()
		var ql := on.basis.get_rotation_quaternion()
		_reach_arm(int(al[0]), int(al[1]), hl, on.origin, ql, pl_l, 1.0 if pl_l != Vector3.ZERO else 0.0)
		# (its forearm first as at rest on the upper arm: it has a share of the twist from each hold so far, and flipped with any of them.
		# The palm is up under a thing held so: a hand past half way round is so that way round still)
		var rest := skeleton.get_bone_rest(int(al[1])).basis.get_rotation_quaternion()
		var along := skeleton.get_bone_rest(hl).origin.normalized()
		skeleton.set_bone_pose_rotation(int(al[1]), Quaternion(rest * along, skeleton.get_bone_pose_rotation(int(al[1])) * along) * rest)
		_untwist(int(al[1]), hl, ql, 1.0, NAN, -PI / 4.0)
	return short


# where the elbow of an arm on a load goes, from the line between its shoulder and its wrist: out, down and back, as a hanging arm's does.
# (Left on the side it has in the clip, whose arms are held out before her, it bent forward over a load behind her, her upper arm
# wrung half round, and her sleeve stood up beside her ear)
const HANDS_ELBOW := Vector3(0.6, -0.5, -1.0)
const HANG_BACK := 0.14                  # how far over where her wrists hang she holds a load behind her, on legs of the body's plain length
var _behind := [null, 0.0]


## how high over the ground she holds a load that is behind her, metres: as low as her arms, near straight, reach back to it (INF for a
## body whose hands are not laid on loads)
func holds_behind() -> float:
	if not is_same(_behind[0], morph):
		var arm: Array = skel.get("hands", {}).get("L", {}).get("arm", [])
		if arm.is_empty():
			return INF
		var t: Array = morph["t"]
		var shoulder: Vector3 = KChar.fk(skel, t)["P"][int(arm[0])]
		var hang := shoulder.y - (t[int(arm[1])] as Vector3).length() - (t[int(arm[2])] as Vector3).length()
		_behind = [morph, (hang + HANG_BACK * legs_k) * size + skeleton.position.y]
	return _behind[1]


func _hands_on(dt: float) -> void:
	if hands_on.is_empty() and float(_hands_w["R"]) <= 0.0 and float(_hands_w["L"]) <= 0.0:
		return
	if not skel.has("hands"):
		return
	var to_skel := (skeleton.global_transform if skeleton.is_inside_tree() else transform * skeleton.transform).affine_inverse()
	for side0 in ["R", "L"]:
		if not skel["hands"].has(side0) or not skel["hands"][side0].has("arm"):
			continue
		var want: bool = hands_on.has(side0)
		_hands_w[side0] = move_toward(float(_hands_w[side0]), 1.0 if want else 0.0, dt / HANDS_EASE)
		if want:
			_hands_at[side0] = hands_on[side0]
	_hands_lean(to_skel, dt)
	for side in ["R", "L"]:
		if not skel["hands"].has(side) or not skel["hands"][side].has("arm"):
			continue
		var w := float(_hands_w[side])
		if w <= 0.0 or not _hands_at.has(side):
			hands_short[side] = 0.0
			continue
		var arm: Array = skel["hands"][side]["arm"]
		var hand := int(arm[2])
		var target: Vector3 = to_skel * (_hands_at[side] as Vector3)
		var from := _gp(hand).origin
		var there := smoothstep(0.0, 1.0, w)
		var elbow := HANDS_ELBOW * Vector3(1.0 if side == "L" else -1.0, 1.0, 1.0)
		var own := skeleton.get_bone_pose_rotation(hand)
		_reach_arm(int(arm[0]), int(arm[1]), hand, from.lerp(target, there), _gp(hand).basis.get_rotation_quaternion(), elbow, there)
		# (a hand on a load before her points ahead, as in the clip; one that reaches behind her goes on from the forearm)
		var behind := there * smoothstep(0.05, 0.15, _gp(int(arm[0])).origin.z - target.z)
		if behind > 0.0:
			skeleton.set_bone_pose_rotation(hand, skeleton.get_bone_pose_rotation(hand).slerp(own, behind))
		hands_short[side] = _gp(hand).origin.distance_to(target) * size if w >= 1.0 else 0.0


## the trunk comes round to the hands: where a hold is farther from its shoulder than the arm is long (a clip that walks
## leaning back, its shoulders up, with the hold at the hips), the lowest joint of the spine turns, as little as will do for
## both hands at once (a load they both hold bends it over that, not to the one side and then to the other), until the arms
## reach with a little bend left in the elbow, or by HANDS_LEAN_MAX at most. Nothing where both arms reach as the clip has them.
const HANDS_LEAN_MAX := 0.7
const HANDS_REACH := 0.985
const HANDS_BOW := 4.0                   # how fast she bows, and how fast she comes up once her hands are her own, radians a second
const HANDS_RISE := 160.0                # and with a load, times the square of the metres the arms have had to spare: soon after
                                         # it is up, and hardly at all in the time of one step
const HANDS_FORGET := 0.06               # how fast it is forgotten that they had less to spare, metres a second


func _hands_lean(to_skel: Transform3D, dt: float) -> void:
	var sp := skeleton.find_bone("Spine")
	if sp < 0:
		return
	_turn(sp, _hands_bow)
	var left := HANDS_BOW * dt
	for it in range(6):
		var P := _gp(sp).origin
		var short: Array[float] = []             # how far each arm falls short of its hold (below 0: what it has to spare),
		var by: Array[Vector3] = []              # and how much nearer its hold a turn about each axis brings its shoulder
		for side in ["R", "L"]:
			if not hands_on.has(side) or not skel["hands"].has(side) or not skel["hands"][side].has("arm"):
				continue
			var arm: Array = skel["hands"][side]["arm"]
			var S := _gp(int(arm[0])).origin
			var E := _gp(int(arm[1])).origin
			var reach := (S.distance_to(E) + E.distance_to(_gp(int(arm[2])).origin)) * HANDS_REACH
			var target: Vector3 = to_skel * (hands_on[side] as Vector3)
			short.append(S.distance_to(target) - reach)
			by.append((S - P).cross((target - S).normalized()))
		var bowed := _hands_bow.get_angle()
		if it == 0:
			_hands_spare = 0.0 if short.is_empty() else clampf(-float(short.max()), 0.0, _hands_spare + HANDS_FORGET * dt)
		if short.is_empty() or short.max() <= 0.0:
			if it == 0 and bowed > 0.0:
				var up := HANDS_BOW if short.is_empty() else HANDS_RISE * _hands_spare * _hands_spare
				_hands_bow = _hands_bow.slerp(Quaternion(), minf(1.0, up * dt / bowed))
			break
		var turn := _least_turn(short, by)
		var ang := minf(turn.length(), minf(left, HANDS_LEAN_MAX - bowed))
		if ang <= 1e-4:
			break
		var q := Quaternion(turn.normalized(), ang)
		_turn(sp, q)
		_hands_bow = (q * _hands_bow).normalized()
		left -= ang


## the smallest turn (its axis, as long as its angle) that brings every shoulder nearer its hold by at least what it is
## short of it: by the one arm's need if that does for the other too, or by both together
static func _least_turn(short: Array[float], by: Array[Vector3]) -> Vector3:
	for i in short.size():
		var g := by[i].length_squared()
		if short[i] <= 0.0 or g < 4e-4:          # (a shoulder right over its hold: no turn brings it nearer)
			continue
		var turn := by[i] * (short[i] / g)
		if short.size() < 2 or by[1 - i].length_squared() < 4e-4 or by[1 - i].dot(turn) >= short[1 - i]:
			return turn
	if short.size() < 2:
		return Vector3.ZERO
	var a := by[0].length_squared()
	var b := by[0].dot(by[1])
	var c := by[1].length_squared()
	var det := a * c - b * b
	if det < 1e-3 * a * c or a < 4e-4 or c < 4e-4:
		return Vector3.ZERO                       # (the one's gain is the other's loss)
	return by[0] * ((short[0] * c - short[1] * b) / det) + by[1] * ((short[1] * a - short[0] * b) / det)


# ---- the eyes left clear ----
# A worn head piece (a keffiyeh's front, a litham, a hood's edge) whose cloth hangs in front of the eyes covers them, as
# the Dasri drover's does: with eye_window on, its triangles just in front of either eye (the eyes from the skeleton's
# faces record, the figure facing +Z at rest) are left out, as a veil leaves an eye slit. Only the triangle list
# changes: the vertices, their blend shapes and skin stay, so the piece still morphs. Each piece is cut once (cached).
const EYE_HALF_W := 0.024
const EYE_DOWN := 0.015
const EYE_UP := 0.017
const EYE_BEHIND := 0.006
const EYE_AHEAD := 0.07
static var _eyes_cut := {}               # piece mesh instance id -> its mesh with the window cut, or null (nothing in front)


func _clear_eyes() -> void:
	if not eye_window or _head < 0:
		return
	var e: Array = faces.get("eyes", [])
	if e.size() < 2:
		return
	var h0 := skeleton.get_bone_global_rest(_head).origin
	var eyes: Array = [h0 + Vector3(float(e[0][0]), float(e[0][1]), float(e[0][2])), h0 + Vector3(float(e[1][0]), float(e[1][1]), float(e[1][2]))]
	for id in _live:
		var mi := _live[id] as MeshInstance3D
		if mi == null or not mi.visible or not mi.has_meta("part") or not (mi.mesh is ArrayMesh):
			continue
		var part: Dictionary = mi.get_meta("part")
		if String(part.get("slot", "")) != "head" or String(part.get("role", "")) != "armour":
			continue
		if _eyewear(String(part.get("key", ""))):
			continue
		if mi.has_meta("eyes_cut"):
			continue
		var key := "%s|%s|%d" % [body, String(id), int(crowd_lite)]
		if not _eyes_cut.has(key):
			_eyes_cut[key] = _cut_eye_window(mi.mesh as ArrayMesh, eyes)
		var cut = _eyes_cut[key]
		if cut != null:
			mi.mesh = cut
		mi.set_meta("eyes_cut", true)


# a head piece made to sit before the eyes (the Bus Wizard's amber glasses, a smith's goggles) is not cut: the window
# would cut its lenses and rims away. By the piece's name, or a kit item's eye_window: false
const EYEWEAR := ["glass", "goggle", "lens", "spectac", "monocl"]
static var _eyewear_items := {}


func _eyewear(key: String) -> bool:
	var nm := key.get_file().to_lower()
	for w: String in EYEWEAR:
		if nm.contains(w):
			return true
	if _eyewear_items.is_empty():
		for it_v: Variant in kit.get("items", []):
			var it: Dictionary = it_v
			if it.get("eye_window", true) == false:
				_eyewear_items[String(it.get("glb", "")).get_file().get_basename()] = true
		_eyewear_items[""] = false
	return _eyewear_items.has(nm)


static func _in_eye_window(c: Vector3, eyes: Array) -> bool:
	for ev: Vector3 in eyes:
		var d := c - ev
		if absf(d.x) < EYE_HALF_W and d.y > -EYE_DOWN and d.y < EYE_UP and d.z > -EYE_BEHIND and d.z < EYE_AHEAD:
			return true
	return false


static func _cut_eye_window(mesh: ArrayMesh, eyes: Array) -> Variant:
	var cut_any := false
	var surfaces: Array = []
	for si in mesh.get_surface_count():
		var arr: Array = mesh.surface_get_arrays(si)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if ix.is_empty():
			ix.resize(vs.size())
			for k in vs.size():
				ix[k] = k
		var keep := PackedInt32Array()
		for t in range(0, ix.size() - 2, 3):
			var c := (vs[ix[t]] + vs[ix[t + 1]] + vs[ix[t + 2]]) / 3.0
			if _in_eye_window(c, eyes):
				cut_any = true
				continue
			keep.append(ix[t])
			keep.append(ix[t + 1])
			keep.append(ix[t + 2])
		arr[Mesh.ARRAY_INDEX] = keep
		surfaces.append(arr)
	if not cut_any:
		return null
	var out := ArrayMesh.new()
	out.blend_shape_mode = mesh.blend_shape_mode
	for b in mesh.get_blend_shape_count():
		out.add_blend_shape(mesh.get_blend_shape_name(b))
	for si2 in surfaces.size():
		out.add_surface_from_arrays(mesh.surface_get_primitive_type(si2), surfaces[si2], mesh.surface_get_blend_shape_arrays(si2), {}, mesh.surface_get_format(si2))
		out.surface_set_material(si2, mesh.surface_get_material(si2))
		out.surface_set_name(si2, mesh.surface_get_name(si2))
	out.custom_aabb = mesh.custom_aabb
	return out


# twin of standUp: a prop with props.json upright (a cup's mouth, a bowl's opening) turns the wrist so that axis points
# up, as far as the hand is not at the face (_to_face's weight); first a carried prop's arm (_carry)
func _stand_up() -> void:
	_carry()
	var ci := _clip_info()
	var fc = ci.get("face")
	var no_up = ci.get("no_upright")
	for side in ["R", "L"]:
		if no_up is Array and side in (no_up as Array):
			continue
		var id = held[side]
		var up = props.get(id, {}).get("upright") if id != null else null
		if up == null or not _holders.has(side):
			continue
		var w := 1.0 - (face_w if fc != null and fc["hand"] == side else 0.0)
		if w <= 0.0:
			continue
		var gq := (_gp(int(skel["hands"][side]["bone"])) * _grip_t(side)).basis.get_rotation_quaternion()
		var q := Quaternion(gq * Vector3(up[0], -float(up[1]) if side == "L" else float(up[1]), up[2]).normalized(), Vector3.UP)
		if w < 1.0:
			q = Quaternion().slerp(q, w)
		_turn(int(skel["hands"][side]["bone"]), q)


# twin of hang: a prop with props.json hang hangs from its bail (the grip's +Y): the forearm turns about its own length
# (at most HANG_TURN) to lay the bail level, the wrist bends (at most HANG_WRIST) for the rest, and the prop swings about
# the bail only; one with hang_clear (its body's
# radius and span along the hang axis) is kept HANG_CLEAR out of the legs by turning the arm at the shoulder so its
# deepest point goes the way out (the points inside, off their legs, weighted by depth; never in toward the other leg)
const HANG_TURN := 1.6
const HANG_RATE := 6.0                   # rad/s: the most the frame's forearm turn changes (a change of side is a turn, not a snap)
const HANG_RELAX := 0.3                  # s: the legs' push eases back to none over this
const HANG_WRIST := 0.5
const HANG_CLEAR := 0.045
const HANG_OUT := 0.6
const HANG_LEGS := ["LeftUpLeg", "LeftLeg", "RightUpLeg", "RightLeg"]
var hang_need := 0.0                     # how deep a hanging prop's body is still in the legs (tools, tests)
var _hang_w := Vector3.ZERO              # the deepest point
var _hang_n := Vector3.ZERO              # the way out: each point inside, off its leg, weighted by its depth


func _eval_hang_aim(keys: Array, u: float) -> Array:
	if keys.is_empty():
		return []
	if u <= float(keys[0][0]):
		return keys[0]
	var last: Array = keys[keys.size() - 1]
	if u >= float(last[0]):
		return last
	for i in keys.size() - 1:
		var a: Array = keys[i]
		var b: Array = keys[i + 1]
		if u <= float(b[0]):
			var s := clampf((u - float(a[0])) / maxf(1e-6, float(b[0]) - float(a[0])), 0.0, 1.0)
			var sm := s * s * (3.0 - 2.0 * s)
			var fa := float(a[4]) if a.size() > 4 else 1.0
			var fb := float(b[4]) if b.size() > 4 else 1.0
			return [u, float(a[1]) + (float(b[1]) - float(a[1])) * sm, float(a[2]) + (float(b[2]) - float(a[2])) * sm,
				float(a[3]) + (float(b[3]) - float(a[3])) * sm, fa + (fb - fa) * sm]
	return last


func _hang_turn(side: String, h: Dictionary, first: bool) -> void:
	var hs: Dictionary = skel["hands"][side]
	var pv := h["pivot"] as Node3D
	var ax: Vector3 = h["axis"]
	var ci := _clip_info()
	var aim_keys = ci.get("hang_aim")
	if aim_keys is Array and not (aim_keys as Array).is_empty() and _in_clip() and player.current_animation_length > 1e-4:
		var dur := player.current_animation_length
		var pos := player.current_animation_position
		var u := clampf(fmod(pos, dur) / dur, 0.0, 1.0)
		if not bool(ci.get("loop", false)) and pos >= dur - 1e-4:
			u = 1.0
		var ak := _eval_hang_aim(aim_keys, u)
		var fl := float(ak[4]) if ak.size() > 4 else 1.0
		var aim_dir := Vector3(float(ak[1]), float(ak[2]), float(ak[3])).normalized()
		var D_aim := ((_gp(int(hs["bone"])) * _grip_t(side)).basis.get_rotation_quaternion().inverse() * aim_dir).normalized()
		pv.quaternion = Quaternion(ax, D_aim)
		pv.scale = Vector3(1.0 + (fl - 1.0) * (1.0 - absf(ax.x)), 1.0 + (fl - 1.0) * (1.0 - absf(ax.y)), 1.0 + (fl - 1.0) * (1.0 - absf(ax.z)))
		h["tot"] = 0.0
		return
	pv.scale = Vector3.ONE
	if hs.has("arm"):
		var arm: Array = hs["arm"]
		var fore := int(arm[1])
		var F := (_gp(int(arm[2])).origin - _gp(fore).origin).normalized()
		var Y := (_gp(int(hs["bone"])) * _grip_t(side)).basis.get_rotation_quaternion() * Vector3.UP
		# the bail turned about the forearm by phi has height a + b cos(phi) + c sin(phi): of the two phi that zero it, the
		# one (taken round from ref) that brings the frame's whole turn nearer the last frame's, within the cap and HANG_RATE
		# of it (chosen afresh the hand flipped half a turn in a frame: Water plants)
		var a := Y.dot(F) * F.y
		var yp := Y - F * Y.dot(F)
		var b := yp.y
		var c := F.cross(yp).y
		var R := Vector2(b, c).length()
		if R > 1e-6:
			var dl := atan2(c, b)
			var ac := acos(clampf(-a / R, -1.0, 1.0))
			var p1 := atan2(sin(dl + ac), cos(dl + ac))
			var p2 := atan2(sin(dl - ac), cos(dl - ac))
			if first:
				h["tot"] = 0.0
			var tot := float(h.get("tot", 0.0))
			var ref := float(h.get("last", 0.0)) - tot
			var q1 := ref + atan2(sin(p1 - ref), cos(p1 - ref))
			var q2 := ref + atan2(sin(p2 - ref), cos(p2 - ref))
			var lo := -HANG_TURN
			var hi := HANG_TURN
			if h.has("last") and float(h.get("dt", 0.0)) > 0.0:
				lo = maxf(lo, float(h["last"]) - HANG_RATE * float(h["dt"]))
				hi = minf(hi, float(h["last"]) + HANG_RATE * float(h["dt"]))
			var phi := clampf(q1 if absf(q1 - ref) < absf(q2 - ref) else q2, lo - tot, hi - tot)
			h["tot"] = tot + phi
			if absf(phi) > 1e-5:
				_turn(fore, Quaternion(F, phi))
		# what the forearm cannot level (the handle partly along it) the wrist bends out, at most HANG_WRIST
		var Y2 := (_gp(int(hs["bone"])) * _grip_t(side)).basis.get_rotation_quaternion() * Vector3.UP
		var Yh := Vector3(Y2.x, 0.0, Y2.z)
		if Yh.length_squared() > 1e-8 and absf(Y2.y) > 1e-4:
			var ka := Y2.cross(Yh.normalized())
			if ka.length_squared() > 1e-10:
				_turn(int(arm[2]), Quaternion(ka.normalized(), minf(HANG_WRIST, asin(minf(1.0, absf(Y2.y))))))
	var D :=(_gp(int(hs["bone"])) * _grip_t(side)).basis.get_rotation_quaternion().inverse() * Vector3(0, -1, 0)
	pv.quaternion = Quaternion(Vector3.UP, atan2(D.x, D.z) - atan2(ax.x, ax.z))


func _hang_depth(side: String, h: Dictionary) -> float:
	var c: Array = h["clear"]
	var ax: Vector3 = h["axis"]
	var G: Transform3D = (_gp(int(skel["hands"][side]["bone"])) * _grip_t(side)) * (h["pivot"] as Node3D).transform
	var worst := 0.0
	_hang_n = Vector3.ZERO
	for cp in _caps:
		if cp.get("pa") != null or not (skeleton.get_bone_name(int(cp["a"])) in HANG_LEGS):
			continue
		var A := _gp(int(cp["a"])).origin
		var Sg := _gp(int(cp["b"])).origin - A
		for z in 3:
			for k in 12:
				var ang := k * PI / 6.0
				var zz := float(c[1]) + (float(c[2]) - float(c[1])) * z / 2.0
				var rr := float(c[0]) * (1.0 - 0.15 * z / 2.0)
				var T := G * ((h["e1"] as Vector3) * (rr * cos(ang)) + (h["e2"] as Vector3) * (rr * sin(ang)) + ax * zz)
				var t := clampf((T - A).dot(Sg) / maxf(1e-9, Sg.length_squared()), 0.0, 1.0)
				var r := float(cp["ra"]) + (float(cp["rb"]) - float(cp["ra"])) * t + HANG_CLEAR
				var dist := T.distance_to(A + Sg * t)
				var d := r - dist
				if d > 0.0 and dist > 1e-6:
					_hang_n += (T - (A + Sg * t)) * (d / dist)
				if d > worst:
					worst = d
					_hang_w = T
	return worst


func _hang(dt: float) -> void:
	hang_need = 0.0
	for side in _hangs:
		var h: Dictionary = _hangs[side]
		h["dt"] = maxf(dt, 0.0)
		var hs: Dictionary = skel["hands"][side]
		var legs: bool = h.get("clear") != null and hs.has("arm") and _clip != "" and skeleton.find_bone("LeftUpLeg") >= 0
		var up := int(hs["arm"][0]) if hs.has("arm") else -1
		# the legs' push starts from the frame before's, easing back to none over HANG_RELAX of the clip's time
		if legs:
			h["q0"] = skeleton.get_bone_pose_rotation(up)
			if h.has("push"):
				if h["dt"] > 0.0:
					h["push"] = (h["push"] as Quaternion).slerp(Quaternion(), 1.0 - exp(-float(h["dt"]) / HANG_RELAX))
				skeleton.set_bone_pose_rotation(up, (h["q0"] as Quaternion) * (h["push"] as Quaternion))
		_hang_turn(side, h, true)
		if not legs:
			h["last"] = h.get("tot", 0.0)
			continue
		var sd := _gp(skeleton.find_bone("LeftUpLeg")).origin - _gp(skeleton.find_bone("RightUpLeg")).origin
		sd.y = 0.0
		sd = (sd if side[0] == "L" else -sd).normalized()      # out to the hand's own side
		var need := 0.0
		for k in 7:
			need = _hang_depth(side, h)
			if need <= 0.0 and k == 0:
				h.erase("keep")
			if need <= 0.0 or k == 6:
				break
			var out := _hang_n
			if out.dot(sd) < 0.0:                                  # never in toward the other leg
				out -= sd * out.dot(sd)
			if out.length_squared() < 1e-10:
				out = sd
			out = out.normalized()
			# and never back the way it went: the way kept from the round, or the frame, before
			if h.has("keep") and out.dot(h["keep"]) < 0.0:
				out = h["keep"]
			h["keep"] = out
			var F := (_hang_w - _gp(up).origin).cross(out)
			var lever := F.length()
			if lever < 0.05:
				break
			_turn(up, Quaternion(F / lever, minf(HANG_OUT, 1.2 * need / lever)))
			_hang_turn(side, h, false)
		hang_need = maxf(hang_need, need)
		h["last"] = h.get("tot", 0.0)
		h["push"] = ((h["q0"] as Quaternion).inverse() * skeleton.get_bone_pose_rotation(up)).normalized()


var tassel_body := true                  # a weapon's tassel is kept out of the body's capsules (off: the shaft only, as before)
const TASSEL_PAD := 0.02                 # the tassel's own thickness and what the limb wears


## how deep p is inside the capsule a-b of radius r (<= 0 outside), and p moved out of it
static func _tassel_depth(p: Vector3, a: Vector3, b: Vector3, r: float) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0)
	return r - p.distance_to(a + ab * t)


static func _tassel_out(p: Vector3, a: Vector3, b: Vector3, r: float) -> Vector3:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-9), 0.0, 1.0)
	var d := p - (a + ab * t)
	var l := d.length()
	return p + d * ((r - l) / l) if (l < r and l > 1e-6) else p


# twin of tassels: articulated 2-segment weapon tassels (`Tassel_0` -> `Tassel_0_tip`) swing under gravity and weapon motion
func _tassels(dt: float) -> void:
	if _tassel_map.is_empty() or not is_inside_tree():
		return
	var u: float = global_transform.basis.x.length() * size
	# the body's capsules in the world (the limbs and the trunk; not the seat's): a tassel swings round them, not through
	var body_caps: Array = []
	if tassel_body:
		var sxf := skeleton.global_transform
		for cp_v: Variant in _caps:
			var bcp: Dictionary = cp_v
			if bcp.get("pa") != null:
				continue
			var be := _cap_ends(bcp)
			body_caps.append([sxf * (be[0] as Vector3), sxf * (be[1] as Vector3), (float(bcp["r"]) + TASSEL_PAD) * u])
	for side in _tassel_map:
		var ts: Dictionary = _tassel_map[side]
		var holder: Node3D = _holders.get(side)
		var root_n: Node3D = ts.get("root")
		if holder == null or root_n == null or root_n.get_parent() == null:
			continue
		var par_n := root_n.get_parent() as Node3D
		var p0 := par_n.global_transform * root_n.position
		var s_ax := holder.global_transform.basis.y.normalized()
		var s_org := holder.global_transform.origin
		var l1: float = float(ts["l1"]) * u
		var l2: float = float(ts["l2"]) * u
		var r_keep: float = 0.032 * u
		var w1: Vector3 = ts["w1"]
		var p1: Vector3 = ts["p1"]
		var w2: Vector3 = ts["w2"]
		var p2: Vector3 = ts["p2"]
		if not bool(ts["init"]) or p0.distance_to(ts["p0"]) > 0.8 * u:
			var rx := p0 - s_org
			rx -= s_ax * rx.dot(s_ax)
			rx = Vector3(0.0, 0.0, 1.0) if rx.length_squared() < 1e-8 else rx.normalized()
			var d0 := (Vector3(0.0, -1.0, 0.0) + rx * 0.25).normalized()
			w1 = p0 + d0 * l1
			p1 = w1
			w2 = w1 + d0 * l2
			p2 = w2
			ts["p0"] = p0
			ts["init"] = true
		elif dt > 0.0:
			var sdt := minf(dt, 0.05)
			var damp := pow(0.94, sdt * 60.0)
			var grav: float = 9.8 * u * sdt * sdt
			var v1 := (w1 - p1) * damp
			p1 = w1
			w1 += v1 + Vector3(0.0, -grav, 0.0)
			var v2 := (w2 - p2) * damp
			p2 = w2
			w2 += v2 + Vector3(0.0, -grav, 0.0)
			ts["p0"] = p0
		for _it in 3:
			var d_1 := w1 - p0
			d_1 = Vector3(0.0, -1.0, 0.0) if d_1.length_squared() < 1e-10 else d_1.normalized()
			w1 = p0 + d_1 * l1
			var r1 := w1 - s_org
			r1 -= s_ax * r1.dot(s_ax)
			var rl1 := r1.length()
			if rl1 < r_keep:
				r1 = Vector3(1.0, 0.0, 0.0) if rl1 < 1e-6 else (r1 / rl1)
				w1 += r1 * (r_keep - rl1)
				w1 = p0 + (w1 - p0).normalized() * l1
			var d_2 := w2 - w1
			d_2 = Vector3(0.0, -1.0, 0.0) if d_2.length_squared() < 1e-10 else d_2.normalized()
			w2 = w1 + d_2 * l2
			var r2 := w2 - s_org
			r2 -= s_ax * r2.dot(s_ax)
			var rl2 := r2.length()
			if rl2 < r_keep:
				r2 = Vector3(1.0, 0.0, 0.0) if rl2 < 1e-6 else (r2 / rl2)
				w2 += r2 * (r_keep - rl2)
				w2 = w1 + (w2 - w1).normalized() * l2
			# out of the body (a capsule the tassel's own root is in, the hand's arm, is left out: it hangs from there)
			for bc_v: Variant in body_caps:
				var bc: Array = bc_v
				if _tassel_depth(p0, bc[0], bc[1], float(bc[2])) > 0.0:
					continue
				var o1 := _tassel_out(w1, bc[0], bc[1], float(bc[2]))
				if o1 != w1:
					w1 = p0 + (o1 - p0).normalized() * l1
				var o2 := _tassel_out(w2, bc[0], bc[1], float(bc[2]))
				if o2 != w2:
					w2 = w1 + (o2 - w1).normalized() * l2
		ts["w1"] = w1
		ts["p1"] = p1
		ts["w2"] = w2
		ts["p2"] = p2
		var par_q := par_n.global_transform.basis.get_rotation_quaternion()
		var loc_d1 := (par_q.inverse() * (w1 - p0).normalized()).normalized()
		root_n.quaternion = Quaternion(Vector3(0.0, 0.0, 1.0), loc_d1)
		var tip_n: Node3D = ts.get("tip")
		if tip_n != null:
			var root_q := root_n.global_transform.basis.get_rotation_quaternion()
			var loc_d2 := (root_q.inverse() * (w2 - w1).normalized()).normalized()
			tip_n.quaternion = Quaternion(Vector3(0.0, 0.0, 1.0), loc_d2)


# twin of bowString: the string between the bow's limb tips through the drawing hand while it is behind the bow, the
# bow turned about its handle to face that hand, and an arrow; when the arrow is on the string comes from the clip
# (clips.json nock spans; without them, a guess from the hand's place). The bow is canted about the arrow's line:
# at full draw toward upright (but for LEAN), and until its limbs are out of the legs
const LIMB := [0.12, 0.24, 0.36, 0.48, 0.6, 0.72]
const CLEAR := 0.045                     # the trousers and the limb's thickness round the legs' capsules
const HEAD := 0.05                       # the arrow's head stays this far in front of the bow at full draw
const LEAN := 15.0 * PI / 180.0
const CANT_PAD := 0.02                    # _cant_for prefers a cant clear of the legs by this much more
const CANT_SPEED := 8.0                    # radians a second the cant turns out of a leg that came to it
const CANT_SIDE := 5.0 * PI / 180.0         # past this from upright the bow is on a side (_cant_for keeps it there)


func _make_bow(holder: Node3D, p: Dictionary) -> void:
	var pivot := Node3D.new()
	var cant := Node3D.new()
	for ch in holder.get_children():
		holder.remove_child(ch)
		cant.add_child(ch)
	pivot.add_child(cant)
	holder.add_child(pivot)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.80, 0.68)
	mat.roughness = 0.9
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.0025
	cyl.bottom_radius = 0.0025
	cyl.height = 1.0
	cyl.radial_segments = 4
	cyl.material = mat
	var s: Array = p["string"]
	_bow = {"top": Vector3(s[0], s[1], s[2]), "bot": Vector3(s[3], s[4], s[5]), "pivot": pivot, "cant": cant, "cant_a": 0.0,
		"in_legs": 0.0, "turn": 0.0, "a": MeshInstance3D.new(), "c": MeshInstance3D.new(), "arrow": null}
	for k in ["a", "c"]:
		_bow[k].mesh = cyl
		cant.add_child(_bow[k])
	if p.has("arrow"):
		var ar := _scene("%s/pieces/props/%s.glb" % [dir, p["arrow"]]) as Node3D
		ar.visible = false
		cant.add_child(ar)
		_bow["arrow"] = ar
		if skel["hands"].has("R"):
			var ha := _scene("%s/pieces/props/%s.glb" % [dir, p["arrow"]]) as Node3D
			ha.visible = false
			_holder("R").add_child(ha)
			_bow["hand_arrow"] = ha


func bow_state() -> Dictionary:
	return {} if _bow.is_empty() else {"turn": _bow["turn"], "cant": _bow["cant_a"], "in_legs": _bow["in_legs"],
		"arrow": _bow["arrow"] != null and _bow["arrow"].visible, "ahead": _bow.get("ahead"),
		"in_hand": _bow.get("hand_arrow") != null and (_bow["hand_arrow"] as Node3D).visible}


func _span(m: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var n := maxf(d.length(), 1e-4)
	m.transform = Transform3D(Basis(Quaternion(Vector3.UP, d / n)) * Basis.from_scale(Vector3(1, n, 1)), (a + b) * 0.5)


# whether the clip has the arrow on the string now: 1, 0, or -1 when the clip gives no spans
func _nocked() -> int:
	var n = _clip_info().get("nock")
	if n == null:
		return -1
	var t := player.current_animation_position
	for w in n:
		if t >= float(w[0]) and t <= float(w[1]):
			return 1
	return 0


func _cap_depth(p: Vector3, cp: Dictionary, pad := 0.0) -> float:
	var e := _cap_ends(cp)
	var ab: Vector3 = e[1] - e[0]
	var t := clampf((p - e[0]).dot(ab) / maxf(1e-9, ab.length_squared()), 0.0, 1.0)
	return float(cp["r"]) + pad + 0.012 - p.distance_to(e[0] + ab * t)


func _upright(ax: Vector3, PV: Transform3D) -> float:
	var b := PV.basis.get_rotation_quaternion().inverse() * Vector3.UP
	var a := Vector3.UP - ax * ax.y
	b -= ax * b.dot(ax)
	if a.length_squared() < 1e-8 or b.length_squared() < 1e-8:
		return 0.0
	var ang := atan2(a.cross(b).dot(ax), a.dot(b))
	if absf(ang) > PI / 2.0:
		ang -= signf(ang) * PI                   # the bow is the same either way up: the nearer
	return signf(ang) * maxf(0.0, absf(ang) - LEAN)


func _legs_now() -> Array:
	var leg_bones := [skeleton.find_bone("LeftUpLeg"), skeleton.find_bone("LeftLeg"), skeleton.find_bone("RightUpLeg"), skeleton.find_bone("RightLeg")]
	var legs := []
	if not _dg.is_empty():
		for di in 4:
			var ds := _digi_seg(di)
			if not ds.is_empty():
				legs.append({"a": ds["ba"], "b": ds["bb"], "r": 0.5 * (float(ds["ra"]) + float(ds["rb"]))})
	else:
		for cp in _caps:
			if cp.get("pa") == null and cp["a"] in leg_bones:
				legs.append(cp)
	return legs


# how far the limbs, canted by a about ax, are in the legs (summed over the samples)
func _limbs_in(ax: Vector3, a: float, PV: Transform3D, legs: Array, pad := 0.0) -> float:
	var M := PV * Transform3D(Basis(ax, a), Vector3.ZERO)
	var sum := 0.0
	for y in LIMB:
		for sg in [1.0, -1.0]:
			var w := M * Vector3(0, sg * y, -0.09 * (y / 0.72) * (y / 0.72))
			for cp in legs:
				sum += maxf(0.0, _cap_depth(w, cp, CLEAR + pad))
	return sum


# the steps are tried on the side of upright the bow is canted to now (cur, the eased cant) first: tried +10 before
# -10 every frame, the clear one switched sides as the leg moved and the eased cant swept back through the thigh
func _cant_for(ax: Vector3, full: bool, PV: Transform3D, cur: float) -> float:
	var base := _upright(ax, PV) * face_w if full else 0.0
	var legs := _legs_now()
	if legs.is_empty():
		return base
	var side := 1 if cur - base > CANT_SIDE else (-1 if cur - base < -CANT_SIDE else 0)
	var best := base
	var least := INF
	var clear = null
	var cants := [0.0]
	for d in range(10, 81, 10):
		cants.append(float(d))
		cants.append(-float(d))
	for k in cants.size():
		var c: float = cants[k]
		if side != 0:
			c = 0.0 if k == 0 else (float(side * k * 10) if k <= 8 else float(-side * (k - 8) * 10))
		var a: float = base + deg_to_rad(c)
		var sum := _limbs_in(ax, a, PV, legs)
		# the first clear by CANT_PAD more (a leg swinging toward a bow held still meets it later), else the first clear
		if sum <= 0.0 and _limbs_in(ax, a, PV, legs, CANT_PAD) <= 0.0:
			return a
		if sum <= 0.0 and clear == null:
			clear = a
		if sum < least - 1e-6:
			least = sum
			best = a
	return float(clear) if clear != null else best


# the bow's arrow is props.json arrow_arm times the bow arm's length (shoulder to wrist): a long-armed draw (about 1.5
# arms) leaves its head in front of the bow
func _arrow_length() -> float:
	var p: Dictionary = props.get(held["L"], {})
	var arm = skel["hands"]["L"].get("arm")
	if not p.has("arrow_arm") or arm == null:
		return float(props.get(p.get("arrow", ""), {}).get("length", 0.78))
	var a := _gp(int(arm[0])).origin
	var e := _gp(int(arm[1])).origin
	var h := _gp(int(arm[2])).origin
	return float(p["arrow_arm"]) * (a.distance_to(e) + e.distance_to(h))


# where the clip is in an arrow_hand span (0 at its start, 1 at its end), or -1 outside them
const HAND_NOCK := 0.04


func _arrow_in_hand() -> float:
	var sp = _clip_info().get("arrow_hand")
	var r := -1.0
	if sp != null:
		var t := player.current_animation_position
		for s in sp:
			if t >= float(s[0]) and t <= float(s[1]):
				r = (t - float(s[0])) / maxf(1e-3, float(s[1]) - float(s[0]))
	return r


func _bow_string(dt: float) -> void:
	drawn = false
	if _bow.is_empty():
		return
	var top: Vector3 = _bow["top"]
	var bot: Vector3 = _bow["bot"]
	var rest := (top.z + bot.z) * 0.5
	var pivot: Node3D = _bow["pivot"]
	var nk := _nocked()
	var lh := _gp(int(skel["hands"]["L"]["bone"])) * _grip_t("L")
	var rp := _gp(int(skel["hands"]["R"]["bone"])) * _grip_t("R").origin
	var p := lh.affine_inverse() * rp                          # the drawing hand in the bow hand's grip frame
	# the arrow's length follows the bow arm; nocked, the string hand draws at most HEAD short of it
	var ln := _arrow_length()
	var over := p.length() - (ln - HEAD)
	var r_arm = skel["hands"]["R"].get("arm")
	if nk == 1 and over > 0.0 and r_arm != null:
		var rh := int(r_arm[2])
		var rt := _gp(rh)
		_reach_arm(int(r_arm[0]), int(r_arm[1]), rh, rt.origin + (lh.origin - rp).normalized() * over, rt.basis.get_rotation_quaternion())
		rp = _gp(int(skel["hands"]["R"]["bone"])) * _grip_t("R").origin
		p = lh.affine_inverse() * rp
	var n := Vector2(p.x, p.z).length()
	var turn := 0.0
	var near_mid := absf(p.y) < 0.35 and n > 0.12 and n < 0.95
	if (near_mid if nk < 0 else (nk == 1 and n > 0.05)):
		turn = atan2(-p.x, -p.z)
	_bow["turn"] = turn
	pivot.transform = Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO)
	p = p.rotated(Vector3.UP, -turn)
	drawn = turn != 0.0 and p.z < rest - 0.02
	_bow["ahead"] = ln - p.length() if drawn else null      # how far the arrow's head is in front of the bow
	# the cant, about the arrow's line (through the string hand, so the string stays in it), eased while playing
	var ax := p.normalized() if drawn else Vector3(0, 0, -1)
	var ca: float = _bow["cant_a"]
	var want := _cant_for(ax, drawn, lh * pivot.transform, ca) if _clip != "" else 0.0
	var lg := _legs_now() if _clip != "" else []
	_bow["cant_a"] = ca + (want - ca) * (1.0 - exp(-dt / 0.12)) if dt > 0.0 else want
	# a step that would put a limb in a leg: from a clear cant the bow waits there until the way is open; from one in a
	# leg (the leg came to it) it turns to the clear one at up to CANT_SPEED
	if dt > 0.0 and not lg.is_empty() and _limbs_in(ax, float(_bow["cant_a"]), lh * pivot.transform, lg) > 0.0:
		_bow["cant_a"] = ca if _limbs_in(ax, ca, lh * pivot.transform, lg) <= 0.0 else ca + clampf(want - ca, -CANT_SPEED * dt, CANT_SPEED * dt)
	# how deep the limbs are in the legs at the cant drawn (the eased one), not the one it heads for
	_bow["in_legs"] = _limbs_in(ax, float(_bow["cant_a"]), lh * pivot.transform, lg) if not lg.is_empty() else 0.0
	(_bow["cant"] as Node3D).transform = Transform3D(Basis(ax, float(_bow["cant_a"])), Vector3.ZERO)
	# the arrow in the drawing hand before it is on the string (clips.json arrow_hand: spans of clip seconds): up out of the
	# quiver, then the way the figure faces, at the bow only for the last quarter of the span
	var ha = _bow.get("hand_arrow")
	var ah := _arrow_in_hand()
	var ar0 = _bow["arrow"]
	var ar_on: bool = ar0 != null and drawn and (p.z < -0.2 if nk < 0 else true)
	if ha != null:
		ha.visible = ah >= 0.0 and not ar_on
		if ha.visible:
			var RG := _gp(int(skel["hands"]["R"]["bone"])) * _grip_t("R")
			var to_bow := (lh.origin - RG.origin).normalized()
			var d := Vector3.UP.lerp(Vector3.BACK, smoothstep(0.0, 0.5, ah)).normalized()
			d = d.lerp(to_bow, smoothstep(0.75, 1.0, ah)).normalized()
			var dl := RG.basis.get_rotation_quaternion().inverse() * d
			var alen0 := float(props.get(props.get(held["L"], {}).get("arrow", ""), {}).get("length", 0.78))
			ha.transform = Transform3D(Basis(Quaternion(Vector3.BACK, dl)) * Basis.from_scale(Vector3(1, 1, ln / alen0)), -dl * HAND_NOCK)
	var hR: Dictionary = skel["hands"]["R"]
	if (drawn or (ha != null and ha.visible)) and held["R"] == null and hR.has("curls") and hR["curls"].has("draw"):
		var J: Array = skel["joints"]
		for cq in hR["curls"]["draw"]:
			skeleton.set_bone_pose_rotation(int(cq[0]), KChar._q(J[int(cq[0])]["r"]) * Quaternion(cq[1], cq[2], cq[3], cq[4]))
	if drawn:
		_span(_bow["a"], top, p)
		_span(_bow["c"], p, bot)
	else:
		_span(_bow["a"], top, bot)
	_bow["c"].visible = drawn
	var ar = _bow["arrow"]
	if ar != null:
		ar.visible = drawn and (p.z < -0.2 if nk < 0 else true)
		if ar.visible:
			var to := (Vector3(0, 0.04 * (signf(p.y) if p.y != 0.0 else 1.0), 0) - p).normalized()
			var alen := float(props.get(props.get(held["L"], {}).get("arrow", ""), {}).get("length", 0.78))
			ar.transform = Transform3D(Basis(Quaternion(Vector3.BACK, to)) * Basis.from_scale(Vector3(1, 1, ln / alen)), p)


# ---- cloth (the twin of the cloth section of 50-figure.js) ----
# A garment's hanging parts are bone chains (kit item 'cloth', make_mpfb.py cloth_bones), added to the skeleton when
# the garment is first built; each chain's points are vertices of the garment, so their rest follows the morph (read
# from the blend shapes). Every frame each point is a Verlet particle pulled to its rigid rest by the part's
# stiffness, under Krator's gravity and the dense air's drag (and the wind of a loop's root_speed), kept to its
# length, near its neighbours, out of the body's capsules and above the floor; each bone turns to the next particle
var cloth := true
# the spike (REPORT.md): Godot's SpringBoneSimulator3D drives the chains instead of the Verlet below. Set before
# apply(): each chain gets a tip bone, and one simulator (a setting per chain, the capsules as collision children)
# is rebuilt on every apply. Off by default: the Verlet path is the twin of the page's
var spring_sim := false
var spring_opts := {}                    # the spike's switches: collide (bool), stiff_k, gravity, drag, radius
var _sim: SpringBoneSimulator3D = null
var _sim_caps := []                      # per collider: {cp, cap, sa, sb} (the capsule and its end spheres)
const C_GRAV := 7.4
const C_DRAG := 1.6
const C_DAMP := 0.04
const C_STEP := 1.0 / 60.0
const C_PAD := 0.022
var _cloth := {}                         # part key -> {item, by_name, chains, parts, meshes, on, reset, ring}
var _caps := []
var _binds := {}


# a capsule's ends in the skeleton's space: its joints, or (the seat's) rest points riding them
func _cap_ends(cp: Dictionary) -> Array:
	if cp.get("pa") == null or not _binds.has(cp["a"]) or not _binds.has(cp["b"]):
		return [_gp(cp["a"]).origin, _gp(cp["b"]).origin]
	return [(_gp(cp["a"]) * (_binds[cp["a"]] as Transform3D)) * (cp["pa"] as Vector3),
		(_gp(cp["b"]) * (_binds[cp["b"]] as Transform3D)) * (cp["pb"] as Vector3)]
var _cacc := 0.0


static func _cloth_key(n: String) -> String:
	return n.replace(":", "_").replace("/", "_")


func _cloth_of(part: Dictionary) -> Dictionary:
	if _cloth.has(part["key"]):
		return _cloth[part["key"]]
	var it = null
	for x in KChar.items_drawn_by(kit, "pieces/%s.glb" % part["key"]):
		if x.has("cloth"):
			it = x
	if it == null:
		return {}
	var c := {"item": it, "by_name": {}, "chains": [], "parts": it["cloth"]["parts"], "meshes": [], "on": false, "reset": true, "ring": []}
	var chs: Array = it["cloth"]["chains"]
	for g in chs.size():
		var ch: Dictionary = chs[g]
		var list := []
		for k in ch["pts"].size() - 1:
			var nm := "cloth_%s_%d_%d" % [it["id"], g, k]
			var b := skeleton.get_bone_count()
			skeleton.add_bone(nm)
			skeleton.set_bone_parent(b, skeleton.find_bone(ch["parent"]) if k == 0 else list[k - 1])
			c["by_name"][nm] = b
			list.append(b)
		var rec := {"parent": skeleton.find_bone(ch["parent"]), "pts": ch["pts"], "bw": ch.get("bw"), "bones": list,
			"p": [], "r": [], "rest": [], "len": [], "x": [], "xp": [], "tw": [], "q0": Quaternion(), "stiff": 0.1}
		if spring_sim:
			# the simulator's joints are bone origins, so the chain's last point needs a bone of its own (bound to nothing)
			var tb := skeleton.get_bone_count()
			skeleton.add_bone("cloth_%s_%d_tip" % [it["id"], g])
			skeleton.set_bone_parent(tb, list[list.size() - 1])
			rec["tip"] = tb
		c["chains"].append(rec)
	# a layer within its slot's: a legs item's chains under a torso item's, under a head item's (as clothOf in 50-figure.js)
	# (an item worn over a higher slot's under-layers ranks with it: kit item over, pteruges)
	var rank: int = 3 * int(SLOT_RANK.get(it.get("over", it.get("slot", "")), 0))
	var s0 := 0.0
	for pt in c["parts"]:
		s0 = maxf(s0, float(pt["stiff"]))
		for g in pt["chains"]:
			c["chains"][int(g)]["stiff"] = s0 if int(pt.get("layer", 0)) > 0 else float(pt["stiff"])
			c["chains"][int(g)]["layer"] = rank + int(pt.get("layer", 0))
	_cloth[part["key"]] = c
	return c


# the chains' rest from the morphed garment (base positions plus the blend shapes' offsets)
func _cloth_rest(want: Dictionary, w: PackedFloat64Array) -> void:
	_caps = KChar.colliders(skel, w, morph.get("d", []))
	# the joints' binds (morphed), for the seat's capsules: their rest ends ride a joint as a garment's chains do
	_binds = {}
	for m in want:
		var mm := m as MeshInstance3D
		if mm != null and mm.skin != null:
			for k in mm.skin.get_bind_count():
				_binds[mm.skin.get_bind_bone(k)] = mm.skin.get_bind_pose(k)
			break
	for key in _cloth:
		var c: Dictionary = _cloth[key]
		var mi: MeshInstance3D = null
		for m in c["meshes"]:
			if want.has(m):
				mi = m
		c["on"] = mi != null
		c["worn"] = mi
		if mi == null:
			continue
		var b: Dictionary = mi.get_meta("built")
		var shapes: PackedInt32Array = b["shapes"]
		var base: PackedVector3Array = b["verts0"]
		var offs: Array = b["offs0"]
		var pbind := {}
		for k in mi.skin.get_bind_count():
			pbind[mi.skin.get_bind_bone(k)] = mi.skin.get_bind_pose(k)
		for ch in c["chains"]:
			var P := []
			for i in ch["pts"]:
				var v: Vector3 = base[int(i)]
				for s in shapes.size():
					if w[shapes[s]] != 0.0:
						var o: Vector3 = (offs[s] as PackedVector3Array)[int(i)]
						v += w[shapes[s]] * (o - base[int(i)] if b.get("whole", false) else o)
				P.append(v)
			ch["p"] = P
			var bones: Array = ch["bones"].duplicate()
			if ch.has("tip"):
				bones.append(ch["tip"])
			for k in bones.size():
				for m in c["meshes"]:
					for q in m.skin.get_bind_count():
						if m.skin.get_bind_bone(q) == bones[k]:
							m.skin.set_bind_pose(q, Transform3D(Basis(), -P[k]))
			ch["pbind"] = pbind[ch["parent"]]
			ch["binds"] = pbind
		# a chain wholly above the hip joint follows the body point by point; one reaching below it, by its top point
		var hip_y: float = (pbind[skeleton.find_bone("Hips")] as Transform3D).affine_inverse().origin.y
		c["hip_y"] = hip_y
		for ch in c["chains"]:
			ch["whole"] = true
			for q in ch["p"]:
				if (q as Vector3).y <= hip_y:
					ch["whole"] = false
		_posed_rests(c, pbind)
		c["posed"] = null
		_place_chains(c, _in_clip())
	if spring_sim:
		_sim_build()


# ---- the spike: Godot's SpringBoneSimulator3D on the chains (REPORT.md) ----
# One simulator under the skeleton, a setting per chain (root: the chain's first bone, end: its tip bone), the
# Verlet's numbers mapped onto Godot's model, which pulls each joint a fixed distance a second along its rest
# direction, damps its velocity by a fraction a frame (drag) and adds gravity as a displacement a second (not an
# acceleration). The Verlet's lerp to the rigid rest is spring and damper at once, so the two are matched on their
# linearised dynamics, a point displaced u from rest, over one SIM_FPS frame (two Verlet steps of C_STEP):
#   Verlet, a step:  u' = (1 - s)(2 - D) u - (1 - s)(1 - D) u_prev      s = stiff, D = C_DAMP + C_DRAG h
#   Godot, a frame:  u' = (2 - drag - k) u - (1 - drag) u_prev           k = stiffness dt / L
# so drag = 1 - b1^2 and k = 2 - drag - 2 b1 cos(2 t1), with b1 = (1 - s)(1 - D) and cos t1 = (1 - s)(2 - D) / (2 sqrt b1):
# the same decay and period a frame. Gravity gives the same sag at rest (g h^2 / s = gravity dt / k), and the root
# speed's wind is external_force. The drag is a fraction a frame, so this holds at SIM_FPS only: Godot's model is
# frame-rate dependent.
# The colliders are its children: a capsule per collider (radius r, as the Verlet's), placed on the capsule's
# joint a and moved each frame to the live ends (_cap_ends: the seat's ride the hips, the trunk's span a bent
# spine); a plane at the ground. spring_opts.ends adds a sphere at each end with the push shader's end radii (ra,
# rb): the chest's and hips' are so much wider than r that they throw a mantle off the back (REPORT.md)
const SIM_FPS := 30.0
func _sim_build() -> void:
	if _sim != null:
		_sim.queue_free()
		_sim = null
	_sim_caps = []
	var chains := []
	for key in _cloth:
		if _cloth[key]["on"]:
			for ch in _cloth[key]["chains"]:
				if ch.has("tip"):
					chains.append(ch)
	if chains.is_empty():
		return
	skeleton.modifier_callback_mode_process = Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL
	_sim = SpringBoneSimulator3D.new()
	_sim.name = "KClothSim"
	skeleton.add_child(_sim)
	# no joint radius: with the Verlet's pad (C_PAD) too many rest points lie inside the trunk and thigh capsules, and
	# this solver (push out, then clamp to length) walks a mantle off the back and bells a skirt from them (REPORT.md)
	var jr: float = float(spring_opts.get("radius", 0.0)) / size
	var stiff_k: float = float(spring_opts.get("stiff_k", 1.0))
	for cp in (_caps if spring_opts.get("collide", true) else []):
		if spring_opts.get("noarms", false) and skeleton.get_bone_name(cp["a"]).contains("Arm"):
			continue
		var cap := SpringBoneCollisionCapsule3D.new()
		cap.bone_name = skeleton.get_bone_name(cp["a"])
		cap.radius = float(cp["r"])
		_sim.add_child(cap)
		var ends := []
		for e in [["sa", "ra"], ["sb", "rb"]]:
			var s: SpringBoneCollisionSphere3D = null
			if spring_opts.get("ends", false) and absf(float(cp[e[1]]) - float(cp["r"])) > 1e-4:
				s = SpringBoneCollisionSphere3D.new()
				s.bone_name = cap.bone_name
				s.radius = float(cp[e[1]])
				_sim.add_child(s)
			ends.append(s)
		_sim_caps.append({"cp": cp, "cap": cap, "sa": ends[0], "sb": ends[1]})
	if spring_opts.get("collide", true):
		var floor := SpringBoneCollisionPlane3D.new()
		floor.position = Vector3(0, 0.008 - skeleton.position.y - jr, 0)   # the joints' radius above it: the Verlet's height
		_sim.add_child(floor)
	_sim.set_setting_count(chains.size())
	for i in chains.size():
		var ch: Dictionary = chains[i]
		_sim.set_root_bone(i, ch["bones"][0])
		_sim.set_end_bone(i, ch["tip"])
		_sim.set_extend_end_bone(i, false)
		# one value a chain (its joints are listed on a deferred update, so per-joint values cannot be set here)
		_sim.set_individual_config(i, false)
		var s := float(ch["stiff"])
		var D := C_DAMP + C_DRAG * C_STEP
		var b1 := (1.0 - s) * (1.0 - D)
		var t1 := acos(clampf((1.0 - s) * (2.0 - D) / (2.0 * sqrt(b1)), -1.0, 1.0))
		var drag := 1.0 - b1 * b1
		var k := 2.0 - drag - 2.0 * b1 * cos(2.0 * t1)
		var mean := 0.0
		for L in ch["len"]:
			mean += float(L) / ch["len"].size()
		_sim.set_radius(i, jr)
		_sim.set_drag(i, float(spring_opts.get("drag", drag)))
		_sim.set_gravity(i, float(spring_opts.get("gravity", C_GRAV * C_STEP * C_STEP * SIM_FPS * k / s)) / size)
		_sim.set_gravity_direction(i, Vector3.DOWN)
		_sim.set_stiffness(i, k * mean * SIM_FPS * stiff_k)
		if _sim.get_root_bone(i) < 0 or _sim.get_end_bone(i) < 0:
			push_warning("KCharFigure: the simulator cannot see the chain's bones (is the figure in the tree? skeleton %s, root %d/%s end %d/%s)" % [_sim.get_skeleton(), _sim.get_root_bone(i), _sim.get_root_bone_name(i), _sim.get_end_bone(i), _sim.get_end_bone_name(i)])
	_sim.reset()


func _sim_step(dt: float, wind: Vector3) -> void:
	if _sim == null:
		return
	if dt < 0.0 or not cloth:                # a still pose, or cloth off: the chains hang rigid
		for key in _cloth:
			for ch in _cloth[key]["chains"]:
				for k in ch["bones"].size():
					skeleton.set_bone_pose_rotation(ch["bones"][k], ch["q0"] if k == 0 else Quaternion())
		if _sim.active:                      # (setting it resets the simulation: only on a change)
			_sim.active = false
		if dt < 0.0:
			_sim.reset()
		return
	if not _sim.active:
		_sim.active = true
	for e in _sim_caps:
		var cp: Dictionary = e["cp"]
		var ends := _cap_ends(cp)
		var inv: Transform3D = _gp(cp["a"]).affine_inverse()
		var la: Vector3 = inv * (ends[0] as Vector3)
		var lb: Vector3 = inv * (ends[1] as Vector3)
		var cap: SpringBoneCollisionCapsule3D = e["cap"]
		var d := lb - la
		cap.position_offset = (la + lb) * 0.5
		cap.rotation_offset = Quaternion(Vector3.UP, d.normalized()) if d.length() > 1e-6 else Quaternion()
		cap.height = d.length() + 2.0 * cap.radius
		if e["sa"] != null:
			e["sa"].position_offset = la
		if e["sb"] != null:
			e["sb"].position_offset = lb
	_sim.external_force = wind * C_DRAG * C_STEP
	skeleton.advance(dt)


# the chains' rest in the postured pose (as posedRests in 50-figure.js; HANDOFF-CLOTHING.md, 1): the skeleton at its
# bind pose, postured; each chain point skinned by the garment's own body weights (kit bw) and carried back rigidly with
# its chain's parent joint. The binds stay at the A-pose points
func _posed_rests(c: Dictionary, pbind: Dictionary) -> void:
	var any := false
	for ch in c["chains"]:
		any = any or ch.get("bw") != null
	if not any:
		for ch in c["chains"]:
			ch["r"] = ch["p"]
		return
	var saved := []
	for i in skeleton.get_bone_count():
		saved.append(skeleton.get_bone_pose_rotation(i))
		skeleton.set_bone_pose_rotation(i, skeleton.get_bone_rest(i).basis.get_rotation_quaternion())
	# and the hips at their rest with the morph alone (posedRests in 50-figure.js: left where the clip had them, the
	# rests came out ulps apart from one load to the next, and a run grew that)
	var hips_at := skeleton.get_bone_pose_position(_hips)
	skeleton.set_bone_pose_position(_hips, morph["t"][_hips])
	_posture(true)
	for ch in c["chains"]:
		if ch.get("bw") == null:
			ch["r"] = ch["p"]
			continue
		var Mi: Transform3D = (_gp(ch["parent"]) * (pbind[ch["parent"]] as Transform3D)).affine_inverse()
		var R := []
		for k in ch["p"].size():
			var p: Vector3 = ch["p"][k]
			var v := Vector3.ZERO
			var tot := 0.0
			for nw in ch["bw"][k]:
				var j := skeleton.find_bone(String(nw[0]))
				if j < 0 or not pbind.has(j):
					continue
				v += float(nw[1]) * ((_gp(j) * (pbind[j] as Transform3D)) * p)
				tot += float(nw[1])
			R.append(Mi * (v / tot) if tot > 0.0 else p)
		ch["r"] = R
	for i in skeleton.get_bone_count():
		skeleton.set_bone_pose_rotation(i, saved[i])
	skeleton.set_bone_pose_position(_hips, hips_at)


# the chains' bones at the postured rest while a clip plays, at the A-pose's otherwise (no posture there); the ring's
# rest distances with them
func _place_chains(c: Dictionary, posed: bool) -> void:
	if c.get("posed") == posed:
		return
	c["posed"] = posed
	for ch in c["chains"]:
		var R: Array = ch["r"] if posed else ch["p"]
		ch["rest"] = R
		ch["len"] = []
		for k in range(1, R.size()):
			ch["len"].append((R[k] - R[k - 1]).length())
		var bones: Array = ch["bones"].duplicate()
		if ch.has("tip"):
			bones.append(ch["tip"])              # the spring-bone spike's tip bone (REPORT.md)
		for k in bones.size():
			var t: Transform3D
			if k == 0:
				t = (ch["pbind"] as Transform3D) * Transform3D(Basis(), R[0])
				ch["q0"] = t.basis.get_rotation_quaternion()
			else:
				t = Transform3D(Basis(), R[k] - R[k - 1])
			skeleton.set_bone_rest(bones[k], t)
			skeleton.set_bone_pose_position(bones[k], t.origin)
			skeleton.set_bone_pose_rotation(bones[k], t.basis.get_rotation_quaternion())
	c["ring"] = []
	for pt in c["parts"]:
		var g: Array = pt["chains"]
		var n := g.size()
		for a in (n if pt["closed"] else n - 1):
			var A: Dictionary = c["chains"][int(g[a])]
			var Bc: Dictionary = c["chains"][int(g[(a + 1) % n])]
			var kk := mini(A["rest"].size(), Bc["rest"].size())
			for gp in pt.get("gaps", []):       # a slit's two lips part from its top down (make_mpfb.py gaps)
				if int(gp[0]) == a:
					kk = mini(kk, int(gp[1]))
			for k in range(1, kk):
				c["ring"].append([A, Bc, k, (A["rest"][k] - Bc["rest"][k]).length()])
	c["reset"] = true


const LEGJ := ["UpLeg", "Leg", "Foot", "Toe"]


# twin of rigidTargets in 50-figure.js: riding the parent joint; while a clip plays, a chain's rest is where the
# garment's own body weights (kit bw, not the legs') put its points in this pose (a chain wholly above the hip joint),
# or its top point (one reaching below: the rest keeps the shape it hangs in from its parent and moves with that point)
## the leg follow eased round the garment (the owner, 2026-11-30: "this robe scrunching needs work"): each chain point's
## move from where it hangs (tw - tw_rig) is shared with its neighbours' on the ring, twice, so a strip laid on a raised leg
## and the strip beside it left hanging no longer meet in a crease; three strips away nothing is left of it
func _ease_follow(c: Dictionary) -> void:
	var any := false
	for ch in c["chains"]:
		if ch.has("tw_rig"):
			any = true
	if not any or (c["ring"] as Array).is_empty():
		return
	for ch in c["chains"]:
		var tw_a: Array = ch["tw"]
		var rig: Array = ch.get("tw_rig", tw_a)
		var off := []
		for k in tw_a.size():
			off.append((tw_a[k] as Vector3) - (rig[k] as Vector3))
		ch["_fo"] = off
	for it in 2:
		for ch in c["chains"]:
			var z := []
			var n := []
			for k in (ch["_fo"] as Array).size():
				z.append(Vector3.ZERO)
				n.append(0)
			ch["_fs"] = z
			ch["_fn"] = n
		for r in c["ring"]:
			var k: int = r[2]
			if k < (r[0]["_fo"] as Array).size() and k < (r[1]["_fo"] as Array).size():
				r[0]["_fs"][k] += r[1]["_fo"][k]
				r[0]["_fn"][k] += 1
				r[1]["_fs"][k] += r[0]["_fo"][k]
				r[1]["_fn"][k] += 1
		for ch in c["chains"]:
			var off2: Array = ch["_fo"]
			for k in range(1, off2.size()):
				if int(ch["_fn"][k]) > 0:
					# a strip takes its neighbours' lift, and gives none of its own away: the leg stays covered
					var mean: Vector3 = (ch["_fs"][k] as Vector3) / float(ch["_fn"][k])
					if mean.length_squared() > (off2[k] as Vector3).length_squared():
						off2[k] = (off2[k] as Vector3).lerp(mean, 0.6)
	for ch in c["chains"]:
		var off3: Array = ch["_fo"]
		var moved := false
		for k in off3.size():
			if (off3[k] as Vector3).length_squared() > 1e-8:
				moved = true
		if moved:
			var rig2: Array = ch.get("tw_rig", ch["tw"])
			if not ch.has("tw_rig"):
				ch["tw_rig"] = (ch["tw"] as Array).duplicate()
				rig2 = ch["tw_rig"]
			var tw_n := []
			for k in off3.size():
				tw_n.append((rig2[k] as Vector3) + (off3[k] as Vector3))
			ch["tw"] = tw_n
		ch.erase("_fo")
		ch.erase("_fs")
		ch.erase("_fn")


## where the body itself carries the garment at one of a chain's points: the cloth drawn there, with all its weights
func _point_carried(ch: Dictionary, k: int) -> Vector3:
	var binds: Dictionary = ch["binds"]
	var v := Vector3.ZERO
	var tot := 0.0
	for nw in ch["bw"][k]:
		var j := skeleton.find_bone(String(nw[0]))
		if j >= 0 and binds.has(j):
			v += float(nw[1]) * ((_gp(j) * (binds[j] as Transform3D)) * (ch["p"][k] as Vector3))
			tot += float(nw[1])
	return v / tot if tot > 0.0 else (ch["tw"][k] as Vector3)


const LEG_FOLLOW := 0.85        # the share of a thigh's swing a chain on its side takes (_rigid)
const LEG_FOLLOW_A0 := 30.0     # degrees of thigh swing from hanging where the follow starts, and where it is whole
const LEG_FOLLOW_A1 := 55.0
const LEG_RIDE_Y0 := 0.55       # the thigh's rise (its direction's y: 0 level, 1 straight up) where the lay-on-leg starts to let go, and is gone
const LEG_RIDE_Y1 := 0.85
# degrees of thigh swing from hanging where the lay-on-leg starts, and LEG_LAY_SPAN past it where it is whole (the
# owner's review of 2026-12-14, "robe bounces" on every long robe and skirt: with no threshold a walk's stride, 37
# degrees on the man, laid each robe's front on the forward thigh and let it go again twice a cycle, and the hem rode
# up and down 5 cm on the targets alone; cloth_bounce_probe.gd measures it). A kick or a knee brought up is past it
static var leg_lay_a0 := 40.0
const LEG_LAY_SPAN := 14.0
static var cloth_leg_follow := true      # false: no leg follow and no lay-on-leg (a bounce probe switch)
static var leg_ang_max := 0.0     # the largest thigh swing from hanging the leg follow has seen, degrees (the bounce probe reads and resets it)
const LEG_RIDE := 0.06          # metres the cloth laid on a raised leg stands off the leg's capsule: the bare limb's; trousers are worn over it (_rigid)
const HULL_REACH := 0.46        # metres from the body axis a leg point may tent a loose garment out to (_leg_caps)
const LEG_SHORT := Vector2(0.12, 0.28)  # a chain that ends no farther below the hip joint than the first of these (metres) is a jacket's, from the second on a robe's (_rigid)
func _rigid(ch: Dictionary) -> Transform3D:
	var M: Transform3D = _gp(ch["parent"]) * (ch["pbind"] as Transform3D)
	var tw := []
	for p in ch["rest"]:
		tw.append(M * (p as Vector3))
	if ch.get("bw") == null or not _in_clip():
		ch["tw"] = tw
		return M
	var binds: Dictionary = ch["binds"]
	var n: int = ch["p"].size() if ch["whole"] else 1
	for k in n:
		var v := Vector3.ZERO
		var tot := 0.0
		for nw in ch["bw"][k]:
			var nm := String(nw[0])
			var leg := false
			for l in LEGJ:
				leg = leg or (k > 0 and nm.contains(l))   # the top point with all its weights: it is the cloth's own vertex
			var j := skeleton.find_bone(nm)
			if leg or j < 0 or not binds.has(j):
				continue
			v += float(nw[1]) * ((_gp(j) * (binds[j] as Transform3D)) * (ch["p"][k] as Vector3))
			tot += float(nw[1])
		if tot > 0.0:
			tw[k] = v / tot
	var F := M
	var hi := skeleton.find_bone("Hips")
	var HT: Transform3D = _gp(hi) * (binds[hi] as Transform3D)
	var hs := HT.basis.z.length()
	if hs <= 1e-6:
		hs = 1.0
	var hu_y := HT.basis.y.y / hs
	var hm0: Vector3 = (binds[hi] as Transform3D).affine_inverse().origin
	var hip_r := (_gp(hi).origin.y + skeleton.position.y / size) / maxf(hm0.y, 0.3)
	var upright := smoothstep(0.20, 0.65, hu_y) * smoothstep(0.25, 0.50, hip_r)
	# a loose chain above the hips hangs: its fitted shape from its top point, turned with the hips' heading only, by how
	# loose it is (rigidTargets in 50-figure.js: the Chichani tilma's front stood off like a shelf in the idle's lean)
	var gw := clampf((0.3 - float(ch["stiff"])) / 0.2, 0.0, 1.0) * upright
	if ch["whole"] and gw > 0.0:
		var hz: Vector3 = HT.basis.z
		var hx0: Vector3 = HT.basis.x
		var ux := hz.x * upright + 0.5 * (hz.x - hx0.z) * (1.0 - upright)
		var uz := hz.z * upright + 0.5 * (hz.z + hx0.x) * (1.0 - upright)
		var hb := Basis(Vector3.UP, atan2(ux, uz)).scaled(Vector3.ONE * hs)
		var g: Vector3 = tw[0]
		for k in range(1, tw.size()):
			g += hb * ((ch["p"][k] as Vector3) - (ch["p"][k - 1] as Vector3))
			tw[k] = (tw[k] as Vector3).lerp(g, gw)
	if not ch["whole"]:
		# the shape it was fitted in, turned with the hips when upright, and smoothly aligned with the 3D pelvis & thighs
		# when knocked down or rising from the floor (rigidTargets in 50-figure.js)
		var hb: Basis
		if upright >= 0.9999:
			var fz: Vector3 = HT.basis.z
			hb = Basis(Vector3.UP, atan2(fz.x, fz.z)).scaled(Vector3.ONE * hs)
		else:
			var fz2: Vector3 = HT.basis.z
			var fx2: Vector3 = HT.basis.x
			var ux2 := fz2.x * upright + 0.5 * (fz2.x - fx2.z) * (1.0 - upright)
			var uz2 := fz2.z * upright + 0.5 * (fz2.z + fx2.x) * (1.0 - upright)
			var q_pelvis := HT.basis.orthonormalized().get_rotation_quaternion()
			var lul := skeleton.find_bone("LeftUpLeg")
			var ll := skeleton.find_bone("LeftLeg")
			var rul := skeleton.find_bone("RightUpLeg")
			var rl := skeleton.find_bone("RightLeg")
			if lul >= 0 and ll >= 0 and rul >= 0 and rl >= 0:
				var p_down := q_pelvis * Vector3.DOWN
				var th_dir := (_gp(ll).origin - _gp(lul).origin).normalized() + (_gp(rl).origin - _gp(rul).origin).normalized()
				if th_dir.length_squared() > 0.04:
					th_dir = th_dir.normalized()
					if p_down.dot(th_dir) > -0.85:
						var want_down := p_down.lerp(th_dir, 0.72).normalized()
						if p_down.dot(want_down) < 0.99999:
							q_pelvis = (Quaternion(p_down, want_down) * q_pelvis).normalized()
			var q_yaw := Quaternion(Vector3.UP, atan2(ux2, uz2))
			if upright > 0.0:
				q_pelvis = q_pelvis.slerp(q_yaw, upright)
			hb = Basis(q_pelvis).scaled(Vector3.ONE * hs)
		F = Transform3D(hb, _gp(hi).origin - hb * hm0)
		var off: Vector3 = (tw[0] as Vector3) - F * (ch["p"][0] as Vector3)
		var y0: float = (ch["p"][0] as Vector3).y
		# (the fade runs to the hips whatever the offset's size: rigidTargets in 50-figure.js)
		for k in range(1, tw.size()):
			var fk := clampf(((ch["p"][k] as Vector3).y - hm0.y) / maxf(1e-4, y0 - hm0.y), 0.0, 1.0)
			tw[k] = F * (ch["p"][k] as Vector3) + off * fk
		# LEG FOLLOW (the owner, 2026-11-30; what KawaiiPhysics calls a sync bone): a chain that hangs below the hips is
		# turned about a hip joint by a share of that thigh's swing from hanging, where the swing is toward the chain's side
		# of the body, so a robe's front rises with a kicking leg and is not left hanging for the leg to pass through.
		# Nothing under 35 degrees of swing (a walk's stride is the collisions' and the hull's, as before), all of the share
		# by 70. The targets as they were are kept (tw_rig): the joints' turns are measured from them
		var tw_rig := tw.duplicate()
		var followed := false
		for side: String in (["Left", "Right"] if cloth_leg_follow else []):
			var ul_f := skeleton.find_bone(side + "UpLeg")
			var kn_f := skeleton.find_bone(side + "Leg")
			if ul_f < 0 or kn_f < 0:
				continue
			var hj: Vector3 = _gp(ul_f).origin
			var d1: Vector3 = (_gp(kn_f).origin - hj).normalized()
			var d0: Vector3 = (F.basis.orthonormalized() * (skeleton.get_bone_global_rest(kn_f).origin - skeleton.get_bone_global_rest(ul_f).origin)).normalized()
			var ang := acos(clampf(d0.dot(d1), -1.0, 1.0))
			leg_ang_max = maxf(leg_ang_max, rad_to_deg(ang))
			# on one leg only (the other thigh still under the body): seated or riding, both thighs out, the cloth lies on
			# them by the collisions as it did. Not by the hips' height: a kicker sinks on the standing leg as the knee comes
			# up, and the cloth was let go just then
			var o_side: String = "Right" if side == "Left" else "Left"
			var o_ul := skeleton.find_bone(o_side + "UpLeg")
			var o_kn := skeleton.find_bone(o_side + "Leg")
			var o_ang := 0.0
			if o_ul >= 0 and o_kn >= 0:
				o_ang = acos(clampf(d0.dot((_gp(o_kn).origin - _gp(o_ul).origin).normalized()), -1.0, 1.0))
			# (who goes down on his knees or gets up from them, one leg after the other, has both out for a while: each of them
			# then carries what hangs on its own side, w_own below)
			var w_one := (1.0 - smoothstep(deg_to_rad(50.0), deg_to_rad(75.0), o_ang) if goes_round == null else 1.0) * smoothstep(0.35, 0.55, hip_r)
			var w_e := smoothstep(deg_to_rad(LEG_FOLLOW_A0), deg_to_rad(LEG_FOLLOW_A1), ang) * w_one
			if w_one <= 0.0 or ang < deg_to_rad(4.0):
				continue
			var sw_h := Vector3(d1.x - d0.x, 0.0, d1.z - d0.z)
			if sw_h.length_squared() < 1e-6:
				continue
			sw_h = sw_h.normalized()
			var q_sw := Quaternion(d0, d1)
			# the leg now, for the cloth laid on it: the thigh and shin, their lengths and their capsules' radii at each end
			var an_f := skeleton.find_bone(side + "Foot")
			var kn_p: Vector3 = _gp(kn_f).origin
			var th_len := hj.distance_to(kn_p)
			var sh_dir: Vector3 = ((_gp(an_f).origin - kn_p).normalized() if an_f >= 0 else d1)
			var sh_len: float = (_gp(an_f).origin.distance_to(kn_p) if an_f >= 0 else th_len)
			var th_r := [0.085 / size, 0.06 / size]
			var sh_r := [0.06 / size, 0.045 / size]
			for cp_f in _caps:
				if cp_f["a"] == ul_f and cp_f.get("pa") == null:
					th_r = [float(cp_f.get("ra", cp_f["r"])), float(cp_f.get("rb", cp_f["r"]))]
				elif cp_f["a"] == kn_f:
					sh_r = [float(cp_f.get("ra", cp_f["r"])), float(cp_f.get("rb", cp_f["r"]))]
			var hip_c: Vector3 = _gp(hi).origin
			var over_to := Vector3(hip_c.x - hj.x, 0.0, hip_c.z - hj.z).normalized() if goes_round != null else Vector3.ZERO
			# (a jacket's hem ends by the hips. Laid as far along the leg as it hung below the joint, it came up over the belt that it hangs
			# from, inside out, on somebody going down to a load: it lies as far along as it is long, from where its top is over the leg)
			var robe := smoothstep(LEG_SHORT.x / size, LEG_SHORT.y / size, hj.y - (tw_rig[tw_rig.size() - 1] as Vector3).y) if goes_round != null else 1.0
			var down_it := maxf(0.0, ((tw_rig[0] as Vector3) - hj).dot(d1))
			for k in range(1, tw.size()):
				down_it += float(ch["len"][k - 1])
				var out_h := Vector3((tw_rig[k] as Vector3).x - hip_c.x, 0.0, (tw_rig[k] as Vector3).z - hip_c.z)
				if out_h.length_squared() < 1e-6:
					continue
				# (what hangs before the thigh he kneels on stays there, and does not go up with the other: it bared the one, and
				# stayed caught behind it afterwards)
				var w_own := 1.0 - smoothstep(-0.25, 0.35, out_h.normalized().dot(over_to)) if goes_round != null else 1.0
				if w_own <= 0.0:
					continue
				# the chains the leg swings toward, and a little of their neighbours; more toward the hem than at the waist
				var w_b := w_own * smoothstep(-0.05, 0.75, out_h.normalized().dot(sw_h))    # (not the back: a share of a side kick drew the robe's back into the buttocks)
				var w_k := LEG_FOLLOW * w_e * w_b * lerpf(0.55, 1.0, float(k) / float(maxi(1, tw.size() - 1)))
				# (no more than 50 degrees of it: a knee brought up to the chest threw the strips beside the leg up and round
				# behind it, their insides to the eye. What the leg itself reaches is laid on it below; this is for the rest)
				w_k *= minf(1.0, deg_to_rad(50.0) / maxf(ang, 1e-3))
				if w_k > 0.001:
					tw[k] = hj + Quaternion.IDENTITY.slerp(q_sw, w_k) * ((tw[k] as Vector3) - hj)
					followed = true
				# ... and ON THE LEG (the owner, 2026-11-30: "follow the most superior surface of the leg at a certain radius
				# wherever that happens to be"): a point that hung in front of this leg is laid over its top. How far it hung
				# below the hip joint is how far along the leg it lies (thigh, then shin); how far to the side of the leg it
				# hung is how far round the leg it wraps from the top, and past the leg's side it hangs straight down from there
				var drop: float = hj.y - (tw_rig[k] as Vector3).y
				var o_r: Vector3 = (tw_rig[k] as Vector3) - (hj + d0 * drop)
				var front := o_r.dot(sw_h)
				# (the cloth at the leg's sides too, and a little behind them: it wraps over from there; only what hung
				# behind the leg stays under it)
				# The cloth is lifted as far as the leg's top has come up under where it hangs, from nothing as the knee first
				# reaches it (a wide ramp by the leg's angle left the knee through the robe's front in a kick's first instants,
				# and the cloth crumpled between hanging and lying on the leg); only a walk's stride is left out, the
				# collisions and the hull carry it (leg_lay_a0, a 14-degree ramp above it)
				var w_low := smoothstep(0.0, 0.06 / size, drop)
				if robe < 1.0:
					w_low = lerpf(1.0, w_low, robe)
				var w_top := w_own * w_one * w_low * smoothstep(-0.07 / size, 0.02 / size, front)
				if leg_lay_a0 > 0.0:
					w_top *= smoothstep(deg_to_rad(leg_lay_a0), deg_to_rad(leg_lay_a0 + LEG_LAY_SPAN), ang)
				if w_top > 0.001:
					# along the thigh only: what hung below the knee's reach hangs on from the knee, straight down (laid on along
					# the shin, a shin folded back under a raised knee took the cloth with it and crumpled the robe)
					var along: float = minf(drop if robe >= 1.0 else lerpf(down_it, maxf(drop, 0.0), robe), th_len)
					var past: float = maxf(0.0, drop - th_len)
					var ax_l: Vector3 = d1
					var q_l: Vector3 = hj + d1 * along
					# (each layer of cloth its own clearance: a robe's panel and the sheer skirt under it, laid at one radius,
					# lay in one another and the under one showed through in pale sheets)
					var r_l: float = lerpf(th_r[0], th_r[1], clampf(along / maxf(th_len, 1e-4), 0.0, 1.0)) + (LEG_RIDE + 0.022 * float(int(ch.get("layer", 0)))) / size
					var n_up := Vector3.UP - ax_l * ax_l.y
					if n_up.length_squared() < 0.02:          # a leg straight up: its top is the side toward the swing's back
						n_up = -sw_h - ax_l * (-sw_h).dot(ax_l)
					n_up = n_up.normalized()
					var side_h := Vector3.UP.cross(sw_h).normalized()
					var n_side := ax_l.cross(n_up).normalized()
					if n_side.dot(side_h) < 0.0:
						n_side = -n_side
					var lat_o := o_r.dot(side_h)
					var phi := lat_o / r_l
					var on_leg: Vector3
					if absf(phi) <= PI * 0.5:
						on_leg = q_l + (n_up * cos(phi) + n_side * sin(phi)) * r_l
					else:
						on_leg = q_l + n_side * (signf(phi) * r_l) + Vector3.DOWN * (absf(lat_o) - r_l * PI * 0.5)
					# how far the leg's top stands over the hanging point, measured up from the leg
					on_leg += Vector3.DOWN * past
					# not on a thigh raised past level (a knee brought up to the chest, a kick at the head): the cloth's top
					# is toward the body there, and the robe's front was turned up against the chest, its inside to the eye.
					# There the robe swings with the leg (the follow above) and the push keeps it off the limb
					w_top *= 1.0 - smoothstep(LEG_RIDE_Y0, LEG_RIDE_Y1, d1.y)
					var over := (on_leg - (tw_rig[k] as Vector3)).dot(n_up)
					w_top *= smoothstep(0.0, 0.05 / size, over) * smoothstep(0.02, 0.14, 1.0 + ax_l.y)
					tw[k] = (tw[k] as Vector3).lerp(on_leg, w_top)
					followed = true
		if followed:
			ch["tw_rig"] = tw_rig
		else:
			ch.erase("tw_rig")
	ch["tw"] = tw
	# the root joint where its point is
	skeleton.set_bone_pose_position(ch["bones"][0], _gp(ch["parent"]).affine_inverse() * (tw[0] as Vector3))
	return F


func _cloth_step(dt: float) -> void:
	var items := []
	for key in _cloth:
		if _cloth[key]["on"] and _cloth[key]["chains"].size():
			items.append(_cloth[key])
	if items.is_empty():
		return
	_chain_fresh = true                  # (the crowd tier hangs every chain anew after this. A prop taken up comes here too: hold)
	items.sort_custom(func(a, b): return int(a["chains"][0].get("layer", 0)) < int(b["chains"][0].get("layer", 0)))
	if spring_sim:
		var w0 := Vector3.ZERO
		for cm in skel.get("clips", []):
			if cm["name"] == _clip and cm.get("loop", true) and cm.has("root_speed"):
				w0 = -KChar._v(cm["root_speed"])
		_sim_step(dt, w0)
		return
	if dt < 0.0:                         # a still pose: the chains hang rigid
		for c in items:
			_place_chains(c, _in_clip())      # (the crowd's step had them as fitted)
			for ch in c["chains"]:
				for k in ch["bones"].size():
					skeleton.set_bone_pose_rotation(ch["bones"][k], ch["q0"] if k == 0 else Quaternion())
					if ch.has("rest"):               # (the step below sets each joint on its point)
						skeleton.set_bone_pose_position(ch["bones"][k], (ch["rest"][k] as Vector3) - (ch["rest"][k - 1] as Vector3) if k > 0 else (ch["pbind"] as Transform3D) * (ch["rest"][0] as Vector3))
			c["reset"] = true
			c["lap"] = 0.0
		return
	var W := []
	for cp in _caps:
		var nm := skeleton.get_bone_name(cp["a"])
		var is_leg := nm.contains("Leg") or nm.contains("Foot") or nm.contains("Toe")
		if "Arm" in String(skel["joints"][int(cp["a"])]["name"]) or (not _dg.is_empty() and cp.get("pa") == null and is_leg):
			continue                        # not the arms (an elbow at the waist pushed one chain of a cape out as a spike)
		var ends := _cap_ends(cp)
		var ra := float(cp.get("ra", cp["r"]))
		var rb := float(cp.get("rb", cp["r"]))
		W.append({"a": ends[0], "b": ends[1], "aBone": int(cp["a"]), "r": float(cp["r"]) + C_PAD / size, "r0": float(cp["r"]),
			"ra": ra, "rb": rb, "leg": is_leg, "seat": cp.get("pa") != null})
	# the seat's two upright capsules as one across the buttocks, for the chains (a skirt's point at the back between them
	# went out of one toward the other, sideways: the fold; clothStep in 50-figure.js)
	var seats := W.filter(func(e): return e.get("seat", false))
	if seats.size() == 2:
		W = W.filter(func(e): return not e.get("seat", false))
		W.append({"a": (seats[0]["a"] + seats[0]["b"]) * 0.5, "b": (seats[1]["a"] + seats[1]["b"]) * 0.5, "r": seats[0]["r"], "leg": false})
	# and the feet (_foot_ends), or digitigrade leg segments when worn
	if not _dg.is_empty():
		for di in 6:
			var ds := _digi_seg(di)
			if not ds.is_empty():
				var dr := maxf(float(ds["ra"]), float(ds["rb"]))
				W.append({"a": ds["a"], "b": ds["b"], "aBone": -1, "r": dr + C_PAD / size,
					"r0": 0.5 * (float(ds["ra"]) + float(ds["rb"])), "ra": ds["ra"], "rb": ds["rb"], "leg": true, "seat": false})
	else:
		for i in 2:
			var side: String = ["Left", "Right"][i]
			var fa := skeleton.find_bone(side + "Foot")
			var ft := skeleton.find_bone(side + "ToeBase")
			var sh := skeleton.find_bone(side + "Leg")
			var ul := skeleton.find_bone(side + "UpLeg")
			for cp in _caps:
				if cp["a"] == sh and cp["b"] == fa and ft >= 0:
					var fr := _foot_r(cp)
					var fe := _foot_ends(i, fr, _gp(fa).origin, _gp(ft).origin)
					W.append({"a": fe[0], "b": fe[1], "r": fr + C_PAD / size, "r0": fr, "ra": fr, "rb": fr, "leg": true, "seat": false})
					var th_w = null
					var sh_w = null
					for w in W:
						if w.get("aBone", -1) == ul:
							th_w = w
						elif w.get("aBone", -1) == sh:
							sh_w = w
					if th_w != null and sh_w != null and absf((sh_w["b"] as Vector3).y - (sh_w["a"] as Vector3).y) < 0.7 * (sh_w["a"] as Vector3).distance_to(sh_w["b"]):
						W.append({"a": (th_w["a"] + th_w["b"]) * 0.5, "b": (sh_w["a"] + sh_w["b"]) * 0.5, "r": float(sh_w["rb"]) + C_PAD / size, "r0": float(sh_w["rb"]), "leg": true, "seat": false})
	var ground := 0.008 - skeleton.position.y
	var wind := Vector3.ZERO
	for cm in skel.get("clips", []):
		if cm["name"] == _clip and cm.get("loop", true) and cm.has("root_speed"):
			wind = -KChar._v(cm["root_speed"])
	var grav := Vector3(0, -C_GRAV / size, 0)            # in the skeleton's units: a giant's are twice a metre
	# a body not upright in the world (on its back, over a carrier's shoulder: krator/party/kcaptives.gd): its chains fall
	# to the world's down, not to its feet, and there is no floor under its feet to keep them above
	var tilted := false
	if skeleton.is_inside_tree():
		var dn := skeleton.global_transform.basis.inverse() * Vector3.DOWN
		if dn.length() > 1e-6 and dn.normalized().y > -0.95:
			tilted = true
			grav = dn.normalized() * (C_GRAV / size)
			ground = -1e9
	var ht_up: Transform3D = _gp(_hips) * (_binds[_hips] as Transform3D) if _binds.has(_hips) else _gp(_hips)
	var hs_up := maxf(ht_up.basis.z.length(), 1e-6)
	var hu_y_up := ht_up.basis.y.y / hs_up
	var hm_up: float = ((_binds[_hips] as Transform3D).affine_inverse().origin.y if _binds.has(_hips) else skeleton.get_bone_global_rest(_hips).origin.y)
	var hip_r_up := (_gp(_hips).origin.y + skeleton.position.y / size) / maxf(hm_up, 0.3)
	var up_body := hu_y_up > 0.55 and hip_r_up > 0.60
	# (a captive on the planks or the floor: its cloth lies round it, within the bars, as kchar_sit.gd has it; no lap)
	var round_it: KCharSit = _sits if _sits != null and _sits.lies_round() and not tilted else null
	# (who goes down on his knees or gets up from them has both thighs out as one who sits, and no bench under him: his
	# skirts jumped half a metre up to it for a tenth of a second)
	var kneels := goes_round != null
	var lap := _lap_frame(INF if tilted or round_it != null or kneels else hip_r_up, _down > 0.0)
	var on_lap := 0                     # how many garments lie on the lap so far, the lowest first
	for c in items:
		_place_chains(c, _in_clip())
		var anew := []
		for ch in c["chains"]:
			_rigid(ch)
		if round_it != null:
			round_it.lay(self, c, W, ground)
		for ch in c["chains"]:
			if c["reset"] or ch["x"].size() != ch["p"].size() or (ch["tw"][0] - ch["x"][0]).length() > 0.4:
				ch["x"] = ch["tw"].duplicate()
				ch["xp"] = ch["tw"].duplicate()
				anew.append(ch)
		if round_it == null:
			_ease_follow(c)
		c["laid"] = _lay_lap(c, lap, on_lap, ground)
		if c["laid"]:
			on_lap += 1
			for ch in anew:
				ch["x"] = ch["tw"].duplicate()
				ch["xp"] = ch["tw"].duplicate()
		c["lap"] = move_toward(float(c.get("lap", 0.0)), 1.0 if c["laid"] else 0.0, 1.0 if c["reset"] or not cloth else dt * 6.0)
		c["reset"] = false
	var seated := {} if tilted or kneels else _seated_shelf()
	var max_step := 0.07 / size
	# cloth off: no swing; each frame starts from the rigid rest and only the collisions move the chains
	_cacc = minf(_cacc + dt, 4 * C_STEP) if cloth else C_STEP
	var h := C_STEP
	while _cacc >= h:
		_cacc -= h
		for c in items:
			for ch in c["chains"]:
				var kS := 1.0 - pow(1.0 - float(ch["stiff"]), h * 60.0)
				var x: Array = ch["x"]
				var xp: Array = ch["xp"]
				if not cloth:
					for k in x.size():
						x[k] = ch["tw"][k]
						xp[k] = ch["tw"][k]
					continue
				x[0] = ch["tw"][0]
				xp[0] = ch["tw"][0]
				for k in range(1, x.size()):
					var v: Vector3 = x[k] - xp[k]
					var vl := v.length()
					if vl > max_step:
						v *= max_step / vl
					var acc: Vector3 = (wind * h - v) * (C_DRAG * h) + grav * h * h
					xp[k] = x[k]
					var nx: Vector3 = x[k] + v * (1.0 - C_DAMP) + acc
					x[k] = nx.lerp(ch["tw"][k], kS)
					if ch["laid"]:
						x[k].y = maxf(x[k].y, ground + LAP_FLOOR / size)
		for c in items:
			# (a garment laid on the lap lies where its targets are, clear of the legs: no layer pushed out from the body's upright
			# axis, no seat's shelf, no strip held to hang straight, and its strips as far apart as the lap spreads them)
			var down_lap: bool = c["laid"]
			for it in 2:
				if up_body and not down_lap:
					_layered(c, items)
				for ch in c["chains"]:
					_keep_len(ch)
				for r in c["ring"]:
					var xa: Array = r[0]["x"]
					var xb: Array = r[1]["x"]
					var k: int = r[2]
					var d: float = (xa[k] - xb[k]).length()
					var lo: float = r[3] * 0.6
					var hi: float = r[3] * 1.2
					if down_lap:
						var dt_r: float = (r[0]["tw"][k] as Vector3).distance_to(r[1]["tw"][k])
						lo = minf(lo, dt_r)
						hi = maxf(hi, dt_r)
					if d > hi or (d < lo and d > 1e-6):
						var want := hi if d > hi else lo
						var mv: Vector3 = (xb[k] - xa[k]) * ((d - want) / d * 0.5)
						xa[k] += mv
						xb[k] -= mv
				for ch in c["chains"]:
					if not ch["laid"]:
						_collide(ch, W, ground, up_body, seated)
			for ch in c["chains"]:
				_keep_len(ch)
				if ch["laid"]:
					continue
				_collide(ch, W, ground, up_body, seated)
				var x: Array = ch["x"]
				var tw_arr: Array = ch["tw"]
				var p_arr: Array = ch["p"]
				if not tilted and tw_arr.size() > 1 and ((tw_arr[0] as Vector3).y - (tw_arr[tw_arr.size() - 1] as Vector3).y) > 0.45 * (p_arr[0] as Vector3).distance_to(p_arr[p_arr.size() - 1]):
					for k in range(x.size() - 2, 0, -1):
						if (x[k] as Vector3).y < (x[k + 1] as Vector3).y + 0.015:
							var p: Vector3 = x[k]
							p.y = minf((x[k - 1] as Vector3).y - 0.01, (x[k + 1] as Vector3).y + 0.015)
							x[k] = p
				_collide(ch, W, ground, up_body, seated)
			for r in c["ring"]:
				var xa: Array = r[0]["x"]
				var xb: Array = r[1]["x"]
				var k: int = r[2]
				var d: float = (xa[k] - xb[k]).length()
				var lo: float = r[3] * 0.6
				var hi: float = r[3] * 1.2
				if down_lap:
					var dt_r: float = (r[0]["tw"][k] as Vector3).distance_to(r[1]["tw"][k])
					lo = minf(lo, dt_r)
					hi = maxf(hi, dt_r)
				if d > hi or (d < lo and d > 1e-6):
					var want := hi if d > hi else lo
					var mv: Vector3 = (xb[k] - xa[k]) * ((d - want) / d * 0.5)
					xa[k] += mv
					xb[k] -= mv
			# the capsules once more after the ring: a neighbour round the skirt pulled a point back into the thigh the
			# last collide had cleared (clothStep in 50-figure.js; Stage 8 round 6)
			for ch in c["chains"]:
				if not ch["laid"]:
					_collide(ch, W, ground, up_body, seated)
			if up_body and not down_lap:
				_layered(c, items)
	for c in items:
		for ch in c["chains"]:
			var lies: bool = round_it != null and not (ch["round"] as PackedVector3Array).is_empty()
			if lies:                     # (where it was laid)
				ch["x"] = (ch["tw"] as Array).duplicate()
				ch["xp"] = (ch["tw"] as Array).duplicate()
			_chain_pose(ch, _rigid(ch), round_it.k if lies else -1.0)


## a chain's joints set on its points (ch.x); M: what carries its rest (_rigid). round_k: how much of it lies round one who sits on
## the floor (KCharSit.lay; less than 0: it does not): there it bends from how it hangs on one who stands
func _chain_pose(ch: Dictionary, M: Transform3D, round_k := -1.0) -> void:
	var rq := M.basis.get_rotation_quaternion()
	var prev := _gp(ch["parent"]).basis.get_rotation_quaternion()
	var bones: Array = ch["bones"]
	if round_k >= 0.0:
		rq = rq.slerp((ch["turn"] as Basis).get_rotation_quaternion(), smoothstep(0.0, 1.0, round_k))
	for k in bones.size():
		var tw_r: Array = ch.get("tw_rig", ch["tw"])      # (before the leg follow: the joints' rest way under M)
		var r0: Vector3 = (tw_r[k + 1] - tw_r[k]).normalized() if round_k < 0.0 else rq * ((ch["p"][k + 1] as Vector3) - (ch["p"][k] as Vector3)).normalized()
		var r1: Vector3 = (ch["x"][k + 1] - ch["x"][k]).normalized()
		var wq := (Quaternion(r0, r1) if r0.dot(r1) < 0.99999 else Quaternion()) * rq
		skeleton.set_bone_pose_rotation(bones[k], (prev.inverse() * wq).normalized())
		# the joint where its point is (clothStep in 50-figure.js): its rest offset turned by this frame left it up to
		# 30 cm off on the man at an idle, each joint a step: the skirts' staircase
		# (a stretched segment gives a third of the stretch to the joint: all of it fell in the blend under the joint)
		if k > 0:
			var dv: Vector3 = (ch["x"][k] as Vector3) - (ch["x"][k - 1] as Vector3)
			var dk := dv.length()
			var lk: float = ch["len"][k - 1]
			if dk > lk and round_k < 0.0:
				dv *= (lk + (0.5 if int(ch.get("layer", 0)) > 0 else 0.35) * (dk - lk)) / dk
			skeleton.set_bone_pose_position(bones[k], prev.inverse() * dv)
		prev = wq


# ---- a lap: what hangs from the hips, on a seated body ----
# A robe's or a coat's rest hangs straight down from the hips, and seated both thighs are out level under it: its targets
# ran down through them and the seat. The stiffness drew each point of the front an eighth of the way there every step, the
# collisions and the seat's shelf (_seated_shelf) threw it back out on top, _keep_len stretched the strip to its length
# again, and it settled folded back and forth across the lap: ragged wings for a hem, their dark inside to the eye
# (Skyroost's elders, 2026-12-24; the leg follow in _rigid is for one raised leg only). Seated, the garment is instead the
# tube it hangs in, bent at the hips and again at the knees, as a coat sat down in is: its front along the top of the
# thighs, over the knees and straight down before the shins; its sides along the thighs' outer sides; its back under them, sat
# on. The section across both thighs is flat between their tops (and their undersides) and round over their outer sides, and
# each strip keeps its own share of the way round it; along it, the strip's points lie its own segments apart, so nothing
# is left over to fold. It lies so or it hangs: half way between the two is inside the thigh, and the cloth's own step
# smooths the change
static var cloth_lap := true             # false: hung as it was (a probe's switch)
const LAP_A0 := 45.0                     # degrees both thighs are up from hanging: none of a seat
const LAP_A1 := 66.0                     # and all of one
const LAP_ON := 0.6                      # how much of a seat it takes to lay the lap (thighs at 57 degrees),
const LAP_OFF := 0.3                     # and how little to take it off again (52)
const LAP_EASE := 0.045                  # metres the cloth on a lap lies off the bare leg's capsule: what the leg wears, and the push's band
const LAP_EASE_HIP := 0.02               # and at the hip joint, where the capsule is wider than the thigh
const LAP_LAYER := 0.02                  # and this more for each garment worn over another there
const LAP_SAG := 0.03                    # how far it hangs between the thighs, at most
const LAP_SHORT := 0.06                  # what ends higher than this under the hips does not come down to a lap
const LAP_RUN := 0.07                    # how far a hem runs out along the ground as it is,
const LAP_RUN_MORE := 0.11               # and at most how much farther, gathered
const LAP_TUCK := 0.14                   # how far under the knees a coat's hem may be and its back still be sat on whole
const LAP_FLOOR := 0.024                 # how far off the ground its strips lie there: the cloth between two of them dips by up to 2 cm


var _lapped := false                     # the body sits and what hangs from its hips lies on its lap (_lap_frame)
var _lap_eases := false                  # the crowd's step: some of it is still turning to where it lies, or hangs again (_links_ease)
var _links_at := PackedVector3Array()    # and where it has put each link (_links_put)


## the lap of a body that sits (on a seat, or on the ground, cross-legged or not), in the skeleton's space; {} for one that
## stands, rides, squats, leaps or lies down. hip_r: its hips' height, 1 as it stands; down: it sits on the ground, or is on its
## way there or up from there (then it is no squat it goes through)
func _lap_frame(hip_r: float, down := false) -> Dictionary:
	var was := _lapped
	_lapped = false
	if not cloth_lap or not _dg.is_empty() or hip_r > 0.88:
		return {}
	var ul := [skeleton.find_bone("LeftUpLeg"), skeleton.find_bone("RightUpLeg")]
	var kn := [skeleton.find_bone("LeftLeg"), skeleton.find_bone("RightLeg")]
	var an := [skeleton.find_bone("LeftFoot"), skeleton.find_bone("RightFoot")]
	var sp := skeleton.find_bone(TUCK_UP)
	if sp < 0 or ul[0] < 0 or ul[1] < 0 or kn[0] < 0 or kn[1] < 0 or an[0] < 0 or an[1] < 0:
		return {}
	var H := [_gp(ul[0]).origin, _gp(ul[1]).origin]
	var K := [_gp(kn[0]).origin, _gp(kn[1]).origin]
	var A := [_gp(an[0]).origin, _gp(an[1]).origin]
	var L: float = 0.5 * ((H[0] as Vector3).distance_to(K[0]) + (H[1] as Vector3).distance_to(K[1]))
	if L < 1e-3:
		return {}
	var D := [((K[0] as Vector3) - H[0]).normalized(), ((K[1] as Vector3) - H[1]).normalized()]
	var ang := minf(acos(clampf(-(D[0] as Vector3).y, -1.0, 1.0)), acos(clampf(-(D[1] as Vector3).y, -1.0, 1.0)))
	var w := smoothstep(deg_to_rad(LAP_A0), deg_to_rad(LAP_A1), ang)
	if w <= 0.0:
		return {}
	var hip := _gp(_hips).origin
	var chest := _gp(sp).origin - hip
	# the thighs out together, not astride; the trunk up; the hips down
	w *= smoothstep(0.0, 0.18, (D[0] as Vector3).dot(D[1])) * smoothstep(0.35, 0.52, chest.normalized().y)
	w *= 1.0 - smoothstep(0.78, 0.88, hip_r)
	var on_ground := down or hip_r < 0.4
	var fwd: Vector3 = (D[0] as Vector3) + (D[1] as Vector3)
	fwd.y = 0.0
	if fwd.length_squared() < 1e-4:
		return {}
	fwd = fwd.normalized()
	# and sat: on the ground, or with the body's weight behind its heels, where only a seat holds it. (One who squats or crouches
	# has it over the feet, and the back of the coat hangs free there. By how far out the feet are, a woman on a chair with
	# hers drawn in under it stood up, and a crouched walk sat down for a step.) In thigh lengths before the hips: over every
	# clip a seat's weight is 0.18 or more behind the heels, a crouch's 0.14 at most
	var at_k: float = (((K[0] as Vector3) + (K[1] as Vector3)) * 0.5 - hip).dot(fwd) / L
	var at_a: float = (((A[0] as Vector3) + (A[1] as Vector3)) * 0.5 - hip).dot(fwd) / L
	var weight := 0.68 * chest.dot(fwd) / L + 0.09 * at_k + 0.06 * (at_k + at_a)      # trunk, head and arms; thighs; shins and feet
	w *= maxf(smoothstep(0.08, 0.2, at_a - 0.1 - weight), 1.0 if down else 1.0 - smoothstep(0.28, 0.36, hip_r))
	if w < (LAP_OFF if was else LAP_ON):
		return {}
	_lapped = true
	# the legs' radii (both alike): at the hip, at the knee
	var ra := 0.12 / size
	var rk := 0.085 / size
	# what of the legs lies on the ground before one who sits there: the shins, the feet, and the fold between shin and thigh
	var low := []
	for cp in _caps:
		if cp.get("pa") != null:
			continue
		if int(cp["a"]) == int(ul[0]):
			ra = float(cp["ra"])
		elif int(cp["a"]) == int(kn[0]):
			rk = float(cp["ra"])
		var i := kn.find(int(cp["a"]))
		if i >= 0 and on_ground:
			var rf := _foot_r(cp)
			var ft := _foot_ends(i, rf, A[i], _gp(skeleton.find_bone(["LeftToeBase", "RightToeBase"][i])).origin)
			low.append({"a": K[i], "b": A[i], "r": float(cp["r"])})
			low.append({"a": ft[0], "b": ft[1], "r": rf})
			low.append({"a": (H[i] + K[i]) * 0.5, "b": (K[i] + A[i]) * 0.5, "r": float(cp["rb"])})
	var o: Vector3 = (H[0] as Vector3) - (H[1] as Vector3)
	var mid_d: Vector3 = (((K[0] as Vector3) + (K[1] as Vector3)) - ((H[0] as Vector3) + (H[1] as Vector3))).normalized()
	# up off the lap, square to it; and each thigh's outer side
	var n := mid_d.cross((o - mid_d * o.dot(mid_d)).normalized()).normalized()
	var O := []
	var S := []
	for i in 2:
		var ds: Vector3 = D[i]
		var ni := (n - ds * n.dot(ds)).normalized()
		O.append(ni.cross(ds).normalized() * (1.0 if i == 0 else -1.0))
		S.append(((A[i] as Vector3) - K[i]).normalized())
	# the frame a garment hangs in from the hips: upright, turned the way they face (not the way the thighs go: crossed, those
	# point well to one side, and strips laid out along the ground by them each dipped one edge under it)
	var ht := _gp(_hips) * (_binds[_hips] as Transform3D) if _binds.has(_hips) else _gp(_hips)
	var yaw := Basis(Vector3.UP, atan2(ht.basis.z.x, ht.basis.z.z))
	var hm0: Vector3 = (_binds[_hips] as Transform3D).affine_inverse().origin if _binds.has(_hips) else skeleton.get_bone_global_rest(_hips).origin
	var knee_y: float = (_binds[kn[0]] as Transform3D).affine_inverse().origin.y if _binds.has(kn[0]) else skeleton.get_bone_global_rest(kn[0]).origin.y
	# (a boat's side, which the cloth keeps within: seat_clearance, as _seated_shelf)
	var sc := _seat_given()
	var side: Vector3 = sc.get("outboard_dir", Vector3.ZERO)
	side.y = 0.0
	return {"H": H, "K": K, "D": D, "S": S, "O": O, "n": n, "mid": mid_d, "L": L, "ra": ra, "rk": rk,
		"F": Transform3D(yaw, hip - yaw * hm0), "hy": hm0.y, "knee": knee_y, "ground": on_ground, "low": low,
		"hip": hip, "side": side.normalized(), "side_max": float(sc.get("outboard_max", INF)) / size}


## a garment laid on the lap: each hanging strip's targets (ch.tw) moved there, its points its own segments apart along the
## way it takes (_lap_path). rank: how many garments lie under it there; ground: the floor's height. ch.laid: whether that strip
## was (not a cape's, hung from the shoulders: they fall behind the seat as they did). true: some were
func _lay_lap(c: Dictionary, lap: Dictionary, rank: int, ground: float) -> bool:
	var laid := false
	for ch in c["chains"]:
		ch["laid"] = false
		var P: Array = ch["p"]
		var np := P.size()
		if lap.is_empty() or ch["whole"] or np < 2:
			continue
		var hy: float = lap["hy"]
		if (P[0] as Vector3).y > hy + 0.34 / size or (P[np - 1] as Vector3).y > hy - LAP_SHORT / size:
			continue
		var tw: Array = ch["tw"]
		var ln: Array = ch["len"]
		var path := _lap_path(ch, lap, rank, ground + LAP_FLOOR / size)
		var bend: int = ch["bend"]
		var tuck := 1.0 if bend == 0 or lap["ground"] else _lap_tuck(path, bend, ln, (float(lap["knee"]) - (P[np - 1] as Vector3).y) * size)
		var seg := 0
		var at := path[0]
		for k in range(1, np):
			var lk: float = float(ln[k - 1]) * (1.0 if seg < bend else tuck)
			# round the seat (as far as the way's point `bend`) the way itself is measured: a short first segment reached across
			# that turn, straight forward under the thighs, or did not, by a few mm: one strip hung out alone behind the calves
			while seg < bend and path[seg + 1].distance_to(at) < lk:
				lk -= path[seg + 1].distance_to(at)
				seg += 1
				at = path[seg]
				if seg == bend:
					lk *= tuck
			if seg < bend:
				at = at.move_toward(path[seg + 1], lk)
				tw[k] = at
				continue
			var prev := at
			while seg < path.size() - 2 and path[seg + 1].distance_to(prev) < lk:
				seg += 1
				at = path[seg]
			# where the way leaves the ball a segment's length round the last point
			var d := path[seg + 1] - at
			var v := at - prev
			var A := maxf(d.length_squared(), 1e-9)
			var B := d.dot(v)
			at += d * ((-B + sqrt(maxf(0.0, B * B - A * (v.length_squared() - lk * lk)))) / A)
			tw[k] = at
		ch["laid"] = true
		laid = true
		if lap["ground"]:
			_lap_gather(tw, path, size)
		var side: Vector3 = lap["side"]
		if side != Vector3.ZERO:
			for k in range(1, np):
				tw[k] = (tw[k] as Vector3) - side * maxf(0.0, ((tw[k] as Vector3) - (lap["hip"] as Vector3)).dot(side) - float(lap["side_max"]))
		# (the lengths _keep_len keeps: its own, but where it is gathered or held in by a boat's side)
		var ll := []
		for k in range(1, np):
			ll.append((tw[k] as Vector3).distance_to(tw[k - 1]))
		ch["ll"] = ll
	# (one who sits on the ground sits a finger or two into it, and the seat of the coat with them)
	c["floor"] = ground + 0.004 / size if laid and lap["ground"] else -1e9
	return laid


## how much shorter the part of a side or back strip under the thighs is laid. A coat to the knees or a hand under them (below:
## how far its hem is under them, in metres) is sat on whole: what was left over of its back hung down alone behind the calves,
## the dark inside to the front. The back of a longer one falls over the seat's edge
static func _lap_tuck(path: PackedVector3Array, bend: int, ln: Array, below: float) -> float:
	var sb := 0.0                            # along the way, to the end of the turn round the seat,
	var sc := 0.0                            # and to the edge of the seat, under the knee
	for k in range(1, path.size() - 1):
		sc += path[k].distance_to(path[k - 1])
		if k == bend:
			sb = sc
	var l := 0.0
	for v: float in ln:
		l += v
	var h := l - sc
	return (sc - sb + h * smoothstep(LAP_TUCK, LAP_TUCK + 0.12, below)) / (l - sb) if h > 0.0 and sc > sb else 1.0


## what of a strip lies out along the ground (the last leg of its way) gathered up, a long robe's more than a coat's: cloth is
## no wider than it is, and spread at its full length an ankle robe lay in a disc two metres across
static func _lap_gather(tw: Array, path: PackedVector3Array, sz: float) -> void:
	var at := path[path.size() - 2]
	var out := (path[path.size() - 1] - at).normalized()
	var run := ((tw[tw.size() - 1] as Vector3) - at).dot(out)
	var r0 := LAP_RUN / sz
	if run <= r0:
		return
	var w := LAP_RUN_MORE / sz
	var g := (r0 + w * (1.0 - exp((r0 - run) / w))) / run
	for k in range(1, tw.size()):
		var s := ((tw[k] as Vector3) - at).dot(out)
		if s > 0.0 and absf((tw[k] as Vector3).y - at.y) < 1e-3 / sz:
			tw[k] = at + out * (s * g)


## the lap of a figure stepped as a crowd's (_chains_lap): each strip set on its joints where the full step lets it settle.
## true: some lie so (ch.laid)
func _lap_crowd(lap: Dictionary, floor_y: float) -> bool:
	if lap.is_empty():
		return false
	var items := []
	for key in _cloth:
		if _cloth[key]["on"] and _cloth[key]["chains"].size():
			items.append(_cloth[key])
	items.sort_custom(func(a, b): return int(a["chains"][0].get("layer", 0)) < int(b["chains"][0].get("layer", 0)))
	var on_lap := 0
	for c in items:
		_place_chains(c, false)              # (what a lap is measured from is as fitted, not as the posture bends it)
		var M := []
		var hung := []                       # where the strips hang, from which their joints' turns are measured (_chain_pose)
		for ch in c["chains"]:
			M.append(_rigid(ch))
			hung.append((ch["tw"] as Array).duplicate())
		c["laid"] = _lay_lap(c, lap, on_lap, floor_y)
		on_lap += int(c["laid"])
		for k in M.size():
			var ch: Dictionary = c["chains"][k]
			if ch["laid"]:
				ch["x"] = ch["tw"]
				ch["tw"] = hung[k]
				skeleton.set_bone_pose_position(ch["bones"][0], (ch["pbind"] as Transform3D) * (ch["p"][0] as Vector3))
				_chain_pose(ch, M[k])
	return on_lap > 0


## the way a hanging strip takes from its top over a lap: down the hip (one at the front goes straight onto the thigh), along
## the thigh at its share of the way round the section, over the knee, and down; on the floor, out along that. ch.bend: the
## last of its points round the seat, for a strip of the side or the back (0: of the front)
func _lap_path(ch: Dictionary, lap: Dictionary, rank: int, floor_y: float) -> PackedVector3Array:
	var low: Array = lap["low"]
	var H: Array = lap["H"]
	var K: Array = lap["K"]
	var L: float = lap["L"]
	var n: Vector3 = lap["n"]
	var dm: Vector3 = lap["mid"]
	var worn := LAP_LAYER * float(rank) / size
	var P: Array = ch["p"]
	var top: Vector3 = ch["tw"][0]
	var hem: Vector3 = P[P.size() - 1]
	var az := atan2(hem.x, hem.z)            # round the body from the front, + to its left
	var q := absf(az) / PI
	var i := 0 if az >= 0.0 else 1
	var hj: Vector3 = H[i]
	var kj: Vector3 = K[i]
	var hm: Vector3 = ((H[0] as Vector3) + (H[1] as Vector3)) * 0.5
	var km: Vector3 = ((K[0] as Vector3) + (K[1] as Vector3)) * 0.5
	var ds: Vector3 = lap["D"][i]
	var os: Vector3 = lap["O"][i]
	var r_hip: float = float(lap["ra"]) + LAP_EASE_HIP / size + worn
	var r_kn: float = float(lap["rk"]) + LAP_EASE / size + worn
	# round the section across both thighs, from the middle of its top to the middle of its bottom: this strip's place at the
	# knees, how far out toward its leg (tau, 1 over the leg), how high off the leg's middle (f) and how far out past it (g)
	var a1 := kj.distance_to(km)
	var u1 := q * (2.0 * a1 + PI * r_kn)
	var tau1 := 1.0
	var f1 := 0.0
	var g1 := 0.0
	if u1 <= a1:
		tau1 = u1 / a1
		f1 = r_kn - minf(LAP_SAG / size, 0.3 * maxf(0.0, a1 - 0.8 * r_kn)) * (1.0 - tau1) * (1.0 - tau1)
	elif u1 < a1 + PI * r_kn:
		var ph := (u1 - a1) / r_kn
		f1 = r_kn * cos(ph)
		g1 = r_kn * sin(ph)
	else:
		tau1 = clampf((2.0 * a1 + PI * r_kn - u1) / a1, 0.0, 1.0)
		f1 = -r_kn
	var over := f1 > 0.0
	var k1: Vector3 = km.lerp(kj, tau1) + os * g1
	var d1: Vector3 = dm.lerp(ds, tau1).normalized()
	# the way it falls past the knee: straight down, but along the shin where that comes out before it (or, at the back,
	# goes in behind it)
	var sh: Vector3 = (((lap["S"][0] as Vector3) + (lap["S"][1] as Vector3)) * 0.5).lerp(lap["S"][i] as Vector3, tau1)
	var dh := Vector3(d1.x, 0.0, d1.z)
	dh = dh.normalized() if dh.length_squared() > 1e-6 else Vector3(0, 0, 1)
	var tn := clampf(sh.dot(dh) / maxf(0.25, -sh.y), -1.2, 1.2)
	var cf := clampf(f1 / r_kn, -1.0, 1.0)
	var e := (Vector3.DOWN + dh * (cf * maxf(tn, 0.0) if over else -cf * minf(tn, 0.0))).normalized()
	var n1 := (n - d1 * n.dot(d1)).normalized()
	var beta := clampf(atan2(-e.dot(n1), e.dot(d1)), 0.0, 2.6)
	var s_end := L if over else L + f1 * tan(minf(beta, 1.9) * 0.5)      # (the inner side of the bend turns before the knee)
	var lie := (LAP_EASE + 0.01) / size + worn       # what lies on the ground lies this far off the shins and feet under it
	var path := PackedVector3Array([top])
	var from := top
	ch["bend"] = 0
	if over:
		# one hung from higher up (a robe's front, from the chest) hangs down to the lap first
		var ty := -1e9
		for j in 2:
			ty = maxf(ty, _capsule_top(from, H[j], K[j], r_hip, r_kn))
		if from.y > ty + 0.05 / size and ty > -1e8:
			from.y = ty + 0.02 / size
			path.append(from)
	else:
		# the side's and the back's strips hang from the hips in the shape they were fitted in, round the seat, to where they
		# go in under the thigh, or to the floor
		var yb: float = floor_y if lap["ground"] else _lap_at(0.0, q, hj, kj, hm, km, n, os, r_hip, r_kn).y
		var F: Transform3D = lap["F"]
		var hy: float = lap["hy"]
		var off0: Vector3 = top - F * (P[0] as Vector3)
		var y0: float = (P[0] as Vector3).y
		# (its top is off that shape, where the trunk leans or the pelvis has turned: one hung from a hand over the hips is back in
		# it by the time it is down to them; one hung from lower rides the pelvis, down and in under the seat, and keeps as far
		# off it all the way: brought back, it doubled back 9 cm behind the seat and came out as a dark fold)
		var back := clampf((y0 - hy) * size / 0.1, 0.0, 1.0)
		var y1 := minf(hy, y0 - 0.1 / size)
		for k in range(1, P.size()):
			var pk: Vector3 = P[k]
			var at := F * pk + off0 * (1.0 - back * (1.0 - clampf((pk.y - y1) / (y0 - y1), 0.0, 1.0)))
			var last := at.y <= yb
			if last:
				at = from.lerp(at, clampf((from.y - yb) / maxf(1e-5, from.y - at.y), 0.0, 1.0))
			from = at
			path.append(_off_capsule(at, hj, kj, r_hip, r_kn))
			if last:
				break
		ch["bend"] = path.size() - 1
		if lap["ground"]:
			# and lie on that, spread round: sat on, they came out from under again here and there, each its own way
			for k in range(1, path.size()):
				path[k] = _lap_lift(path[k], low, lie, floor_y)
			path.append(Vector3(from.x, floor_y, from.z))
			path.append(path[path.size() - 1] + _lap_out(from, hm, km, F.basis * Vector3(sin(az), 0.0, cos(az))) * 1.6 / size)
			return path
	# along the thigh, from where it comes onto it: what it stands off its place there is gone over the next hand or two
	var s := clampf((from - hm.lerp(hj, tau1)).dot(d1), -0.16 / size, L * 0.9)
	var off := from - _lap_at(s / L, q, hj, kj, hm, km, n, os, r_hip, r_kn)
	var sb := clampf(off.length() * 1.6, 0.06 / size, 0.34 / size)
	var st := 0.045 / size
	var s0 := s
	while s < s_end - st * 0.5:
		s = minf(s + st, s_end)
		var p := _lap_at(s / L, q, hj, kj, hm, km, n, os, r_hip, r_kn) + off * (1.0 - smoothstep(0.0, sb, s - s0))
		for j in 2:
			p = _off_capsule(p, H[j], K[j], r_hip - 0.003 / size, r_kn - 0.003 / size)
		path.append(p)
	# over the knee, round it, and down (the underside's turn is the corner itself)
	if over:
		for j in range(1, 5):
			var psi := beta * float(j) / 4.0
			path.append(k1 + (n1 * cos(psi) + d1 * sin(psi)) * f1)
	var last_p := path[path.size() - 1]
	var fall := 1.6 / size
	if not lap["ground"]:
		path.append(last_p + e * fall)
		return path
	# on the ground: down over the shins and the feet that lie before it, out past them, down to the floor, and out along that
	var fl := _lap_out(last_p, hm, km, dh)
	for k in range(1, path.size()):
		path[k] = _lap_lift(path[k], low, lie, floor_y)
	last_p = path[path.size() - 1]
	for j in 22:
		if last_p.y <= floor_y + 1e-4:
			break
		var p := _lap_lift(last_p + e * st, low, lie, floor_y)
		if p.y > last_p.y - 0.3 * st:
			p = last_p + fl * st
			p.y = last_p.y - 1.5 * st
			p = _lap_lift(p, low, lie, floor_y)
		path.append(p)
		last_p = p
	path.append(Vector3(last_p.x, floor_y, last_p.z))
	path.append(path[path.size() - 1] + _lap_out(last_p, hm, km, fl) * fall)
	return path


## which way the hem runs from p along the ground: out from the middle of the lap, every strip from the same point, so that no
## two cross (at a turned-out knee the one over it ran back past its neighbour from the hip, and the cloth between lay inside out)
static func _lap_out(p: Vector3, hm: Vector3, km: Vector3, els: Vector3) -> Vector3:
	var o := p - (hm + km) * 0.5
	o.y = 0.0
	return o.normalized() if o.length_squared() > 1e-4 else els


## p lifted off the floor and over the limbs under it (low: capsules), lie metres clear of them
static func _lap_lift(p: Vector3, low: Array, lie: float, floor_y: float) -> Vector3:
	var y := maxf(p.y, floor_y)
	for cp in low:
		var r: float = float(cp["r"]) + lie
		y = maxf(y, _capsule_top(p, cp["a"], cp["b"], r, r))
	return Vector3(p.x, y, p.z)


## a strip's place on the section across both thighs, sg of the way from the hip joints to the knees
static func _lap_at(sg: float, q: float, hj: Vector3, kj: Vector3, hm: Vector3, km: Vector3, n: Vector3, os: Vector3, r_hip: float, r_kn: float) -> Vector3:
	var hs := hj.lerp(kj, sg)
	var ms := hm.lerp(km, sg)
	var a := maxf(hs.distance_to(ms), 1e-5)
	var r := lerpf(r_hip, r_kn, clampf(sg, 0.0, 1.0))
	var u := q * (2.0 * a + PI * r)
	if u <= a:
		var ta := u / a
		return ms.lerp(hs, ta) + n * (r - minf(0.35 * r, 0.3 * maxf(0.0, a - 0.8 * r)) * (1.0 - ta) * (1.0 - ta) * clampf(sg, 0.0, 1.0))
	if u < a + PI * r:
		var fi := (u - a) / r
		return hs + n * (r * cos(fi)) + os * (r * sin(fi))
	return ms.lerp(hs, clampf((2.0 * a + PI * r - u) / a, 0.0, 1.0)) - n * r


## p moved straight out of a tapering capsule
static func _off_capsule(p: Vector3, a: Vector3, b: Vector3, ra: float, rb: float) -> Vector3:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(1e-9, ab.length_squared()), 0.0, 1.0)
	var v := p - (a + ab * t)
	var r := lerpf(ra, rb, t)
	var l2 := v.length_squared()
	return p - v + v * (r / sqrt(l2)) if l2 < r * r and l2 > 1e-8 else p


## how high a tapering capsule's top stands over or under p (-1e9: p is beside it)
static func _capsule_top(p: Vector3, a: Vector3, b: Vector3, ra: float, rb: float) -> float:
	var ab := b - a
	var h2 := ab.x * ab.x + ab.z * ab.z
	var t := clampf(((p.x - a.x) * ab.x + (p.z - a.z) * ab.z) / h2, 0.0, 1.0) if h2 > 1e-8 else (1.0 if ab.y > 0.0 else 0.0)
	var c := a + ab * t
	var r := lerpf(ra, rb, t)
	var d2 := (p.x - c.x) * (p.x - c.x) + (p.z - c.z) * (p.z - c.z)
	return c.y + sqrt(r * r - d2) if d2 < r * r else -1e9


## the seat its host has told it of (seat_clearance, or a meta of that name); {}: none
func _seat_given() -> Dictionary:
	if seat_clearance.is_empty() and has_meta("seat_clearance") and get_meta("seat_clearance") is Dictionary:
		return get_meta("seat_clearance")
	return seat_clearance


func _sits_in_clip() -> bool:
	var clip_lc := _clip.to_lower()
	return clip_lc.contains("sit") or clip_lc.contains("row") or clip_lc.contains("bench") or clip_lc.contains("seat")


func _seated_shelf() -> Dictionary:
	if skeleton == null or _hips < 0 or _sits != null and not _sits.off_a_bench():      # (on the floor itself it has no edge to hang over)
		return {}
	if _down > 0.0:                           # no bench under it: the cloth lies on the ground
		return {"on": true, "flat": (0.01 - skeleton.position.y) / maxf(size, 0.01)}
	var ul_l := skeleton.find_bone("LeftUpLeg")
	var ul_r := skeleton.find_bone("RightUpLeg")
	var kn_l := skeleton.find_bone("LeftLeg")
	var kn_r := skeleton.find_bone("RightLeg")
	if ul_l < 0 or ul_r < 0 or kn_l < 0 or kn_r < 0:
		return {}
	var sz := maxf(size, 0.01)
	var p_ul_l := _gp(ul_l).origin
	var p_ul_r := _gp(ul_r).origin
	var p_kn_l := _gp(kn_l).origin
	var p_kn_r := _gp(kn_r).origin
	var v_l := p_kn_l - p_ul_l
	var v_r := p_kn_r - p_ul_r
	if v_l.length_squared() < 1e-8 or v_r.length_squared() < 1e-8:
		return {}
	var d_l := v_l.normalized()
	var d_r := v_r.normalized()
	var sc := _seat_given()
	var thighs_seated := d_l.y > -0.65 and d_r.y > -0.65 and d_l.dot(d_r) > 0.25
	if not thighs_seated:
		return {}
	var hip_p := _gp(_hips).origin
	var hm_up: float = ((_binds[_hips] as Transform3D).affine_inverse().origin.y if _binds.has(_hips) else skeleton.get_bone_global_rest(_hips).origin.y)
	var hip_r_up := (hip_p.y + skeleton.position.y / sz) / maxf(hm_up, 0.3)
	if hip_r_up >= 0.85 and sc.is_empty() and not _sits_in_clip():
		return {}
	var lat := p_ul_l - p_ul_r
	lat.y = 0.0
	lat = lat.normalized() if lat.length_squared() > 1e-6 else Vector3.RIGHT
	var ul_mid := (p_ul_l + p_ul_r) * 0.5
	var kn_mid := (p_kn_l + p_kn_r) * 0.5
	var fwd := kn_mid - ul_mid
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 1e-6 else Vector3.UP.cross(lat).normalized()
	var knee_fwd := maxf(0.18 / sz, (kn_mid - hip_p).dot(fwd))
	var thigh_half := maxf(0.09 / sz, absf((p_kn_l - p_kn_r).dot(lat)) * 0.5)
	var bench_y := minf(p_ul_l.y, p_ul_r.y) - 0.055 / sz
	if sc.has("seat_y"):
		bench_y = maxf(bench_y, (float(sc["seat_y"]) - skeleton.position.y) / sz)
	var fa_l := skeleton.find_bone("LeftFoot")
	var fa_r := skeleton.find_bone("RightFoot")
	var floor_y := (0.015 - skeleton.position.y) / sz
	if fa_l >= 0 and fa_r >= 0:
		floor_y = maxf(floor_y, minf(_gp(fa_l).origin.y, _gp(fa_r).origin.y) - 0.045 / sz)
	if sc.has("floor_y"):
		floor_y = maxf(floor_y, (float(sc["floor_y"]) - skeleton.position.y) / sz)
	floor_y = minf(floor_y, bench_y - 0.02 / sz)
	var max_lat := (float(sc["max_lat"]) if sc.has("max_lat") else 0.25) / sz
	var out := {
		"on": true,
		"hip": hip_p,
		"lat": lat,
		"fwd": fwd,
		"knee_fwd": knee_fwd,
		"thigh_half": thigh_half,
		"bench_y": bench_y,
		"floor_y": floor_y,
		"lap_y0": minf(p_ul_l.y, p_ul_r.y) + 0.012 / sz,
		"lap_y1": minf(p_kn_l.y, p_kn_r.y) + 0.018 / sz,
		"max_lat": max_lat,
		"sz": sz,
	}
	if sc.has("outboard_dir") and sc.has("outboard_max"):
		var od := sc["outboard_dir"] as Vector3
		od.y = 0.0
		if od.length_squared() > 1e-6:
			out["outboard_dir"] = od.normalized()
			out["outboard_max"] = float(sc["outboard_max"]) / sz
	return out


func _clamp_seated_point(p: Vector3, sh: Dictionary) -> Vector3:
	if not bool(sh.get("on", false)):
		return p
	if sh.has("flat"):
		return Vector3(p.x, maxf(p.y, float(sh["flat"])), p.z)
	var hip_p: Vector3 = sh["hip"]
	var sz: float = float(sh["sz"])
	if p.y > hip_p.y + 0.06 / sz:
		return p
	var lat: Vector3 = sh["lat"]
	var fwd: Vector3 = sh["fwd"]
	var knee_fwd: float = float(sh["knee_fwd"])
	var bench_y: float = float(sh["bench_y"])
	var floor_y: float = float(sh["floor_y"])
	var rel := p - hip_p
	var s_fwd := rel.dot(fwd)
	var s_lat := rel.dot(lat)
	# Smooth shelf from bench_y (over bench/thighs) down to floor_y (draped forward past knees)
	var drop_t := smoothstep(knee_fwd - 0.035 / sz, knee_fwd + 0.055 / sz, s_fwd)
	var min_y := lerpf(bench_y, floor_y, drop_t)
	# Bridge across the lap between the two thighs so front cloth rests over the lap instead of sagging onto the bench
	if s_fwd > 0.01 / sz and s_fwd < knee_fwd + 0.02 / sz:
		var thigh_half: float = float(sh["thigh_half"])
		var lap_w := 1.0 - smoothstep(thigh_half * 0.75, thigh_half * 1.30, absf(s_lat))
		if lap_w > 0.0:
			var t_lap := clampf(s_fwd / maxf(knee_fwd, 1e-4), 0.0, 1.0)
			var lap_y := lerpf(float(sh["lap_y0"]), float(sh["lap_y1"]), t_lap)
			min_y = maxf(min_y, lerpf(bench_y, lap_y, lap_w))
	if p.y < min_y:
		var dy := min_y - p.y
		p.y = min_y
		if s_fwd > -0.03 / sz and s_fwd < knee_fwd + 0.02 / sz:
			var push_fwd := minf(dy * 0.40, 0.075 / sz)
			p += fwd * push_fwd
			rel = p - hip_p
			s_lat = rel.dot(lat)
	# Prevent wide sideways splay over bench / hull planks
	var max_lat: float = float(sh["max_lat"])
	if absf(s_lat) > max_lat:
		p -= lat * (s_lat - signf(s_lat) * max_lat)
	if sh.has("outboard_dir") and sh.has("outboard_max"):
		var od: Vector3 = sh["outboard_dir"]
		var omax: float = float(sh["outboard_max"])
		var so := (p - hip_p).dot(od)
		if so > omax:
			p -= od * (so - omax)
	if p.y < floor_y:
		p.y = floor_y
	return p


func _collide(ch: Dictionary, W: Array, ground: float, up_body := true, seated: Dictionary = {}) -> void:
	var x: Array = ch["x"]
	var hip := _gp(_hips).origin
	var seat_on := bool(seated.get("on", false))
	# across the hips, level: the side a leg's capsule lies on
	var lat := _gp(skeleton.find_bone("LeftUpLeg")).origin - _gp(skeleton.find_bone("RightUpLeg")).origin
	lat.y = 0.0
	lat = lat.normalized()
	for k in range(1, x.size()):
		var p: Vector3 = x[k]
		var up: Vector3 = x[k - 1]
		var rw: Vector3 = ch["tw"][k]
		for cp in W:
			var ab: Vector3 = cp["b"] - cp["a"]
			var lsq := maxf(1e-9, ab.length_squared())
			# no further out than the point's own rest lies (a chain's root inside the trunk threw the point below it out
			# sideways: the fold; collide() in 50-figure.js), but out of a leg at least to the bare limb (a skirt's rest
			# follows the hips, and a thigh swung forward over it would take the cloth in)
			var rq: Vector3 = cp["a"] + ab * clampf((rw - cp["a"]).dot(ab) / lsq, 0.0, 1.0)
			var r := minf(float(cp["r"]), maxf(rw.distance_to(rq), float(cp.get("r0", 0.0)) if cp.get("leg", false) else 0.0))
			var t := clampf((p - cp["a"]).dot(ab) / lsq, 0.0, 1.0)
			var q: Vector3 = cp["a"] + ab * t
			var dd := p.distance_to(q)
			if dd < r and dd > 1e-6:
				# across a limb nearer level than upright (a seated thigh, a raised arm), out on the side of the point
				# above, so the chain drapes over it; along an upright one, out the side away from the body's axis
				# (collide() in 50-figure.js)
				var d := p - q
				var ax := ab.normalized()
				var o := (up - q) - ax * (up - q).dot(ax)
				var ol := o.length() if absf(ax.y) < 0.7 and o.y > 0.0 else 0.0
				if ol > 1e-4:
					o /= ol
					var sd := d.dot(o)
					if sd < 0.0:
						d -= 2.0 * sd * o
				if up_body and cp.get("leg", false) and (rw - q).dot(lat) * signf((q - hip).dot(lat)) > -0.5 * float(cp["r"]):
					# the legs only (on the trunk's, the chest leaning forward of the hips, it threw a mantle's points at
					# the back of the neck through the body to the front), and not for a point whose rest lies on the
					# thigh's inner side, between the legs (a skirt's back centre, thrown out through the thigh: the fold)
					var mid := 1.0 - smoothstep(0.03, 0.11, absf((rw - hip).dot(lat)))
					o = Vector3(q.x - hip.x, 0.0, q.z - hip.z)
					o -= lat * (o.dot(lat) * mid * 0.85)
					if o.length_squared() > 9e-4:
						o = o.normalized()
						var sd := d.dot(o)
						if sd < 0.0:
							d -= 2.0 * sd * o
					if mid > 0.0:
						d += lat * (((rw - q).dot(lat) - d.dot(lat)) * mid * 0.7)
				p = q + d.normalized() * r
		if seat_on:
			p = _clamp_seated_point(p, seated)
		if p.y < ground:
			p.y = ground
		x[k] = p


# a cape or mantle (layer 2) stays outside a hem or flap (1), which stays outside a skirt (0): measured out from the
# body's vertical axis, against the lower layers' chain segments near it (as layered() in 50-figure.js)
const LGAP := 0.042
func _layered(c: Dictionary, items: Array) -> void:
	var hip := _gp(_hips).origin
	var segs := []
	for o in items:
		for ch in o["chains"]:
			for k in ch["x"].size() - 1:
				segs.append([ch["x"][k], ch["x"][k + 1], int(ch.get("layer", 0)), bool(ch.get("whole", false))])
	for ch in c["chains"]:
		var L: int = int(ch.get("layer", 0))
		if L == 0:
			continue
		var whole := bool(ch.get("whole", false))
		var x: Array = ch["x"]
		for k in range(1, x.size()):
			var p: Vector3 = x[k]
			var rx := p.x - hip.x
			var rz := p.z - hip.z
			var r := Vector2(rx, rz).length()
			if r <= 1e-4:
				continue
			var rq := 0.0
			for sg in segs:
				if sg[2] >= L or (sg[3] and not whole):
					continue
				var ab: Vector3 = sg[1] - sg[0]
				var t := clampf((p - sg[0]).dot(ab) / maxf(1e-9, ab.length_squared()), 0.0, 1.0)
				var q: Vector3 = sg[0] + ab * t
				var d := p.distance_to(q)
				var sx := q.x - hip.x
				var sz := q.z - hip.z
				if absf(p.y - q.y) < 0.14 and d < 0.20 and rx * sx + rz * sz > 0.0:
					var sr := Vector2(sx, sz).length() + LGAP * (1.0 - 0.5 * maxf(0.0, d - 0.08) / 0.12)
					if sr > rq:
						rq = sr
			if r < rq:
				p.x = hip.x + rx / r * rq
				p.z = hip.z + rz / r * rq
				x[k] = p


# ---- loose garments pushed out of the legs (kchar_push.gdshader), and the body kept out of itself ----
var _push_mats := []


func _item_of(part: Dictionary) -> Dictionary:
	var g_key := "pieces/%s.glb" % part["key"]
	if _item_by_glb.has(g_key):
		return _item_by_glb[g_key]
	for x in KChar.items_drawn_by(kit, g_key):
		_item_by_glb[g_key] = x
		return x
	return {}


func _is_loose(part: Dictionary) -> bool:
	return _item_of(part).get("loose", false)


# Garment & armor shader binding (`kchar_push.gdshader` opaque vs `kchar_push_cutout.gdshader` cutout + Phase 1 PBR/Bevel metadata)
const TUCK := 0.025
const TUCK_UP := "Spine1"
const SQUEEZE := 0.008
const SQUEEZE_FEET := 0.014
static var _luma_cache: Dictionary = {}


## a garment texture's mean luminance (linear, as the shader reads it), what a two-tone dye measures the cloth's shading against (cached per texture)
static func _mean_luma(t: Texture2D) -> float:
	if t == null:
		return 0.72
	var k := t.get_instance_id()
	if _luma_cache.has(k):
		return float(_luma_cache[k])
	var v := 0.72
	var img := t.get_image()
	if img != null and not img.is_empty():
		img = img.duplicate() as Image
		if img.is_compressed():
			img.decompress()
		if img.has_mipmaps():
			img.clear_mipmaps()
		img.resize(8, 8, Image.INTERPOLATE_BILINEAR)
		var s := 0.0
		for y in 8:
			for x in 8:
				var c := img.get_pixel(x, y).srgb_to_linear()
				s += c.r * 0.299 + c.g * 0.587 + c.b * 0.114
		v = clampf(s / 64.0, 0.04, 1.0)
	_luma_cache[k] = v
	return v


func _garment(m2: BaseMaterial3D, part: Dictionary, rec: Dictionary, surf_fmt: int = 0) -> ShaderMaterial:
	var it := _item_of(part)
	var alpha_cut_v := m2.alpha_scissor_threshold if m2.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR else float(it.get("alpha_cut", 0.0))
	var use_cutout := alpha_cut_v > 0.001
	var pm := ShaderMaterial.new()
	pm.shader = PUSH_CUTOUT_SHADER if use_cutout else PUSH_SHADER
	pm.set_shader_parameter("tex", m2.albedo_texture)
	pm.set_shader_parameter("albedo", m2.albedo_color)
	# a two-tone dye on every garment (rec "dye2": {ground, accent}; the twins Kira and Kiri, one white on blue, the
	# other blue on white): the cloth's light ground and its blue accents recoloured, metal left as it is
	# ("slots": only these are dyed, a tunic and not the boots; without it, all of them)
	var d2 = rec.get("dye2")
	if d2 is Dictionary and d2.has("slots") and not (d2["slots"] as Array).has(str(part.get("slot", ""))):
		d2 = null
	if d2 is Dictionary and str((d2 as Dictionary).get("ground", "")) != "":
		var g2 := Color(str(d2["ground"]))
		var a2 := Color(str((d2 as Dictionary).get("accent", "#ffffff")))
		# a piece named in "swap" (a cloak, say) is dyed the other way round: its ground the accent's colour
		var slot2 := str(part.get("slot", ""))
		if ((d2 as Dictionary).get("swap", []) as Array).has(slot2):
			var t2 := g2
			g2 = a2
			a2 = t2
		# one named in "solid" is dyed through in the accent's colour, its shading read against its own mean (a deep-dyed
		# cloth has no light ground and no trim to tell apart: the indigo cloak in white came out a grey of both)
		var solid := ((d2 as Dictionary).get("solid", []) as Array).has(slot2)
		if solid:
			g2 = a2
		pm.set_shader_parameter("dye2_solid", solid)
		pm.set_shader_parameter("dye2_on", true)
		pm.set_shader_parameter("dye2_ground", g2)
		pm.set_shader_parameter("dye2_accent", a2)
		pm.set_shader_parameter("dye2_norm", _mean_luma(m2.albedo_texture))
	if use_cutout:
		pm.set_shader_parameter("alpha_cut", alpha_cut_v)
	if m2.normal_enabled and m2.normal_texture != null:
		pm.set_shader_parameter("ntex", m2.normal_texture)
		pm.set_shader_parameter("nscale", m2.normal_scale)
	pm.set_shader_parameter("rough", m2.roughness)
	pm.set_shader_parameter("metal", m2.metallic)
	var orm_t: Texture2D = m2.orm_texture if m2 is ORMMaterial3D else m2.roughness_texture
	if orm_t == null and m2 is StandardMaterial3D:
		orm_t = m2.metallic_texture
	if orm_t != null:
		pm.set_shader_parameter("has_orm", true)
		pm.set_shader_parameter("orm_tex", orm_t)
	if m2.emission_enabled:
		pm.set_shader_parameter("has_emissive", true)
		if m2.emission_texture != null:
			pm.set_shader_parameter("etex", m2.emission_texture)
		pm.set_shader_parameter("emissive_col", Vector3(m2.emission.r, m2.emission.g, m2.emission.b) * m2.emission_energy_multiplier)

	# Phase 1 UV2 procedural edge beveling, engine TANGENT frame, mip-variance specular AA & Forward+ lobes
	var has_uv2_attr: bool = (surf_fmt & Mesh.ARRAY_FORMAT_TEX_UV2) != 0
	var use_crease: bool = bool(it.get("crease_uv2", false)) and has_uv2_attr
	pm.set_shader_parameter("crease_uv2", use_crease)
	pm.set_shader_parameter("edge_bevel", float(it.get("edge_bevel", 0.006)))
	var has_tan_attr: bool = (surf_fmt & Mesh.ARRAY_FORMAT_TANGENT) != 0 or bool(it.get("mesh_tangents", false))
	pm.set_shader_parameter("mesh_tangents", has_tan_attr)

	var mv_lo = it.get("mip_var_lo")
	if mv_lo is Array and (mv_lo as Array).size() >= 4:
		pm.set_shader_parameter("mip_var_lo", Vector4(float(mv_lo[0]), float(mv_lo[1]), float(mv_lo[2]), float(mv_lo[3])))
	var mv_hi = it.get("mip_var_hi")
	if mv_hi is Array and (mv_hi as Array).size() >= 4:
		pm.set_shader_parameter("mip_var_hi", Vector4(float(mv_hi[0]), float(mv_hi[1]), float(mv_hi[2]), float(mv_hi[3])))

	var cc_v = it.get("clearcoat")
	var cc_k := float(it.get("clearcoat_k", 0.0))
	var cc_r := float(it.get("clearcoat_rough", 0.10))
	if cc_v is Array and (cc_v as Array).size() >= 2:
		cc_k = float(cc_v[0])
		cc_r = float(cc_v[1])
	cc_k *= coat
	if cc_k > 0.001:
		pm.set_shader_parameter("clearcoat_k", cc_k)
		pm.set_shader_parameter("clearcoat_rough", cc_r)

	var an_v = it.get("anisotropy")
	var an_k := float(it.get("anisotropy_k", 0.0))
	var an_flow := Vector2(1.0, 0.0)
	if an_v is Array and (an_v as Array).size() >= 1:
		an_k = float(an_v[0])
		if (an_v as Array).size() >= 3:
			an_flow = Vector2(float(an_v[1]), float(an_v[2]))
	if an_k > 0.001:
		pm.set_shader_parameter("anisotropy_k", an_k)
		pm.set_shader_parameter("anisotropy_flow", an_flow)

	var bl_v = it.get("backlight")
	if bl_v is Array and (bl_v as Array).size() >= 3:
		pm.set_shader_parameter("backlight_col", Vector3(float(bl_v[0]), float(bl_v[1]), float(bl_v[2])))

	var det_layer := float(it.get("detail_layer", -99.0))
	if det_layer < -50.0:
		det_layer = -1.0 if cc_k > 0.35 else (3.0 if m2.metallic > 0.5 else 4.0)
	pm.set_shader_parameter("detail_layer", det_layer)
	var det_sc = it.get("detail_scale")
	if det_sc is Array and (det_sc as Array).size() >= 2:
		pm.set_shader_parameter("detail_scale", Vector2(float(det_sc[0]), float(det_sc[1])))
	else:
		pm.set_shader_parameter("detail_scale", Vector2(10.0, 10.0))

	var slot_str := String(part.get("slot", ""))
	var d_col := Color(SLOT_DEBUG_HEX.get(slot_str, "#FFFFFF")).srgb_to_linear()
	pm.set_shader_parameter("debug_rgb", Vector3(d_col.r, d_col.g, d_col.b))

	var needs_push: bool = slot_str in ["torso", "legs", "feet"]
	if needs_push:
		var loose := _is_loose(part)
		var ip0: Array = it.get("cloth", {}).get("parts", [])
		pm.set_shader_parameter("kcL", 1.0 if loose else (0.25 if not ip0.is_empty() and int(ip0[0].get("layer", 0)) >= 4 else 0.0))
		pm.set_shader_parameter("kcEO", 1.0 if loose and it.get("cloth") == null else 0.0)
		var top = KChar.item(rec, kit, "torso")
		var legs = KChar.item(rec, kit, "legs")
		var feet = KChar.item(rec, kit, "feet")
		# a loose top pushes 2 cm further, so a robe's hem lies over the skirt it covers, and up to 3.5 cm more over trousers
		# with the stride (PAD_TOP, PAD_OVER in 50-figure.js; kcM in _leg_caps)
		var pad := 0.0
		var pad_over := 0.0
		var slot0: String = it.get("over", slot_str)     # pteruges push as the top they hang over does
		if loose and slot0 == "torso":
			pad = 0.02
			if slot_str == "torso":          # not the pteruges themselves
				if legs != null and legs.get("loose", false):
					pad += 0.02
				if (legs != null and not legs.get("loose", false)) or (feet != null and top != null and top.get("long", false)):
					pad_over = 0.035
		elif loose:
			pad = 0.02           # a skirt, as a robe (PAD_SKIRT): at 0 a run's knee came through a wrap skirt
		pm.set_shader_parameter("kcP", pad)
		pm.set_shader_parameter("kcPO", pad_over)
		var slit := -1.0                        # a slit's top above the knee (kit part slit)
		for cp in it.get("cloth", {}).get("parts", []):
			slit = maxf(slit, float(cp.get("slit", -1.0)))
		pm.set_shader_parameter("kcSl", slit)
		pm.set_shader_parameter("kcT", TUCK if slot0 == "legs" and top != null and top.get("tucks", false) else 0.0)
		# trousers under a loose top are drawn in to the legs (SQUEEZE in 50-figure.js): all the way under one that reaches
		# below the knees, else down to its hem (kit item hem)
		var squeeze: bool = slot0 == "legs" and top != null and top.get("loose", false) \
			and legs != null and (not legs.get("loose", false) or (top.get("long", false) and not top.has("cloth")))
		# boots under one, whatever the legs wear (SQUEEZE_FEET)
		var long_top: bool = top != null and top.get("loose", false) and top.get("long", false)
		pm.set_shader_parameter("kcS", SQUEEZE if squeeze else SQUEEZE_FEET if slot_str == "feet" and long_top else 0.0)
		pm.set_shader_parameter("kcSH", float(top.get("hem", 0.0)) if squeeze and not long_top else 1000.0)
		pm.set_meta("cloth", part["key"])        # whose chains lie on a lap (kcLp)
		_push_mats.append(pm)
	return pm


# ---- fur (data/fur.json; kit items' fur: the twin of furShells in 50-figure.js) ----
# a garment's fur rows drawn as shells: fur.layers ShaderMaterials (kchar_fur.gdshader) chained after its material
# (next_pass), layer k of n standing k/n of the pile out; each takes the garment's look and, on a pushed garment, its
# push (the capsules each frame with the push materials). band: the rest heights a legs item's fur lies between
var fur := {}


# uv2: the piece carries its own fur cover and metres per UV in UV2 (a therian's head: the shells run as a coat's,
# kchar_fur.gdshader mode 2); colored: it has vertex colours, which the shells take
func _fur(m: Material, it: Dictionary, band: Vector2, uv2 := false, colored := false) -> void:
	var rows: Array = it.get("fur", [])
	if fur.is_empty() or rows.is_empty() or m == null:
		return
	var scale := float(fur.get("items", {}).get(it["id"], {}).get("pile", 1.0))
	if scale <= 0.0:
		return
	var n0 := int(fur.get("layers", 12))
	var kinds: Dictionary = fur["kinds"]
	var by_kind := {}
	for r in rows:
		if kinds.has(r[2]):
			if not by_kind.has(r[2]):
				by_kind[r[2]] = []
			by_kind[r[2]].append(r)
	var pushed := m is ShaderMaterial and ((m as ShaderMaterial).shader == PUSH_SHADER or (m as ShaderMaterial).shader == PUSH_CUTOUT_SHADER) and (String(it.get("slot", "")) in ["torso", "legs", "feet"])
	var last := m
	for kind in by_kind:
		var K: Dictionary = kinds[kind]
		var rs: Array = by_kind[kind].slice(0, 4)
		var pile := float(K["pile"]) * scale
		var n := int(K.get("layers", n0)) if uv2 else n0
		var R := []
		for k in 4:
			R.append(Vector4(rs[k][0], rs[k][1], rs[k][3], rs[k][4]) if k < rs.size() else Vector4(2, 2, 0, 0))
		for k in range(1, n + 1):
			var t := float(k) / n
			var fm := ShaderMaterial.new()
			fm.shader = FUR_SHADER
			if pushed:
				for p in ["tex", "albedo", "kcL", "kcP", "kcPO", "kcSl", "kcT", "kcS", "kcSH"]:
					fm.set_shader_parameter(p, m.get_shader_parameter(p))
				fm.set_meta("cloth", m.get_meta("cloth", ""))
				_push_mats.append(fm)
			elif m is BaseMaterial3D:
				fm.set_shader_parameter("tex", (m as BaseMaterial3D).albedo_texture)
				fm.set_shader_parameter("albedo", (m as BaseMaterial3D).albedo_color)
			fm.set_shader_parameter("kfH", pile * t)
			fm.set_shader_parameter("kfC", float(K.get("comb", 0.0)) * pile * t * t)
			fm.set_shader_parameter("kfT", t)
			fm.set_shader_parameter("kfR", R)
			fm.set_shader_parameter("kfS", float(K["strand"]))
			fm.set_shader_parameter("kfW", float(K["thick"]))
			fm.set_shader_parameter("kfL", float(K.get("clump", 0.0)))
			fm.set_shader_parameter("kfSh", float(K.get("shade", 1.0)))
			fm.set_shader_parameter("kfTp", float(K.get("tip", 1.0)))
			fm.set_shader_parameter("kfV", float(K.get("vary", 0.0)))
			fm.set_shader_parameter("kfF", band)
			fm.set_shader_parameter("mode", 2 if uv2 else 0)
			fm.set_shader_parameter("kfDir", Vector3(0.0, -0.45, -0.9).normalized() if uv2 else Vector3(0.0, -1.0, 0.0))   # back along a head (furShells COMB_BACK)
			fm.set_shader_parameter("use_color", colored)
			fm.set_shader_parameter("kfU0", 1.0 if uv2 and k == 1 and K.get("undercoat", false) else 0.0)
			last.next_pass = fm
			last = fm


# ---- coats: a furred body (data/fur.json coats, a record's coat: the twin of coatShells in 50-figure.js) ----
# the joined skin's fur: each vertex's cover (its joints' covers summed by its weights, less the face, palms and soles in
# the rest pose) faded in over COAT_FADE rings from a hidden region, and the metres one unit of UV spans there, written
# to a texture (RG, a texel per vertex, read by VERTEX_ID) that kchar_fur.gdshader's body mode reads; the shells chained
# after the skin's material. A UV seam's halves (and a region border's) are one vertex for the rings (by position)
const COAT_FADE := 3
const EYE := [0.42, 0.48, 0.3, 0.22]       # the eyes and the mouth on the face's ellipse (coatBuild)
const MOUTH := [0.0, -0.3, 0.4, 0.2]


static func _effective_coat_id(rec: Dictionary):
	if rec.has("coat"):
		return rec.get("coat")
	if rec.get("people") == "coyote_men":
		return "coyote"
	var mods = rec.get("mods", [])
	if mods is Array and mods.has("mod_head_coyote"):
		return "coyote"
	return null


func _coat_hides(rec: Dictionary) -> Dictionary:
	var out := {}
	var cid = _effective_coat_id(rec)
	var c = fur.get("coats", {}).get(cid if cid != null else "", null)
	if c != null:
		for p in c.get("hide_parts", []):
			out[p] = true
	return out


static func _side_less(n: String) -> String:
	for p in ["Left2", "Right2", "Left", "Right"]:
		if n.begins_with(p):
			return n.substr(p.length())
	return n


func _cover_of(coat: Dictionary, n: String) -> float:
	var c: Dictionary = coat.get("cover", {})
	if c.has(n):
		return float(c[n])
	for f in ["HandIndex", "HandMiddle", "HandPinky", "HandRing", "HandThumb"]:
		if n.begins_with(f) and c.has("fingers"):
			return float(c["fingers"])
	return float(c.get("*", 1.0))


func _smooth(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


# the coat's cover, the metres per UV and the rings' graph, once per built skin and coat
func _coat_static(b: Dictionary, mi: MeshInstance3D, id: String, coat: Dictionary) -> Dictionary:
	var cache: Dictionary = b.get("grown", b).get_or_add("coats", {})
	if cache.has(id):
		return cache[id]
	var A: Array = b["joined"]
	var P: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]
	var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]
	var BI: PackedInt32Array = A[Mesh.ARRAY_BONES]
	var BW: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]
	var IX: PackedInt32Array = A[Mesh.ARRAY_INDEX]
	var n := P.size()
	var per := BI.size() / n
	var names := []
	for k in mi.skin.get_bind_count():
		names.append(_side_less(mi.skin.get_bind_name(k)))
	var bare := {}
	for x in coat.get("bare", []):
		bare[x] = true
	var C := PackedFloat32Array()
	C.resize(n)
	var hw := PackedFloat32Array()
	hw.resize(n)
	var aw := PackedFloat32Array()
	aw.resize(n)
	var fw := PackedFloat32Array()
	fw.resize(n)
	var y0 := INF
	var y1 := -INF
	var x0 := INF
	var x1 := -INF
	var zs := 0.0
	var zn := 0
	for i in n:
		for k in per:
			var w := BW[i * per + k]
			if w <= 0.0:
				continue
			var nm: String = names[BI[i * per + k]] if BI[i * per + k] < names.size() else ""
			C[i] += w * _cover_of(coat, nm)
			if nm == "Head":
				hw[i] += w
			elif nm == "Hand" or (nm.begins_with("Hand") and nm != "Hand"):
				aw[i] += w
			elif nm == "Foot" or nm == "ToeBase":
				fw[i] += w
		if hw[i] > 0.5:
			y0 = minf(y0, P[i].y)
			y1 = maxf(y1, P[i].y)
			x0 = minf(x0, P[i].x)
			x1 = maxf(x1, P[i].x)
			zs += P[i].z
			zn += 1
	# the face: an ellipse on the head's front (coatBuild)
	var zc := zs / zn if zn > 0 else 0.0
	var xc := (x0 + x1) * 0.5
	var hh := maxf(y1 - y0, 1e-6)
	var fy := y0 + 0.37 * hh
	var ay := 0.37 * hh
	var ax := 0.3 * (x1 - x0)
	for i in n:
		var f := 0.0
		if hw[i] > 0.0 and P[i].z > zc:
			var ex := (P[i].x - xc) / ax
			var ey := (P[i].y - fy) / ay
			if bare.has("face"):
				f = maxf(f, hw[i] * (1.0 - _smooth(0.85, 1.15, sqrt(ex * ex + ey * ey))))
			if bare.has("eyes"):           # a furred face's eyes and mouth (coatBuild EYE, MOUTH)
				var e := minf(Vector2((ex - EYE[0]) / EYE[2], (ey - EYE[1]) / EYE[3]).length(), Vector2((ex + EYE[0]) / EYE[2], (ey - EYE[1]) / EYE[3]).length())
				f = maxf(f, hw[i] * (1.0 - _smooth(0.8, 1.2, e)))
			if bare.has("mouth"):
				f = maxf(f, hw[i] * (1.0 - _smooth(0.8, 1.2, Vector2((ex - MOUTH[0]) / MOUTH[2], (ey - MOUTH[1]) / MOUTH[3]).length())))
		if bare.has("palms"):
			f = maxf(f, aw[i] * _smooth(0.1, 0.45, -N[i].y))
		if bare.has("soles"):
			f = maxf(f, fw[i] * _smooth(0.3, 0.6, -N[i].y))
		C[i] = clampf(C[i] * (1.0 - f), 0.0, 1.0)
	var M := PackedFloat32Array()
	M.resize(n)
	var mc := PackedInt32Array()
	mc.resize(n)
	for t in range(0, IX.size(), 3):
		var l3 := 0.0
		var l2 := 0.0
		for k in 3:
			var a := IX[t + k]
			var c := IX[t + (k + 1) % 3]
			l3 += P[a].distance_to(P[c])
			l2 += U[a].distance_to(U[c])
		if l2 > 1e-9:
			for k in 3:
				M[IX[t + k]] += l3 / l2
				mc[IX[t + k]] += 1
	for i in n:
		M[i] = M[i] / mc[i] if mc[i] > 0 else 1.0
	var key := {}
	var src := PackedInt32Array()
	src.resize(n)
	for i in n:
		var q := Vector3i(roundi(P[i].x * 1e5), roundi(P[i].y * 1e5), roundi(P[i].z * 1e5))
		if not key.has(q):
			key[q] = key.size()
		src[i] = key[q]
	var nb := []
	for i in key.size():
		nb.append({})
	for t in range(0, IX.size(), 3):
		for k in 3:
			var p := src[IX[t + k]]
			var q := src[IX[t + (k + 1) % 3]]
			nb[p][q] = true
			nb[q][p] = true
	var out := {"C": C, "M": M, "src": src, "nb": nb, "ns": key.size()}
	cache[id] = out
	return out


func _coat(m: Material, b: Dictionary, mi: MeshInstance3D, rec: Dictionary, gain: Dictionary, hide: Image, edge: Image = null) -> void:
	var coats: Dictionary = fur.get("coats", {})
	var id = _effective_coat_id(rec)
	if id == null or not coats.has(id) or b.get("joined") == null:
		return
	var coat: Dictionary = coats[id]
	var K: Dictionary = fur["kinds"].get(coat.get("kind", ""), {})
	if K.is_empty():
		return
	var S := _coat_static(b, mi, id, coat)
	var A: Array = b["joined"]
	var R: PackedFloat32Array = A[Mesh.ARRAY_CUSTOM0]
	var n: int = S["C"].size()
	var src: PackedInt32Array = S["src"]
	var d := PackedFloat32Array()
	d.resize(S["ns"])
	d.fill(INF)
	var front := []
	for i in n:
		if (edge if edge != null else hide).get_pixel(int(R[i * 4] + 0.5), 0).r > 0.5 and d[src[i]] > 0.0:
			d[src[i]] = 0.0
			front.append(src[i])
	for r in range(1, COAT_FADE + 1):
		var next := []
		for v in front:
			for q in S["nb"][v]:
				if d[q] > r:
					d[q] = r
					next.append(q)
		front = next
	var W := 1024
	var img := Image.create(W, (n + W - 1) / W, false, Image.FORMAT_RGF)
	for i in n:
		img.set_pixel(i % W, i / W, Color(S["C"][i] * minf(1.0, d[src[i]] / COAT_FADE), S["M"][i], 0.0))
	var tex := ImageTexture.create_from_image(img)
	var layers := int(K.get("layers", fur.get("layers", 12)))
	var pile := float(K["pile"])
	var col := _lin(rec.get("hair_color") if rec.get("hair_color") != null else "#4a3424", float(gain.get("hair", 1.0)))
	var last := m
	while last.next_pass != null:
		last = last.next_pass
	for k in range(1, layers + 1):
		var t := float(k) / layers
		var fm := ShaderMaterial.new()
		fm.shader = FUR_SHADER
		fm.set_shader_parameter("mode", 1)
		fm.set_shader_parameter("fur_tex", tex)
		fm.set_shader_parameter("fur_w", W)
		fm.set_shader_parameter("albedo", col)
		fm.set_shader_parameter("kfU0", 1.0 if k == 1 and K.get("undercoat", false) else 0.0)
		fm.set_shader_parameter("kfH", pile * t)
		fm.set_shader_parameter("kfC", float(K.get("comb", 0.0)) * pile * t * t)
		fm.set_shader_parameter("kfT", t)
		fm.set_shader_parameter("kfS", float(K["strand"]))
		fm.set_shader_parameter("kfW", float(K["thick"]))
		fm.set_shader_parameter("kfL", float(K.get("clump", 0.0)))
		fm.set_shader_parameter("kfSh", float(K.get("shade", 1.0)))
		fm.set_shader_parameter("kfTp", float(K.get("tip", 1.0)))
		fm.set_shader_parameter("kfV", float(K.get("vary", 0.0)))
		last.next_pass = fm
		last = fm


# a surface left out: a part of the base drawn over the skin that a worn item covers (KChar.hidden_parts)
static var _nothing_mat: ShaderMaterial = null


static func _nothing() -> ShaderMaterial:
	if _nothing_mat == null:
		var sh := Shader.new()
		sh.code = "shader_type spatial;
render_mode unshaded;
void fragment() { discard; }
"
		_nothing_mat = ShaderMaterial.new()
		_nothing_mat.shader = sh
	return _nothing_mat


# a worn mod's skin pattern (kit item pattern: a frog's head), or {}
func _pattern_of(rec: Dictionary) -> Dictionary:
	for m in KChar.mods(rec, kit):
		if m.has("pattern"):
			return m["pattern"]
	return {}


# a colour held to a palette (kit item pattern palette): the nearest of its entries, or the colour itself (snap in
# 50-figure.js)
static func _snap(hex: String, list: Array) -> String:
	if list.is_empty():
		return hex
	var a := Color(hex)
	var best: String = list[0]
	var bd := 1e9
	for c in list:
		var b := Color(c)
		var d := (a.r - b.r) * (a.r - b.r) + (a.g - b.g) * (a.g - b.g) + (a.b - b.b) * (a.b - b.b)
		if d < bd:
			bd = d
			best = c
	return best


# the record's skin colours under a patterned head, the kit item's where it names none, held to its palette
# (patternColours in 50-figure.js)
func _pattern_colours(rec: Dictionary) -> Dictionary:
	var pat := _pattern_of(rec)
	var pal: Dictionary = pat.get("palette", {})
	return {"skin": _snap(rec.get("skin") if rec.get("skin") != null else "#d6ad8f", pal.get("skin", [])),
		"skin2": _snap(rec.get("skin2") if rec.get("skin2") != null else pat.get("skin2", "#000000"), pal.get("skin2", [])),
		"skin3": _snap(rec.get("skin3") if rec.get("skin3") != null else pat.get("skin3", "#ffffff"), pal.get("skin3", []))}


# a pattern's colours, kind and amount from the record, the kit item's where it names none (patternSet in 50-figure.js)
func _pattern_set(sm: ShaderMaterial, rec: Dictionary, gain: Dictionary) -> void:
	var pat := _pattern_of(rec)
	var pc := _pattern_colours(rec)
	var g := float(gain.get("skin", 1.0))
	sm.set_shader_parameter("c1", _lin(pc["skin"], g))
	sm.set_shader_parameter("c2", _lin(pc["skin2"], g))
	sm.set_shader_parameter("c3", _lin(pc["skin3"], g))
	sm.set_shader_parameter("kind", float(KP_KIND.get(rec.get("pattern") if rec.get("pattern") != null else pat.get("kind", "none"), 0)))
	sm.set_shader_parameter("amount", float(rec.get("pattern_amount") if rec.get("pattern_amount") != null else pat.get("amount", 0.4)))


# the joined skin: the material's look (as _garment's) and, per region, whether a worn item hides it (a texel each)
func _skin_mat(m2: BaseMaterial3D, hide: Image) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = SKIN_SHADER
	sm.set_shader_parameter("tex", m2.albedo_texture)
	sm.set_shader_parameter("albedo", m2.albedo_color)
	if m2.normal_enabled and m2.normal_texture != null:
		sm.set_shader_parameter("ntex", m2.normal_texture)
		sm.set_shader_parameter("nscale", m2.normal_scale)
	sm.set_shader_parameter("rough", m2.roughness)
	sm.set_shader_parameter("hide_tex", ImageTexture.create_from_image(hide))
	var sk_dbg := Color(SLOT_DEBUG_HEX["skin"]).srgb_to_linear()
	sm.set_shader_parameter("debug_rgb", Vector3(sk_dbg.r, sk_dbg.g, sk_dbg.b))
	return sm


func set_debug_mode(mode: int) -> void:
	debug_mode = clampi(mode, 0, 4)
	for entry in _debug_mats:
		var d: Dictionary = entry
		var sm := d.get("mat") as ShaderMaterial
		if sm == null:
			continue
		sm.set_shader_parameter("debug_mode", debug_mode)
		if debug_mode == 0:
			sm.next_pass = d.get("next_pass") as Material
		else:
			sm.next_pass = null
	KCharExtraplanar.set_debug_mode(self, debug_mode)


func set_extraplanar_time(t: float) -> void:
	if not _kx.is_empty():
		_kx["time"] = t
		KCharExtraplanar.update(self, 0.0)


func set_extraplanar_power(val: Variant = null) -> void:
	if not _kx.is_empty():
		_kx["pinned_power"] = null if val == null else clampf(float(val), 0.0, 1.5)
		KCharExtraplanar.update(self, 0.0)


func set_extraplanar_phase(val: Variant = null) -> void:
	if not _kx.is_empty():
		_kx["pinned_phase"] = null if val == null else clampf(float(val), 0.04, 1.0)
		KCharExtraplanar.update(self, 0.0)


func trigger_extraplanar_surge(amp := 1.0, hold_sec := 1.2) -> void:
	if not _kx.is_empty():
		_kx["surge_peak"] = maxf(float(_kx["surge_peak"]), clampf(amp, 0.0, 1.5))
		_kx["surge_hold"] = maxf(float(_kx["surge_hold"]), maxf(0.0, hold_sec))


# What the shader keeps the cloth out of (kchar_push): the legs, the seat and the arms as capsules (kcA, kcB, kcR), the points
# of the legs that tent a skirt (kcE), the hips and the trunk's up. What an outfit fixes of them (the joints' numbers, the
# radii, the rest's own ways, which garments want which) is worked out once for it (_caps_prep): looking the joints up by
# name and the radii up among the colliders took nine tenths of the 80 microseconds this cost a step.
const CAP_JOINTS := ["LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase",
	"Hips", TUCK_UP, "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand",
	"Left2Arm", "Left2ForeArm", "Left2Hand", "Right2Arm", "Right2ForeArm", "Right2Hand"]
const CAP_LEGS := 10                    # of them, the legs' and the trunk's
# the fourteen limbs' two ends among those joints: thighs, shins, feet, upper arms, forearms, a second pair's
const CAP_A := [0, 4, 1, 5, 2, 6, 10, 13, 11, 14, 16, 19, 17, 20]
const CAP_B := [1, 5, 2, 6, 3, 7, 11, 14, 12, 15, 17, 20, 18, 21]
var _cq_caps: Array = []                # the colliders, the garments, the arms, the paws and the lowest hem it was worked out for
var _cq_mats: Array = []
var _cq_four := false
var _cq_dg := {}
var _cq_hem := 0.0
var _cq_j := PackedInt32Array()         # CAP_JOINTS in this skeleton (one it has not: the hips, with a radius of 0)
var _cq_ra := PackedFloat32Array()      # the limbs' radii at their first end
var _cq_er := PackedFloat32Array()      # the hull's points'
var _cq_sole := PackedFloat32Array()    # how far under the ankle and the ball of each foot its capsule runs
var _cq_lap_r := PackedFloat32Array()   # the bare thighs' and shins' at both ends, for the lap's balls
var _cq_seat: Array = []                # the seat's two: [joint, the end from it, joint, the end from it, radius]
var _cq_hip_y := 0.0                    # the hips' height at rest, and their up and the trunk's
var _cq_hip_up := Vector3.UP
var _cq_trunk := Vector3.UP
var _cq_push: Array[ShaderMaterial] = []      # the garments that hang loose, those drawn in to the legs, those only tucked,
var _cq_draw: Array[ShaderMaterial] = []      # those with no chains, which are stood upright (kcTl), and the loose ones
var _cq_tuck: Array[ShaderMaterial] = []      # under a top that closes round the waist
var _cq_tilt: Array[ShaderMaterial] = []
var _cq_under: Array[ShaderMaterial] = []


## the full step's: every garment gets all of it
func _leg_caps() -> void:
	if _push_mats.is_empty() or _caps.is_empty():
		return
	_caps_prep()
	var J := PackedVector3Array()
	J.resize(CAP_JOINTS.size() if four_arms else 16)
	for i in J.size():
		J[i] = skeleton.get_bone_global_pose(_cq_j[i]).origin
	_caps_set(J, skeleton.get_bone_global_pose(_hips), true)


func _caps_prep() -> void:
	if is_same(_cq_caps, _caps) and _cq_mats == _push_mats and _cq_four == four_arms and is_same(_cq_dg, _dg) and _cq_hem == _hem_low:
		return
	_cq_caps = _caps
	_cq_mats = _push_mats.duplicate()
	_cq_four = four_arms
	_cq_dg = _dg
	_cq_hem = _hem_low
	var has := PackedByteArray()
	_cq_j.resize(CAP_JOINTS.size())
	for i in CAP_JOINTS.size():
		var b := skeleton.find_bone(CAP_JOINTS[i])
		has.append(1 if b >= 0 else 0)
		_cq_j[i] = b if b >= 0 else _hips
	var R := PackedFloat32Array()
	R.resize(16)
	_cq_ra.resize(14)
	_cq_ra.fill(0.0)
	for i in 14:
		if has[CAP_A[i]] == 0 or has[CAP_B[i]] == 0 or (i >= 10 and not four_arms):
			continue                              # no such joints, or a two-armed giant's lower pair
		# a foot has no collider of its own: the shin's (_foot_ends)
		var foot: bool = i == 4 or i == 5
		var ca := _cq_j[CAP_A[i - 2 if foot else i]]
		var cb := _cq_j[CAP_B[i - 2 if foot else i]]
		for cp in _caps:
			if cp["a"] == ca and cp["b"] == cb:
				# the radius at each end; an arm keeps one radius
				# (its taper measured the deltoid, and the hard push crushed a tunic and its mantle together)
				var fr := _foot_r(cp)
				_cq_ra[i] = float(cp["r"] if i >= 6 else fr if foot else cp["ra"]) + 0.01
				R[i] = float(cp["r"] if i >= 6 else fr if foot else cp["rb"]) + 0.01
	_cq_lap_r.resize(8)
	for i in 4:
		_cq_lap_r[i * 2] = _cq_ra[i] - 0.01 if _cq_ra[i] > 0.0 else 0.08
		_cq_lap_r[i * 2 + 1] = R[i] - 0.01 if _cq_ra[i] > 0.0 else 0.08
	if not _dg.is_empty():
		for i in 6:
			var ds := _digi_seg(i)
			_cq_ra[i] = float(ds["ra"]) + 0.01
			R[i] = float(ds["rb"]) + 0.01
	_cq_sole.resize(4)
	for e in 2:
		_cq_sole[e * 2] = skeleton.get_bone_global_rest(_cq_j[2]).origin.y + FOOT_SOLE - (_cq_ra[4 + e] - 0.01)
		_cq_sole[e * 2 + 1] = skeleton.get_bone_global_rest(_cq_j[3]).origin.y + FOOT_SOLE - (_cq_ra[4 + e] - 0.01)
	# the seat's (14, 15): soft, like the legs'
	_cq_seat = []
	for cp in _caps:
		if cp.get("pa") != null and _cq_seat.size() < 2:
			var ja := int(cp["a"])
			var jb := int(cp["b"])
			var rides: bool = _binds.has(ja) and _binds.has(jb)
			_cq_seat.append([ja, (_binds[ja] as Transform3D) * (cp["pa"] as Vector3) if rides else Vector3.ZERO,
				jb, (_binds[jb] as Transform3D) * (cp["pb"] as Vector3) if rides else Vector3.ZERO, float(cp["r"]) + 0.01])
			R[13 + _cq_seat.size()] = float(cp["r"]) + 0.01
	# the hull's points, six a leg: mid-thigh, knee, mid-shin, lower-shin/ankle, heel, toes
	_cq_er.resize(12)
	for k in 12:
		var i := (k % 6) / 2 * 2 + k / 6
		_cq_er[k] = lerpf(_cq_ra[i], R[i], [0.5, 1.0, 0.5, 1.0, 0.0, 1.0][k % 6]) if _cq_ra[i] > 0.0 else 0.0
	var hip0 := skeleton.get_bone_global_rest(_hips)
	_cq_hip_y = float((morph["t"][_hips] as Vector3).y) if morph.has("t") else hip0.origin.y
	_cq_hip_up = hip0.basis.get_rotation_quaternion().inverse() * Vector3.UP
	_cq_trunk = (skeleton.get_bone_global_rest(_cq_j[9]).origin - hip0.origin).normalized()
	_cq_push.clear()
	_cq_draw.clear()
	_cq_tuck.clear()
	_cq_tilt.clear()
	_cq_under.clear()
	var knee_y := skeleton.get_bone_global_rest(_cq_j[1]).origin.y
	for pm: ShaderMaterial in _push_mats:
		pm.set_shader_parameter(&"kcR", R)
		pm.set_shader_parameter(&"kcK", knee_y)
		pm.set_shader_parameter(&"kcHm", _hem_low)
		var v := []
		for p: StringName in [&"kcL", &"kcS", &"kcT", &"kcEO"]:
			var x: Variant = pm.get_shader_parameter(p)
			v.append(float(x) if x != null else 0.0)
		if v[0] > 0.1:
			_cq_push.append(pm)
			if v[3] > 0.5:
				_cq_tilt.append(pm)
			if v[2] > 0.0:
				_cq_under.append(pm)
		elif v[1] > 0.0:
			_cq_draw.append(pm)
		elif v[2] > 0.0:
			_cq_tuck.append(pm)
	_crowd_prep()


## the capsules and the rest of it, from where the joints are (J, as CAP_JOINTS: the legs' and the trunk's, or the arms' too),
## given to the garments that use them, or to `all` (a skirt solved as a ring reads the legs whatever else it is)
func _caps_set(J: PackedVector3Array, hT: Transform3D, all: bool) -> void:
	var hip := hT.origin
	var A := PackedVector4Array()
	var B := PackedVector4Array()
	A.resize(16)
	B.resize(16)
	var ra := _cq_ra
	var stride := 0.0        # the most any leg joint has left hanging (kcM: how much of PAD_OVER is on)
	if _dg.is_empty():
		for e in 2:
			var h := J[e * 4]
			var k := J[e * 4 + 1]
			var a := J[e * 4 + 2]
			var t := J[e * 4 + 3]
			A[e] = Vector4(h.x, h.y, h.z, ra[e])
			B[e] = Vector4(k.x, k.y, k.z, 0.0)
			A[2 + e] = Vector4(k.x, k.y, k.z, ra[2 + e])
			B[2 + e] = Vector4(a.x, a.y, a.z, 0.0)
			if ra[e] > 0.0:
				stride = maxf(stride, 1.0 - absf(k.y - h.y) / maxf(h.distance_to(k), 1e-5))
			if ra[2 + e] > 0.0:
				stride = maxf(stride, 1.0 - absf(a.y - k.y) / maxf(k.distance_to(a), 1e-5))
			if ra[4 + e] > 0.0:                          # (_foot_ends)
				var f := (t - a).normalized()
				var n := (a - k).normalized()
				n = (n - f * n.dot(f)).normalized()
				a += n * _cq_sole[e * 2] - f * 0.022
				t += n * _cq_sole[e * 2 + 1] + f * FOOT_TOE
			A[4 + e] = Vector4(a.x, a.y, a.z, ra[4 + e])
			B[4 + e] = Vector4(t.x, t.y, t.z, 0.0)
	else:
		for i in 6:
			var ds := _digi_seg(i)
			var pa: Vector3 = ds["a"]
			var pb: Vector3 = ds["b"]
			A[i] = Vector4(pa.x, pa.y, pa.z, ra[i])
			B[i] = Vector4(pb.x, pb.y, pb.z, 0.0)
			if i < 4:
				stride = maxf(stride, 1.0 - absf(pb.y - pa.y) / maxf(pa.distance_to(pb), 1e-5))
	if J.size() > CAP_LEGS:                          # the arms' capsules are hard (w 1)
		for i in range(6, 14 if J.size() > 16 else 10):
			var pa := J[CAP_A[i]]
			var pb := J[CAP_B[i]]
			A[i] = Vector4(pa.x, pa.y, pa.z, ra[i])
			B[i] = Vector4(pb.x, pb.y, pb.z, 1.0)
	for q in _cq_seat.size():
		var seat: Array = _cq_seat[q]
		var pa: Vector3 = skeleton.get_bone_global_pose(seat[0]) * (seat[1] as Vector3)
		var pb: Vector3 = skeleton.get_bone_global_pose(seat[2]) * (seat[3] as Vector3)
		A[14 + q] = Vector4(pa.x, pa.y, pa.z, seat[4])
		B[14 + q] = Vector4(pb.x, pb.y, pb.z, 0.0)
	# the trunk's up for the tuck (kcU, as legCaps in 50-figure.js): the way from the hips to TUCK_UP turned from its
	# rest way, applied to +y; in a forward bend the band at the small of the back came out through a T-shirt
	var up := Vector3.UP
	var r1 := (J[9] - hip).normalized()
	if _cq_trunk.dot(r1) < 0.99999 and _cq_trunk != Vector3.ZERO:
		up = Quaternion(_cq_trunk, r1) * Vector3.UP
	var hull_up := smoothstep(0.45, 0.65, (hT.basis * _cq_hip_up).normalized().y) \
		* smoothstep(0.76, 0.88, (hip.y + skeleton.position.y / size) / maxf(_cq_hip_y, 0.3))
	var walks := smoothstep(0.02, 0.1, stride) * hull_up
	var E := PackedVector4Array()
	if all or not _cq_push.is_empty():
		E.resize(12)
		var reach := HULL_REACH / size
		var y0 := hip.y - 0.32 * _cq_hip_y
		var y1 := hip.y - 0.08 * _cq_hip_y
		for k in 12:
			var s := k % 6
			var i := (s >> 1) * 2 + (0 if k < 6 else 1)
			var ep := B[i] if s & 1 else A[i] if s == 4 else A[i].lerp(B[i], 0.5)
			# a point of a leg raised to the hips' height or over them (a high kick) tents nothing: the hull sets how far out
			# the cloth below the hips must reach at the point's bearing, so a foot at head height 1.3 m ahead held a whole
			# robe out level as a table under the leg. The point is drawn in to the body's axis as it nears the hips'
			# height, and left out above it; a stride's knee, a third of the way down and lower, is as it was
			# THE HULL'S REACH (the owner, 2026-11-30: "the running clip has a problem with long robes stretching in back").
			# The hull pushes the cloth below the hips out as far as each leg point lies from the body's axis, and a run's
			# trailing foot is 0.8 m behind it: an ankle-length robe was drawn out to the heel as a tongue a metre long,
			# its weave stretched. Cloth has no such reach. A point further out than HULL_REACH tents the robe only that
			# far, and the foot beyond it comes out from under the hem. A walk's stride (0.35 m) is inside it
			var x := ep.x - hip.x
			var z := ep.z - hip.z
			var r := _cq_er[k] * hull_up
			var l := sqrt(x * x + z * z)
			if l > reach:
				x *= reach / l
				z *= reach / l
			if ep.y > y0:
				var keep := 1.0 - smoothstep(y0, y1, ep.y)
				x *= keep
				z *= keep
				if keep <= 0.03:
					r = 0.0
			E[k] = Vector4(hip.x + x, ep.y, hip.z + z, r)
	for pm: ShaderMaterial in (_push_mats if all else _cq_push):
		# how far what it is worn as lies on a lap (_lay_lap), and the ground under one who sits there
		var c: Dictionary = _cloth.get(pm.get_meta("cloth", ""), {})
		pm.set_shader_parameter(&"kcLp", float(c.get("lap", 0.0)))
		pm.set_shader_parameter(&"kcLf", float(c.get("floor", -1e9)))
	if all:
		for pm: ShaderMaterial in _push_mats:
			pm.set_shader_parameter(&"kcA", A)
			pm.set_shader_parameter(&"kcB", B)
			pm.set_shader_parameter(&"kcH", hip)
			pm.set_shader_parameter(&"kcU", up)
			pm.set_shader_parameter(&"kcM", walks)
			pm.set_shader_parameter(&"kcE", E)
	else:
		for pm in _cq_push:
			pm.set_shader_parameter(&"kcA", A)
			pm.set_shader_parameter(&"kcB", B)
			pm.set_shader_parameter(&"kcH", hip)
			pm.set_shader_parameter(&"kcU", up)
			pm.set_shader_parameter(&"kcM", walks)
			pm.set_shader_parameter(&"kcE", E)
		for pm in _cq_draw:
			pm.set_shader_parameter(&"kcA", A)
			pm.set_shader_parameter(&"kcB", B)
			pm.set_shader_parameter(&"kcH", hip)
			pm.set_shader_parameter(&"kcU", up)
			pm.set_shader_parameter(&"kcM", walks)
		for pm in _cq_tuck:
			pm.set_shader_parameter(&"kcH", hip)
			pm.set_shader_parameter(&"kcU", up)
		# a top's front rides the spine, which leans as the figure does, and a skirt under it hangs from the hips: the skirt is
		# drawn in from further down, or its front comes through the top's at the hips
		for pm in _cq_under:
			pm.set_shader_parameter(&"kcH", hip - up * CROWD_TUCK)
	if not _cq_tilt.is_empty():
		var tilt := _caps_tilt(J, hT, A, B, hull_up)
		for pm in _cq_tilt:
			pm.set_shader_parameter(&"kcTl", tilt)


# what hangs a piece with no chains straight below the pelvis (kcTl, legCaps in 50-figure.js): the hips' whole turn from their
# rest undone, then turned the way the feet face (from a vector it read posture as a tilt, or missed a wide stance's roll)
func _caps_tilt(J: PackedVector3Array, hT: Transform3D, A: PackedVector4Array, B: PackedVector4Array, hull_up: float) -> Basis:
	var hip0 := skeleton.get_bone_global_rest(_hips)
	var turned := hT.basis.get_rotation_quaternion() * hip0.basis.get_rotation_quaternion().inverse()
	var f0 := _foot_face(true)
	var f1 := _foot_face(false)
	var tq := Quaternion(Vector3.UP, atan2(f1.x, f1.z) - atan2(f0.x, f0.z)) * turned.inverse()
	var ta := tq.get_angle()
	if ta > TILT_MAX:          # a run's lean undone in full folded the cloth over itself across the band it turns in
		tq = Quaternion.IDENTITY.slerp(tq, TILT_MAX / ta)
	# in a stride (kcM) it eases to the turn from the way down between the hip joints now to its rest's (legCaps in 50-figure.js)
	var t0 := ((skeleton.get_bone_global_rest(_cq_j[0]).origin + skeleton.get_bone_global_rest(_cq_j[4]).origin) * 0.5 - hip0.origin).normalized()
	var t1 := ((J[0] + J[4]) * 0.5 - hT.origin).normalized()
	var tv := Quaternion(t1, t0) if t0.dot(t1) < 0.99999 else Quaternion.IDENTITY
	# (how far the thighs are apart fore and aft, the way the feet face: a stride; not kcM, nor one thigh's lean)
	var sw := 0.0
	for k in 2:
		sw += (-1.0 if k == 1 else 1.0) * Vector3(B[k].x - A[k].x, B[k].y - A[k].y, B[k].z - A[k].z).normalized().dot(f1)
	tq = tq.slerp(tv, smoothstep(0.2, 0.5, absf(sw)))
	if hull_up < 1.0:
		tq = tq.slerp(Quaternion.IDENTITY, 1.0 - hull_up)
	return Basis(tq)


var _hem_low := 0.0


# A foot's capsule (footEnds in 50-figure.js): the bones run along the top of the foot, ankle to ball, so it is moved down to
# the sole (the way the shin comes in, square to the foot) and out to the toes. pa, pb the ankle and the ball
const TILT_MAX := 0.35
const FOOT_SOLE := 0.012
const FOOT_TOE := 0.03


# the way the feet face, level: heel to toes, both feet (at rest, or now)
func _foot_face(rest: bool) -> Vector3:
	var lu := skeleton.find_bone("LeftUpLeg")
	var ru := skeleton.find_bone("RightUpLeg")
	var hL := skeleton.get_bone_global_rest(lu).origin if rest else _gp(lu).origin
	var hR := skeleton.get_bone_global_rest(ru).origin if rest else _gp(ru).origin
	var hF := Vector3(hR.z - hL.z, 0.0, hL.x - hR.x)
	hF = hF.normalized() if hF.length_squared() > 1e-8 else Vector3(0, 0, 1)
	var v := Vector3.ZERO
	for side in ["Left", "Right"]:
		var a := skeleton.find_bone(side + "Foot")
		var b := skeleton.find_bone(side + "ToeBase")
		if a < 0 or b < 0:
			continue
		var d := (skeleton.get_bone_global_rest(b).origin - skeleton.get_bone_global_rest(a).origin) if rest else (_gp(b).origin - _gp(a).origin)
		d.y = 0.0
		if d.dot(hF) > 0.02:
			v += d
	return v.normalized() if v.length_squared() > 1e-8 else hF


func _foot_r(cp: Dictionary) -> float:
	return maxf(float(cp["rb"]), 0.05)


func _foot_ends(sd: int, r: float, pa: Vector3, pb: Vector3) -> Array:
	var side: String = ["Left", "Right"][sd]
	var knee := _gp(skeleton.find_bone(side + "Leg")).origin
	var ya := skeleton.get_bone_global_rest(skeleton.find_bone("LeftFoot")).origin.y
	var yb := skeleton.get_bone_global_rest(skeleton.find_bone("LeftToeBase")).origin.y
	var n := (pa - knee).normalized()
	var f := (pb - pa).normalized()
	n = (n - f * n.dot(f)).normalized()
	return [pa + n * (ya + FOOT_SOLE - r) - f * 0.022, pb + n * (yb + FOOT_SOLE - r) + f * FOOT_TOE]


# twin of bodyFix in 50-figure.js: each limb a segment with its capsule's radius (the body's tapered ra to rb, an arm
# one radius) kept BF clear of the others'. A leg in the top of an upper arm swings the thigh out to its side at the
# hip (LEGSWING at most; a knee before the belly is left be); two thighs that overlap each turn out by half; then each
# upper arm turns at the shoulder (against the trunk its elbow's end only, UPLOW on, and not the top of the chest),
# and the forearm and hand to the knuckles at the elbow, out of the trunk (above the pelvis the chain through
# skel.trunk), both legs (a giant's lower arm out of its side's upper arm too) and the other arm of its pair (its upper
# arm and forearm), twice over
const BF := 0.008
const LEGSWING := 0.35
const UPLOW := 0.7
const BFRELAX := 0.25                    # the kept turns ease back to the clip's over this much clip time
const BFSPEED := 2.5                     # a push turns a bone at most this many radians a clip second
const BFARM := 1.2                       # an arm's kept turn at most (a thigh's LEGSWING)
const BF_TURNS := ["LeftUpLeg", "RightUpLeg", "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "Left2Arm", "Right2Arm", "Left2ForeArm", "Right2ForeArm"]
var _bf_kept := {}                       # bone name -> Quaternion: the turns kept from the frame before
var _bf_clip := {}                       # bone name -> the clip's turn this frame, before bodyFix
var _bf_last := -1.0
var _bf_step := 1e9
var _near := {"s": 0.0, "t": 0.0, "d": 0.0, "c1": Vector3.ZERO, "c2": Vector3.ZERO}


# the closest points of segments p1-q1 and p2-q2 (c1 at s along the first, c2 at t along the second)
func _closest(p1: Vector3, q1: Vector3, p2: Vector3, q2: Vector3) -> Dictionary:
	var d1 := q1 - p1
	var d2 := q2 - p2
	var r := p1 - p2
	var a := d1.dot(d1)
	var e := d2.dot(d2)
	var f := d2.dot(r)
	var s := 0.0
	var t := 0.0
	if a > 1e-12 and e > 1e-12:
		var c := d1.dot(r)
		var bb := d1.dot(d2)
		var den := a * e - bb * bb
		s = clampf((bb * f - c * e) / den, 0.0, 1.0) if den > 1e-12 else 0.0
		t = (bb * s + f) / e
		if t < 0.0:
			t = 0.0
			s = clampf(-c / a, 0.0, 1.0)
		elif t > 1.0:
			t = 1.0
			s = clampf((bb - c) / a, 0.0, 1.0)
	elif e > 1e-12:
		t = clampf(f / e, 0.0, 1.0)
	elif a > 1e-12:
		s = clampf(-d1.dot(r) / a, 0.0, 1.0)
	_near["c1"] = p1 + d1 * s
	_near["c2"] = p2 + d2 * t
	_near["s"] = s
	_near["t"] = t
	_near["d"] = (_near["c1"] as Vector3).distance_to(_near["c2"])
	return _near


# turn bone b about its origin so that its point p moves by d along way
func _push_turn(b: int, p: Vector3, way: Vector3, d: float) -> void:
	var from := p - _gp(b).origin
	if from.length() < 1e-4:
		return
	var nm := skeleton.get_bone_name(b)
	if not _bf_clip.has(nm):
		_bf_clip[nm] = skeleton.get_bone_pose_rotation(b)
	var q := Quaternion(from.normalized(), (from + way * d).normalized())
	var a := 2.0 * acos(minf(1.0, absf(q.w)))
	if a > _bf_step:                      # at most BFSPEED a clip second; the kept turn carries it on
		q = q.slerp(Quaternion(), 1.0 - _bf_step / a)
	_turn(b, q)


# a capsule's radius at t along it; a trunk section's (an ellipse, o.ell) the way the limb lies from its axis (the gap
# c2 to c1 that _closest just found)
func _rad(o: Dictionary, t: float) -> float:
	if not o.has("ell"):
		return float(o["ra"]) + (float(o["rb"]) - float(o["ra"])) * t
	var e: Dictionary = o["ell"]
	var a := lerpf(e["w0"], e["w1"], t)
	var b := lerpf(e["d0"], e["d1"], t)
	var g: Vector3 = _near["c1"] - _near["c2"]
	var x := g.dot((e["S0"] as Vector3).lerp(e["S1"], t).normalized())
	var z := g.dot((e["F0"] as Vector3).lerp(e["F1"], t).normalized())
	var n := sqrt(x * x + z * z)
	return a * b / sqrt(b * b * x * x / (n * n) + a * a * z * z / (n * n)) if n > 1e-9 else b


func _ends(o: Dictionary) -> Dictionary:
	o["A"] = _gp(o["a"]).origin
	o["B"] = _gp(o["b"]).origin
	return o


func _cap_of(bone: String) -> Dictionary:
	var i := skeleton.find_bone(bone)
	for cp in _caps:
		if cp.get("pa") == null and int(cp["a"]) == i:
			return cp
	return {}


# a leg's point (c1 = c2 + gap) swings out to its side along the hips' side axis (always out: the push never jumps
# from one side to the other between frames) by the depth over how far out the gap already points (at least 0.35),
# which falls to nothing as the leg clears; the kept turn is held to LEGSWING
func _leg_out(o: Dictionary, R: float, side: Vector3) -> void:
	var way := side * (1.0 if String(o["n"]).begins_with("Left") else -1.0)
	var gap: Vector3 = _near["c1"] - _near["c2"]
	var g := gap.length()
	var k := (R - g) / maxf(0.35, gap.dot(way) / g if g > 1e-6 else 0.0)
	var thigh := skeleton.find_bone(String(o["n"]).trim_suffix("UpLeg").trim_suffix("Leg") + "UpLeg")
	if k > 0.0:
		_push_turn(thigh, _near["c1"], way, k)


# the trunk as it stands: skel.trunk's sections, each {p: its middle, F and S: its forward and left, w and d: half its width and depth},
# as much wider than at rest as the chest's capsule is
# (quick: each section on the one before, which is the same but for the last digits; _body_fix is as it always was)
func _trunk_now(chest: Dictionary, quick := false) -> Array:
	var kk := 1.0
	for c in skel.get("colliders", []):
		if int(c["a"]) == int(chest["a"]) and int(c["b"]) == int(chest["b"]) and not c.has("pa"):
			kk = float(chest["r"]) / float(c["r"])
	var pts := []
	var g := Transform3D.IDENTITY
	var on := -1
	for t in skel.get("trunk", []):
		var j := int(t["j"])
		g = g * skeleton.get_bone_pose(j) if quick and on >= 0 and skeleton.get_bone_parent(j) == on else _gp(j)
		on = j
		var w := g.basis.get_rotation_quaternion() * skeleton.get_bone_global_rest(j).basis.get_rotation_quaternion().inverse()
		var F := w * Vector3(0, 0, 1)
		pts.append({"p": g.origin + F * (float(t["f"]) * kk), "F": F, "S": w * Vector3(1, 0, 0), "w": float(t["w"]) * kk, "d": float(t["d"]) * kk})
	return pts


# (`feet`: where the legs, having made way, have to leave them)
func _body_fix(feet := []) -> void:
	if _caps.is_empty() or _clip == "" or body_fix_off:
		_bf_kept = {}
		_bf_last = -1.0
		return
	# the turns kept from the frame before, easing back to the clip's as the clip moves on (by its own time)
	var tc := player.current_animation_position
	var dur := player.current_animation_length
	var mv := 1e9 if _bf_last < 0.0 else absf(tc - _bf_last)
	if mv > dur / 2.0 and _bf_last >= 0.0:
		mv = maxf(0.0, dur - mv)
	_bf_last = tc
	var relax := 1.0 - exp(-mv / BFRELAX)
	_bf_step = mv * BFSPEED
	_bf_clip = {}
	for nm in _bf_kept:
		var bi := skeleton.find_bone(nm)
		_bf_clip[nm] = skeleton.get_bone_pose_rotation(bi).normalized()
		_bf_kept[nm] = (_bf_kept[nm] as Quaternion).normalized().slerp(Quaternion(), relax)
		skeleton.set_bone_pose_rotation(bi, ((_bf_clip[nm] as Quaternion) * (_bf_kept[nm] as Quaternion)).normalized())
	var trunk := []
	var legs := []
	var chest = null
	var hips_i := skeleton.find_bone("Hips")
	var sp1 := skeleton.find_bone("Spine1")
	for cp in _caps:
		if cp.get("pa") != null:            # the seat: the trunk's capsule stands for the pelvis here
			continue
		var n := skeleton.get_bone_name(int(cp["a"]))
		var o := {"a": int(cp["a"]), "b": int(cp["b"]), "ra": float(cp["ra"]), "rb": float(cp["rb"]), "r": float(cp["r"]), "n": n}
		if o["a"] == hips_i or o["a"] == sp1:
			trunk.append(o)
			if o["a"] == sp1:
				chest = o
		elif n in ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"]:
			legs.append(o)
	var lu := skeleton.find_bone("LeftUpLeg")
	var ru := skeleton.find_bone("RightUpLeg")
	var side := (_gp(lu).origin - _gp(ru).origin).normalized() if lu >= 0 and ru >= 0 else Vector3.ZERO
	var arms := [["LeftArm", "LeftForeArm", "LeftHand", "LeftHandMiddle1", ""], ["RightArm", "RightForeArm", "RightHand", "RightHandMiddle1", ""],
			["Left2Arm", "Left2ForeArm", "Left2Hand", "Left2HandMiddle1", "Left"], ["Right2Arm", "Right2ForeArm", "Right2Hand", "Right2HandMiddle1", "Right"]]
	if not four_arms:                         # a body without the mod carries the lower arms' joints unused
		arms.resize(2)
	# the legs, out of the top of each upper arm
	if side != Vector3.ZERO:
		for arm in arms:
			var cu := _cap_of(arm[0])
			if cu.is_empty():
				continue
			for o in legs:
				_ends(o)
				var s0 := _gp(skeleton.find_bone(arm[0])).origin
				var top := s0.lerp(_gp(skeleton.find_bone(arm[1])).origin, 0.3)
				var hit := _closest(o["A"], o["B"], s0, top)
				var R := float(cu["r"]) + _rad(o, hit["s"]) + BF
				if R > float(hit["d"]):
					_leg_out(o, R, side)
	# two thighs that overlap: closest points of the two segments
	var tl = null
	var tr = null
	for o in legs:
		if o["n"] == "LeftUpLeg":
			tl = o
		if o["n"] == "RightUpLeg":
			tr = o
	if tl != null and tr != null:
		var hl := _gp(tl["a"]).origin
		var kl := _gp(tl["b"]).origin
		var hr := _gp(tr["a"]).origin
		var kr := _gp(tr["b"]).origin
		var need := float(tl["r"]) + float(tr["r"]) + 0.004
		var gap := kl.distance_to(kr)
		if gap < need:
			var sep := kl - kr
			sep.y = 0.0
			if sep.length_squared() < 1e-8:
				sep = Vector3(1, 0, 0)
			sep = sep.normalized() * ((need - gap) / 2.0)
			_turn(tl["a"], Quaternion((kl - hl).normalized(), (kl + sep - hl).normalized()))
			_turn(tr["a"], Quaternion((kr - hr).normalized(), (kr - sep - hr).normalized()))
	if not feet.is_empty():
		for nm: String in ["LeftUpLeg", "RightUpLeg"]:
			if _bf_clip.has(nm):
				_bf_keep(nm)
				_bf_clip.erase(nm)
		_feet_back(feet)
	# the arms, out of the trunk and the legs as these now stand. Above the pelvis the trunk is the chain through
	# skel.trunk (each spine joint's cross-section, an ellipse whose middle lies forward of the joint), scaled as the
	# chest capsule's radius by the morph; the hand keeps the wrist's radius
	for o in trunk:
		_ends(o)
	for o in legs:
		_ends(o)
	var pts := _trunk_now(chest) if chest != null else []
	if pts.size() > 1:
		trunk.erase(chest)
		for i in range(1, pts.size()):
			var u: Dictionary = pts[i - 1]
			var v: Dictionary = pts[i]
			trunk.append({"A": u["p"], "B": v["p"], "n": "", "top": i == pts.size() - 1,
				"ell": {"w0": u["w"], "w1": v["w"], "d0": u["d"], "d1": v["d"], "F0": u["F"], "F1": v["F"], "S0": u["S"], "S1": v["S"]}})
	var skull := {}
	var fp := _face_point("head")
	if fp.size() > 1 and float(fp[1]) > 0.0:
		skull = {"A": fp[0], "B": fp[0], "ra": float(fp[1]), "rb": float(fp[1]), "n": "", "head": true}
	for arm in arms:
		var b0 := skeleton.find_bone(arm[0])
		var b1 := skeleton.find_bone(arm[1])
		var b2 := skeleton.find_bone(arm[2])
		var b3 := skeleton.find_bone(arm[3])
		var cu := _cap_of(arm[0])
		var cf := _cap_of(arm[1])
		if b0 < 0 or cu.is_empty() or cf.is_empty():
			continue
		var obs := trunk + legs
		# the skull: the upper arm from 0.4 of its length keeps out of it (the forearm and hand may come to it)
		if not skull.is_empty():
			obs.append(skull)
		var bf_group := ""
		for c_bf in skel.get("clips", []):
			if c_bf["name"] == _clip:
				bf_group = c_bf.get("group", "")
				break
		var climb_copy: bool = bf_group == "climb" or _clip.contains("climb") or _clip.contains("ladder")
		if not climb_copy and arm[4] != "":
			var b_ua := skeleton.find_bone(arm[4] + "Arm")
			var b_uh := skeleton.find_bone(arm[4] + "Hand")
			if b_ua >= 0 and b_uh >= 0 and b2 >= 0:
				var u_reach := (_gp(b_uh).origin - _gp(b_ua).origin).normalized()
				var l_reach := (_gp(b2).origin - _gp(b0).origin).normalized()
				if u_reach.y > 0.35 and l_reach.y > 0.35 and u_reach.dot(l_reach) > 0.70:
					climb_copy = true
		if arm[4] != "" and not climb_copy:   # a giant's lower arm: its side's upper arm too (except vertical ladder reach)
			for cp in _caps:
				if cp.get("pa") == null and (int(cp["a"]) == skeleton.find_bone(arm[4] + "Arm") or int(cp["a"]) == skeleton.find_bone(arm[4] + "ForeArm")):
					obs.append(_ends({"a": int(cp["a"]), "b": int(cp["b"]), "ra": float(cp["r"]), "rb": float(cp["r"]), "r": float(cp["r"]), "n": ""}))
		# the other arm of the pair, as it stands, for the forearm only (Arms folded: each wrist sank 2.5 to 3 cm into
		# the other arm), at its narrow end's radius (the elbow's, the wrist's: one radius overstated them by 2 cm)
		var chj := skeleton.find_bone("Spine2") if skeleton.find_bone("Spine2") >= 0 else sp1
		var ch_f := Vector3(0, 0, 1)
		if chj >= 0:
			ch_f = (_gp(chj).basis.get_rotation_quaternion() * skeleton.get_bone_global_rest(chj).basis.get_rotation_quaternion().inverse()) * ch_f
		# (not while both hands hold one prop: the two-hand solve places the left arm)
		for ob in arms:
			if ob == arm or (ob[4] == "") != (arm[4] == "") or not _support().is_empty():
				continue
			for cp in _caps:
				if cp.get("pa") == null and (int(cp["a"]) == skeleton.find_bone(ob[0]) or int(cp["a"]) == skeleton.find_bone(ob[1])):
					obs.append(_ends({"a": int(cp["a"]), "b": int(cp["b"]), "ra": float(cp["rb"]), "rb": float(cp["rb"]), "r": float(cp["rb"]), "n": "", "arm": true}))
		for it in 2:
			var sA := _gp(b0).origin
			var sB := _gp(b1).origin
			var low := sA.lerp(sB, UPLOW)
			var worst := 0.0
			var p := Vector3.ZERO
			var way := Vector3.ZERO
			for o in obs:
				# against the trunk only the elbow's end at its own (tapering) radius, and not the top of the chest
				var on_trunk: bool = trunk.has(o) and not o.has("head")
				if (on_trunk and o.get("top", false)) or o.has("arm"):
					continue
				var hit := _closest(low if on_trunk else (sA.lerp(sB, 0.4) if o.has("head") else sA), sB, o["A"], o["B"])
				var r_up := float(cu["ra"]) + (float(cu["rb"]) - float(cu["ra"])) * (UPLOW + (1.0 - UPLOW) * float(hit["s"])) if on_trunk else float(cu["r"])
				var dep := r_up + _rad(o, hit["t"]) + BF - float(hit["d"])
				if dep > worst and float(hit["d"]) > 1e-6:
					worst = dep
					p = hit["c1"]
					way = ((hit["c1"] as Vector3) - (hit["c2"] as Vector3)) / float(hit["d"])
			if worst > 0.0:
				_push_turn(b0, p, way, worst)
			var eA := _gp(b1).origin
			var eB := _gp(b2).origin
			worst = 0.0
			for o in obs:
				if o.has("head"):
					continue
				for k in 2:
					# the other arm: the forearm to the wrist only (a hand may hold the other arm, its fingers round it)
					if k == 1 and (b3 < 0 or o.has("arm")):
						continue
					var hit := _closest(eB if k == 1 else eA, _gp(b3).origin if k == 1 else eB, o["A"], o["B"])
					var dep := float(cf["rb"] if k == 1 else cf["r"]) + _rad(o, hit["t"]) + BF - float(hit["d"])
					if o.has("arm"):
						# folded forearms lie stacked: the forearm in front of the other arm comes forward out of it
						# along the chest's forward axis, by the least that clears, and the one behind stays (each out
						# of the other in turn ratcheted both forward; the gap's way lifted the hand to the collarbone)
						var R := lerpf(float(cf["ra"]), float(cf["rb"]), float(hit["s"])) + _rad(o, hit["t"])
						var ax := ((o["B"] as Vector3) - (o["A"] as Vector3)).normalized()
						if R > float(hit["d"]) and float(hit["d"]) > 1e-6 and absf(ch_f.dot(ax)) < 0.9:
							var g: Vector3 = (hit["c1"] as Vector3) - (hit["c2"] as Vector3)
							var gf := g.dot(ch_f)
							if gf >= 0.0:
								var kk := -gf + sqrt(maxf(0.0, gf * gf - g.length_squared() + R * R))
								if kk > worst:
									worst = kk
									p = hit["c1"]
									way = ch_f
							continue
						dep = R - float(hit["d"])
					if dep > worst and float(hit["d"]) > 1e-6:
						worst = dep
						p = hit["c1"]
						way = ((hit["c1"] as Vector3) - (hit["c2"] as Vector3)) / float(hit["d"])
			# a point at the elbow is the upper arm's to clear
			if worst > 0.0 and p.distance_to(eA) > 0.05:
				_push_turn(b1, p, way, worst)
	for nm in _bf_clip:
		_bf_keep(nm)


# what this frame turned a bone, kept for the next (a thigh's at most LEGSWING, an arm's BFARM)
func _bf_keep(nm: String) -> void:
	var bi := skeleton.find_bone(nm)
	var k: Quaternion = ((_bf_clip[nm] as Quaternion).normalized().inverse() * skeleton.get_bone_pose_rotation(bi).normalized()).normalized()
	var lim := LEGSWING if nm.ends_with("UpLeg") else BFARM
	var ang := 2.0 * acos(minf(1.0, absf(k.w)))
	if ang > lim:
		k = k.slerp(Quaternion(), 1.0 - lim / ang).normalized()
		skeleton.set_bone_pose_rotation(bi, ((_bf_clip[nm] as Quaternion) * k).normalized())
	_bf_kept[nm] = k


func _keep_len(ch: Dictionary) -> void:
	var x: Array = ch["x"]
	var ln: Array = ch["ll"] if ch.get("laid", false) else ch["len"]
	for k in range(1, x.size()):
		var d: Vector3 = x[k] - x[k - 1]
		var l := d.length()
		if l > 1e-9:
			x[k] = x[k - 1] + d * (float(ln[k - 1]) / l)


# ---- the lower arms of a body with a second pair (a mod; the twin of arms2() in 50-figure.js) ----
# No clip moves Left2Arm...: each frame they take a pose from the upper pair's: in most clips a guard pose of their own
# (GUARD) plus a share of the upper arms' motion (SHARE by clip group), in climbing, swimming and falling the upper
# arms' motion whole; with no clip they hang as the upper pair does. They follow with a lag; _body_fix keeps them out
# of the body and the upper arms; the empty hands close loosely while they guard
const LOW_LAG := 0.09
const GUARD := {"Arm": {"add": 0.0, "flex": 6.0}, "ForeArm": {"flex": 72.0}}
const COPY := {"climb": true, "swim": true, "hurt": true}
const SHARE := {"idle": 0.4, "move": 0.55, "melee": 0.3, "ranged": 0.2, "defend": 0.6, "life": 0.25, "work": 0.35}
const CLOSE := 0.45
var _low := []
var _low_w := 0.0


func _hands() -> Array:
	var out := []
	for sd in ["R", "L", "R2", "L2"]:
		if skel.has("hands") and skel["hands"].has(sd):
			out.append(sd)
	return out


func _low_setup() -> void:
	_low = []
	var J: Array = skel["joints"]
	var wq := []
	var wp := []
	for i in J.size():
		var q := KChar._q(J[i]["r"])
		var t := KChar._v(J[i]["t"])
		var par := int(J[i]["parent"])
		if par >= 0:
			t = wp[par] + wq[par] * t
			q = wq[par] * q
		wq.append(q)
		wp.append(t)
	for i in J.size():
		var nm: String = J[i]["name"]
		var side := "Left" if nm.begins_with("Left2") else "Right" if nm.begins_with("Right2") else ""
		if side == "":
			continue
		var part := nm.substr(side.length() + 1)
		var s := skeleton.find_bone(side + part)
		if s < 0:
			continue
		var sx := 1.0 if side == "Left" else -1.0
		var R := Quaternion()
		if GUARD.has(part):
			var g: Dictionary = GUARD[part]
			var dir := Vector3(sx, -1, 0).normalized()
			for k in J.size():
				if int(J[k]["parent"]) == i:
					dir = (wp[k] - wp[i]).normalized()
					break
			if g.get("add", 0.0) != 0.0:
				R = Quaternion(Vector3(0, 0, 1), deg_to_rad(-sx * g["add"])) * R
			if g.has("flex") and part == "Arm":
				R = Quaternion(Vector3(1, 0, 0), deg_to_rad(-g["flex"])) * R
			elif g.has("flex"):
				R = Quaternion(dir.cross(Vector3(0, 0, 1)).normalized(), deg_to_rad(g["flex"])) * R
		var rest := KChar._q(J[i]["r"])
		_low.append({"s": s, "d": i, "rest": rest, "rest_s": KChar._q(J[s]["r"]), "guard": wq[i].inverse() * R * wq[i], "cur": rest})


func _arms2(dt: float) -> void:
	if _low.is_empty() or not four_arms:
		return
	var group := ""
	for c in skel.get("clips", []):
		if c["name"] == _clip:
			group = c.get("group", "")
	var copy: bool = COPY.has(group)
	var want := 0.0 if _clip == "" or copy else 1.0
	var k := 1.0 if _clip == "" or copy else float(SHARE.get(group, 0.4))
	var a := 1.0 if dt < 0.0 else 1.0 - exp(-dt / LOW_LAG)
	var aw := 1.0 if dt < 0.0 else 1.0 - exp(-dt / 0.3)
	_low_w += (want - _low_w) * aw
	for L in _low:
		var delta: Quaternion = L["rest_s"].inverse() * skeleton.get_bone_pose_rotation(L["s"])
		var target: Quaternion = L["rest"] * Quaternion().slerp(L["guard"], _low_w) * Quaternion().slerp(delta, k)
		L["cur"] = (L["cur"] as Quaternion).slerp(target.normalized(), a)
		skeleton.set_bone_pose_rotation(L["d"], L["cur"])
	for sd in ["L2", "R2"]:
		if not skel.get("hands", {}).has(sd) or held.get(sd) != null or _low_w <= 0.0:
			continue
		var h: Dictionary = skel["hands"][sd]
		for c in (h["curls"]["fist"] if h.has("curls") else h["curl"]):
			var i: int = int(c[0])
			skeleton.set_bone_pose_rotation(i, skeleton.get_bone_pose_rotation(i) * Quaternion().slerp(Quaternion(c[1], c[2], c[3], c[4]), CLOSE * _low_w))


# ---- the tail and an animal head's jaw (the twin of tail() and jaw() in 50-figure.js; core/charactermodels/tools/mods.py) ----
# The tail's joints (Tail1..., tools/tail.py) are on every skeleton; no clip moves them. Each frame, when a mod with a
# tail is worn, they run as a spring chain at 60 Hz: each point pulled toward its rest carried by the hips (swayed about
# the hips' up axis, kit tail.sway) by its stiffness (kit tail.stiff), a little gravity and damping, segment lengths
# kept, out of the thighs' and shins' capsules by its radius plus pad and above the floor; the joints then turn to the
# points. A head with a jaw opens it about its hinge (kit jaw.pivot, Head's frame) now and then, as a breath.
var _tl := {}                            # {spec, ids, x, xp, tw, rest, acc, reset} while a tail is worn
var _jaw_spec := {}
var _nh_t := 0.0
var jaw_open = null                      # 0..1 holds the jaw open (tools, tests)


func _tail_setup(it) -> void:
	# (the last tail's joints back to the skeleton's rest: a species' chain (tail.rest) moved them)
	if not _tl.is_empty():
		for i in _tl["ids"]:
			skeleton.set_bone_pose_rotation(i, KChar._q(skel["joints"][i]["r"]))
			skeleton.set_bone_pose_position(i, morph["t"][i])
	if it == null or not it.has("tail"):
		_tl = {}
		return
	var ids := []
	for n in it["tail"]["joints"]:
		var i := skeleton.find_bone(n)
		if i < 0:
			_tl = {}
			return
		ids.append(i)
	_tl = {"spec": it["tail"], "ids": ids, "x": [], "xp": [], "tw": [], "rest": [], "acc": 0.0, "reset": true}


func _tail_rest() -> void:
	# a species' tail (tools/tails.py) carries its own chain (tail.rest: Tail2 on, the hips' frame at bind): those
	# joints take it, scaled as the morphs scale the skeleton's own offsets (the twin of tailRest)
	var r := []
	var p := Vector3.ZERO
	var own = _tl["spec"].get("rest", null)
	var ids: Array = _tl["ids"]
	for k in ids.size():
		var i: int = ids[k]
		if own != null and k > 0 and k - 1 < own.size():
			var l0 := KChar._v(skel["joints"][i]["t"]).length()
			var l1 := (morph["t"][i] as Vector3).length()
			skeleton.set_bone_pose_position(i, KChar._v(own[k - 1]) * (l1 / l0 if l0 > 1e-6 else 1.0))
		p += skeleton.get_bone_pose_position(i)
		r.append(p)
	var last: int = _tl["ids"][-1]
	var lr := KChar._v(skel["joints"][last]["t"]).length()
	var k := skeleton.get_bone_pose_position(last).length() / lr if lr > 1e-6 else 1.0
	r.append(p + KChar._v(_tl["spec"]["tip"]) * k)
	_tl["rest"] = r


func _tail_targets(sway: float) -> Array:
	var H := _gp(_hips)
	var sw: Dictionary = _tl["spec"].get("sway", {})
	var deg: float = float(sw.get("deg", 0.0)) * sway
	var root: float = float(sw.get("root", 0.0))
	var R: Array = _tl["rest"]
	var n := R.size()
	var out := []
	for k in n:
		var a := deg * (root + (1.0 - root) * float(k) / float(n - 1)) * PI / 180.0
		out.append(H * ((R[k] - R[0]).rotated(Vector3.UP, a) + R[0]))
	return out


func _tail(dt: float) -> void:
	if _tl.is_empty():
		return
	_tail_rest()
	var spec: Dictionary = _tl["spec"]
	var per := float(spec.get("sway", {}).get("period", 3.0))
	var playing := _clip != ""
	_tl["tw"] = _tail_targets(sin(2.0 * PI * _nh_t / per) if playing else 0.0)
	var tw: Array = _tl["tw"]
	var n := tw.size()
	var rad: Array = spec["radius"]
	var pad := float(spec.get("pad", 0.0))
	var floor_y := -skeleton.position.y / size
	if dt < 0.0 or _tl["reset"] or _tl["x"].size() != n or (_tl["x"][0] - tw[0]).length() > 0.4:
		_tl["x"] = tw.duplicate()
		_tl["xp"] = tw.duplicate()
		_tl["reset"] = false
		_tl["acc"] = 0.0
	# the legs' capsules (thighs and shins: not the seat, which the tail's root lies in), in the skeleton's space
	var W := []
	if not _dg.is_empty():
		for di in 6:
			var ds := _digi_seg(di)
			if not ds.is_empty():
				W.append({"a": ds["a"], "b": ds["b"], "ra": float(ds["ra"]), "rb": float(ds["rb"])})
	else:
		for cp in _caps:
			var nm := skeleton.get_bone_name(cp["a"])
			if cp.get("pa") != null or not (nm.contains("Leg") or nm.contains("Foot") or nm.contains("Toe")):
				continue
			var ends := _cap_ends(cp)
			W.append({"a": ends[0], "b": ends[1], "ra": float(cp.get("ra", cp["r"])), "rb": float(cp.get("rb", cp["r"]))})
	var L := []
	for k in range(1, n):
		L.append((tw[k] - tw[k - 1]).length())
	var x: Array = _tl["x"]
	var xp: Array = _tl["xp"]
	var stiff: Array = spec["stiff"]
	var grav := float(spec.get("grav", 0.0)) / size
	var damp := float(spec.get("damp", 0.0))
	var h := C_STEP
	_tl["acc"] = minf(float(_tl["acc"]) + dt, 4 * C_STEP) if dt > 0.0 else 0.0
	while _tl["acc"] >= h:
		_tl["acc"] -= h
		x[0] = tw[0]
		xp[0] = tw[0]
		for k in range(1, n):
			var v: Vector3 = x[k] - xp[k]
			xp[k] = x[k]
			var q: Vector3 = x[k] + v * (1.0 - damp)
			q.y -= grav * h * h
			x[k] = q.lerp(tw[k], 1.0 - pow(1.0 - float(stiff[mini(k, stiff.size() - 1)]), h * 60.0))
		_tail_constrain(x, W, L, rad, pad, floor_y)
	if dt < 0.0:
		_tail_constrain(x, W, L, rad, pad, floor_y)
	# the joints turn to the points: each segment's rest direction (no sway) onto its direction now
	var rest := _tail_targets(0.0)
	var hq := _gp(_hips).basis.get_rotation_quaternion()
	var prev := hq
	var ids: Array = _tl["ids"]
	for k in ids.size():
		var a: Vector3 = (rest[k + 1] - rest[k]).normalized()
		var b: Vector3 = (x[k + 1] - x[k]).normalized()
		var wq := Quaternion(a, b) * hq
		skeleton.set_bone_pose_rotation(ids[k], prev.inverse() * wq)
		prev = wq


func _tail_constrain(x: Array, W: Array, L: Array, rad: Array, pad: float, floor_y: float) -> void:
	var n := x.size()
	for it in 2:
		for k in range(1, n):
			var d: Vector3 = x[k] - x[k - 1]
			if d.length() > 1e-9:
				x[k] = x[k - 1] + d * (float(L[k - 1]) / d.length())
			var r := float(rad[mini(k, rad.size() - 1)]) + pad
			for w in W:
				var ab: Vector3 = w["b"] - w["a"]
				var t := clampf((x[k] - w["a"]).dot(ab) / ab.length_squared(), 0.0, 1.0) if ab.length_squared() > 1e-12 else 0.0
				var c: Vector3 = w["a"] + ab * t
				var want: float = w["ra"] + (w["rb"] - w["ra"]) * t + r
				var o: Vector3 = x[k] - c
				var q := o.length()
				if q < want:
					if q < 1e-6:
						o = Vector3(0, 0, -1)
						q = 1.0
					x[k] = c + o * (want / q)
			var fl := floor_y + float(rad[mini(k, rad.size() - 1)])
			if x[k].y < fl:
				x[k].y = fl


func tail_state() -> Dictionary:
	return _tl


# ---- digitigrade legs (the twin of digitigrade() in 50-figure.js; core/charactermodels/tools/digitigrade.py) ----
var _dg := {}


static func _from_to(a: Vector3, b: Vector3) -> Quaternion:
	var an := a.normalized()
	var bn := b.normalized()
	var d := an.dot(bn)
	if d > 0.999999:
		return Quaternion.IDENTITY
	if d < -0.999999:
		var ortho := Vector3.RIGHT.cross(an)
		if ortho.length_squared() < 1e-6:
			ortho = Vector3.UP.cross(an)
		return Quaternion(ortho.normalized(), PI)
	return Quaternion(an, bn)


func _digi_setup(it) -> void:
	if not _dg.is_empty():
		for i in _dg["all"]:
			skeleton.set_bone_pose_rotation(i, KChar._q(skel["joints"][i]["r"]))
			skeleton.set_bone_pose_position(i, morph["t"][i])
	if it == null or not it.has("digitigrade"):
		_dg = {}
		return
	var spec: Dictionary = it["digitigrade"]
	var sides := []
	var all := []
	var bind := []
	for j in skel["joints"]:
		bind.append(KChar._v(j["t"]))
	var f0 := KChar.fk(skel, bind)
	for k in 2:
		var sd: String = ["Left", "Right"][k]
		var s := {
			"sd": sd,
			"sx": 1.0 if k == 0 else -1.0,
			"up": skeleton.find_bone(sd + "UpLeg"),
			"leg": skeleton.find_bone(sd + "Leg"),
			"foot": skeleton.find_bone(sd + "Foot"),
			"toe": skeleton.find_bone(sd + "ToeBase"),
			"dt": skeleton.find_bone(sd + "DigiThigh"),
			"ds": skeleton.find_bone(sd + "DigiShin"),
			"dh": skeleton.find_bone(sd + "DigiHock"),
			"dp": skeleton.find_bone(sd + "DigiPaw"),
		}
		for key in ["up", "leg", "foot", "toe", "dt", "ds", "dh", "dp"]:
			if int(s[key]) < 0:
				_dg = {}
				return
		var p0: Vector3 = f0["P"][s["dt"]]
		var p1: Vector3 = f0["P"][s["ds"]]
		var p2: Vector3 = f0["P"][s["dh"]]
		var p3: Vector3 = f0["P"][s["dp"]]
		s["u0"] = (p1 - p0).normalized()
		s["u1"] = (p2 - p1).normalized()
		s["u2"] = (p3 - p2).normalized()
		var ax0 := (p2 - p0).normalized()
		var pl0 := (p1 - p0)
		pl0 = (pl0 - ax0 * pl0.dot(ax0)).normalized()
		s["hinge0"] = pl0.cross(ax0).normalized()
		var hm := p2 - p3
		s["theta0"] = atan2(hm.y, maxf(1e-4, -hm.z))
		sides.append(s)
		all.append_array([s["dt"], s["ds"], s["dh"], s["dp"]])
	_dg = {
		"spec": spec,
		"sides": sides,
		"all": all,
		"morph": null,
		"hip_drop": 0.0,
		"state": [
			{"stance": 1.0, "hock_y": 0.0, "paw_y": 0.0, "hock_ang": 0.0, "stifle_ang": 0.0, "hock_fwd": -0.15, "uh": null},
			{"stance": 1.0, "hock_y": 0.0, "paw_y": 0.0, "hock_ang": 0.0, "stifle_ang": 0.0, "hock_fwd": -0.15, "uh": null},
		],
	}


func _digi_rest() -> void:
	var floor_y := -skeleton.position.y / size
	if _dg["morph"] == morph and is_equal_approx(float(_dg.get("floor_y", 1e9)), floor_y):
		return
	_dg["morph"] = morph
	_dg["floor_y"] = floor_y
	var f := KChar.fk(skel, morph["t"])
	_dg["hip_rest_h"] = (f["P"][_hips] as Vector3).y - floor_y
	var gk := 1.0
	var lu := skeleton.find_bone("LeftUpLeg")
	for c in skel.get("colliders", []):
		if not c.has("pa") and int(c["a"]) == lu:
			for lc in _caps:
				if lc.get("pa") == null and int(lc["a"]) == lu and float(c["r"]) > 1e-4:
					gk = float(lc["r"]) / float(c["r"])
	_dg["girth_k"] = gk
	for s in _dg["sides"]:
		var p0: Vector3 = f["P"][s["dt"]]
		var p1: Vector3 = f["P"][s["ds"]]
		var p2: Vector3 = f["P"][s["dh"]]
		var p3: Vector3 = f["P"][s["dp"]]
		s["l1"] = p1.distance_to(p0)
		s["l2"] = p2.distance_to(p1)
		s["l3"] = p3.distance_to(p2)
		s["ank_h"] = (f["P"][s["foot"]] as Vector3).y - floor_y
		s["ball_h"] = (f["P"][s["toe"]] as Vector3).y - floor_y
		s["paw_h"] = maxf(0.015, p3.y - floor_y)


func _digi_seg(i: int) -> Dictionary:
	if _dg.is_empty():
		return {}
	_digi_rest()
	var sd: Dictionary = _dg["sides"][i & 1]
	var kind := i >> 1
	var rad: Dictionary = _dg["spec"].get("radii", {})
	var gk := float(_dg.get("girth_k", 1.0))
	var ba: int = sd["dt"] if kind == 0 else (sd["ds"] if kind == 1 else sd["dh"])
	var bb: int = sd["ds"] if kind == 0 else (sd["dh"] if kind == 1 else sd["dp"])
	var rr: Array = rad.get("thigh", [0.08, 0.055]) if kind == 0 else (rad.get("shin", [0.052, 0.03]) if kind == 1 else rad.get("meta", [0.03, 0.038]))
	var pa := _gp(ba).origin
	var pb := _gp(bb).origin
	if kind == 2:
		pb += _gp(sd["dp"]).basis.get_rotation_quaternion() * Vector3(0.0, -0.008, 0.048)
	return {"a": pa, "b": pb, "ba": ba, "bb": bb, "ra": float(rr[0]) * gk, "rb": float(rr[1]) * gk}


func _digitigrade(dt: float) -> void:
	if _dg.is_empty():
		return
	_digi_rest()
	if _clip == "" or not _in_clip():
		_dg["hip_drop"] = 0.0
		for st_r in _dg["state"]:
			st_r["uh"] = null
		for i in _dg["all"]:
			skeleton.set_bone_pose_rotation(i, KChar._q(skel["joints"][i]["r"]))
			skeleton.set_bone_pose_position(i, morph["t"][i])
		return
	var floor_y := float(_dg["floor_y"])
	var hip_rest_h := float(_dg["hip_rest_h"])
	var hq := _gp(_hips).basis.get_rotation_quaternion()
	var q_hd := hq * skeleton.get_bone_global_rest(_hips).basis.get_rotation_quaternion().inverse()
	var hip_up_y := (q_hd * Vector3(0, 1, 0)).y
	var pelv_up := smoothstep(0.25, 0.65, hip_up_y)
	var hip_s := q_hd * Vector3(1, 0, 0)
	hip_s.y = 0.0
	if hip_s.length_squared() < 1e-4:
		hip_s = Vector3.UP.cross(q_hd * Vector3(0, 0, 1))
		hip_s.y = 0.0
	hip_s = hip_s.normalized() if hip_s.length_squared() >= 1e-6 else Vector3(1, 0, 0)
	var st_max := 0.0
	var load_max := 0.0
	var reach_max := 0.0
	var st_arr := [0.0, 0.0]
	var up_arr := [0.0, 0.0]
	var clear_arr := [0.0, 0.0]
	for idx in 2:
		var s: Dictionary = _dg["sides"][idx]
		var h_c := _gp(s["up"]).origin
		var a_c := _gp(s["foot"]).origin
		var b_c := _gp(s["toe"]).origin
		var up_w := pelv_up
		var clear_h := minf(maxf(0.0, (a_c.y - floor_y) - float(s["ank_h"])), maxf(0.0, (b_c.y - floor_y) - float(s["ball_h"])))
		var stance := 1.0 - smoothstep(0.010, 0.110, clear_h)
		var st := stance * up_w
		st_arr[idx] = st
		up_arr[idx] = up_w
		clear_arr[idx] = clear_h
		st_max = maxf(st_max, st)
		var fore_aft := Vector2(a_c.x - h_c.x, a_c.z - h_c.z).length()
		load_max = maxf(load_max, st * (1.0 - clampf((fore_aft - 0.06) / 0.22, 0.0, 1.0)))
		reach_max = maxf(reach_max, st * clampf((fore_aft - 0.20) / 0.24, 0.0, 1.0))
	var want_drop := st_max * (0.018 + 0.014 * load_max + 0.024 * reach_max) * (hip_rest_h / 0.95) if _sits == null else 0.0     # (its seat bears it)
	var k_drop := 1.0 - exp(-dt / 0.06) if dt > 0.0 else 1.0
	_dg["hip_drop"] = float(_dg["hip_drop"]) + (want_drop - float(_dg["hip_drop"])) * k_drop
	if float(_dg["hip_drop"]) > 1e-5:
		skeleton.set_bone_pose_position(_hips, skeleton.get_bone_pose_position(_hips) - Vector3(0.0, float(_dg["hip_drop"]), 0.0))
	for idx in 2:
		var s: Dictionary = _dg["sides"][idx]
		var st: float = st_arr[idx]
		var up_w: float = up_arr[idx]
		var clear_h: float = clear_arr[idx]
		var h_p := _gp(s["up"]).origin
		var k_c := _gp(s["leg"]).origin
		var a_c := _gp(s["foot"]).origin
		var b_c := _gp(s["toe"]).origin
		var q_fd := _gp(s["foot"]).basis.get_rotation_quaternion() * skeleton.get_bone_global_rest(s["foot"]).basis.get_rotation_quaternion().inverse()
		var foot_s3 := q_fd * Vector3(1, 0, 0)
		var foot_s := Vector3(foot_s3.x, 0.0, foot_s3.z)
		var side_len := foot_s.length()
		var side := hip_s
		if side_len > 0.2:
			foot_s /= side_len
			var align := clampf((foot_s.dot(hip_s) - 0.1) / 0.4, 0.0, 1.0)
			side = hip_s.lerp(foot_s, 0.65 * align).normalized()
		var fwd := side.cross(Vector3.UP).normalized()
		var shin_d := a_c - k_c
		shin_d = shin_d.normalized() if shin_d.length_squared() > 1e-8 else Vector3.DOWN
		var fwd3 := shin_d.cross(foot_s3)
		fwd3 = fwd3.normalized() if fwd3.length_squared() > 1e-8 else fwd

		var paw := a_c.lerp(b_c, 0.38)
		var fore := (paw - h_p).dot(fwd)
		paw -= fwd * (0.18 * fore * up_w)
		var eff_clear := clear_h if clear_h <= 0.16 else 0.16 + 0.45 * (clear_h - 0.16)
		var swing_lift := (1.0 - st) * up_w * 0.022 * sin(PI * clampf(clear_h / 0.15, 0.0, 1.0))
		var paw_y_up := floor_y + float(s["paw_h"]) + eff_clear + swing_lift
		paw.y = lerpf(paw.y, paw_y_up, up_w)

		var stride := (paw - h_p).dot(fwd) / 0.32
		var crouch := clampf((0.86 * hip_rest_h - (h_p.y - floor_y)) / maxf(0.28 * hip_rest_h, 1e-4), 0.0, 1.0)
		var mid_load := 1.0 - minf(1.0, absf(stride))
		var push_off := clampf(-stride, 0.0, 1.0)
		var high_kick := clampf((clear_h - 0.16) / 0.4, 0.0, 1.0)
		var theta0 := float(s["theta0"])
		var th_stance := theta0 - 0.14 * mid_load + 0.12 * push_off - 0.30 * crouch
		var th_swing := theta0 - 0.22 * (1.0 - 0.45 * push_off) - 0.22 * high_kick - 0.18 * crouch
		var theta := clampf(lerpf(th_swing, th_stance, st), 0.38, 1.22)

		var u_h := (-fwd * cos(theta) + Vector3.UP * sin(theta) - side * (0.04 * float(s["sx"]))).normalized()
		var u_hc := -fwd3 * cos(theta0) - shin_d * sin(theta0)
		u_hc = u_hc.normalized() if u_hc.length_squared() > 1e-8 else u_h
		u_h = u_h.lerp(u_hc, 1.0 - up_w).normalized()

		var st_d: Dictionary = _dg["state"][idx]
		if dt > 0.0 and st_d["uh"] != null:
			var sm: Vector3 = (st_d["uh"] as Vector3).lerp(u_h, 1.0 - exp(-dt / 0.045)).normalized()
			st_d["uh"] = sm
			u_h = sm
		else:
			st_d["uh"] = u_h

		var l1 := float(s["l1"])
		var l2 := float(s["l2"])
		var l3 := float(s["l3"])
		var max_r := l1 + l2 - 0.010
		var min_r := absf(l1 - l2) + 0.025
		var dir_hp := h_p - paw
		var d_hp := dir_hp.length()
		if d_hp > 1e-5:
			dir_hp /= d_hp
			if d_hp >= max_r + l3 - 1e-3:
				u_h = dir_hp
			else:
				var cos_min := clampf((d_hp * d_hp + l3 * l3 - max_r * max_r) / (2.0 * d_hp * l3), -1.0, 1.0)
				var cur_cos := u_h.dot(dir_hp)
				if cur_cos < cos_min:
					var perp := u_h - dir_hp * cur_cos
					if perp.length_squared() < 1e-8:
						u_h = dir_hp
					else:
						u_h = dir_hp * cos_min + perp.normalized() * sqrt(maxf(0.0, 1.0 - cos_min * cos_min))
		var hock := paw + u_h * l3
		if up_w > 0.25 and hock.y < floor_y + 0.11:
			hock.y = floor_y + 0.11
			u_h = (hock - paw).normalized()
			hock = paw + u_h * l3

		var ax := hock - h_p
		var d_hh := ax.length()
		ax = ax / d_hh if d_hh >= 1e-5 else Vector3.DOWN
		if d_hh < 1e-5:
			d_hh = min_r
		var d_cl := clampf(d_hh, min_r, max_r)
		if absf(d_cl - d_hh) > 1e-5:
			hock = h_p + ax * d_cl
		var cos_a := clampf((l1 * l1 + d_cl * d_cl - l2 * l2) / (2.0 * l1 * d_cl), -1.0, 1.0)
		var sin_a := sqrt(maxf(0.0, 1.0 - cos_a * cos_a))
		var pole := (k_c - h_p) + (fwd if up_w > 0.25 else fwd3) * 0.35
		pole -= ax * pole.dot(ax)
		if pole.length_squared() < 1e-8:
			pole = fwd - ax * fwd.dot(ax)
		if pole.length_squared() < 1e-8:
			pole = Vector3(0, 0, 1)
		pole = pole.normalized()
		var knee := h_p + ax * (l1 * cos_a) + pole * (l1 * sin_a)

		var hinge := pole.cross(ax)
		hinge = hinge.normalized() if hinge.length_squared() > 1e-8 else (s["hinge0"] as Vector3)
		var q_p := _from_to(s["hinge0"], hinge)
		var w_t := _from_to(q_p * (s["u0"] as Vector3), (knee - h_p).normalized()) * q_p
		var w_s := _from_to(q_p * (s["u1"] as Vector3), (hock - knee).normalized()) * q_p
		var w_h := _from_to(q_p * (s["u2"] as Vector3), (paw - hock).normalized()) * q_p

		var w_p := Basis(side, Vector3.UP, fwd).get_rotation_quaternion()
		var droop := 0.34 * (1.0 - st) * up_w
		if droop > 1e-4:
			w_p = Quaternion(side, droop) * w_p
		if up_w < 0.999:
			w_p = w_p.slerp(w_h, 1.0 - up_w)

		skeleton.set_bone_pose_rotation(s["dt"], (hq.inverse() * w_t).normalized())
		skeleton.set_bone_pose_rotation(s["ds"], (w_t.inverse() * w_s).normalized())
		skeleton.set_bone_pose_rotation(s["dh"], (w_s.inverse() * w_h).normalized())
		skeleton.set_bone_pose_rotation(s["dp"], (w_h.inverse() * w_p).normalized())

		var u0 := (knee - h_p).normalized()
		var u1 := (hock - knee).normalized()
		var u2 := (paw - hock).normalized()
		st_d["stance"] = st
		st_d["hock_y"] = hock.y - floor_y
		st_d["paw_y"] = paw.y - floor_y
		st_d["hock_ang"] = acos(clampf(-u1.dot(u2), -1.0, 1.0))
		st_d["stifle_ang"] = acos(clampf(-u0.dot(u1), -1.0, 1.0))
		st_d["hock_fwd"] = (hock - paw).dot(fwd)


func digi_state() -> Dictionary:
	return _dg


func _jaw() -> void:
	var j := skeleton.find_bone("face_jaw")
	if j < 0:
		return
	if _jaw_spec.is_empty():
		skeleton.set_bone_pose_rotation(j, KChar._q(skel["joints"][j]["r"]))
		skeleton.set_bone_pose_position(j, morph["t"][j])
		return
	var per: float = float(_jaw_spec.get("period", 5.0))
	var hold: float = float(_jaw_spec.get("hold", 0.35))
	var base_deg: float = float(_jaw_spec.get("deg", 6.0))
	if base_deg <= 0.0:
		base_deg = 6.0
	var talk_deg: float = float(_jaw_spec.get("talk_deg", 14.5))
	var ph: float = fmod(_nh_t, per) / per
	var o: float = 0.0
	if jaw_open != null:
		o = float(jaw_open)
	elif talk_open > 0.001:
		o = minf(1.4, talk_open) * (talk_deg / base_deg)
	elif _clip != "" and ph < hold:
		o = pow(sin(PI * ph / hold), 2)
	var q := Quaternion(Vector3.RIGHT, o * base_deg * PI / 180.0)
	skeleton.set_bone_pose_rotation(j, KChar._q(skel["joints"][j]["r"]) * q)
	# about the hinge: the joint's rest place, moved so the pivot stays put
	var pv := KChar._v(_jaw_spec["pivot"])
	skeleton.set_bone_pose_position(j, morph["t"][j] + pv - q * pv)


const PLAY_FADE := 0.25                  # seconds from one clip to the next
const CUT := -1.0                        # and with no fade at all, as from rest: nobody has seen the figure in the pose it leaves


## `clip` from now on, begun `from` seconds into it (people who change together are not to move in step: sim_crowd.gd, change_clip),
## the one before fading out in `fade` seconds, which begin here all the same. A clip that is running already runs on. With 0 it is there
## at once, but for one who gets up, off the ground or out of a fall; with CUT that too is left out
func play(clip: String, from := 0.0, fade := PLAY_FADE) -> void:
	var rested := fade < 0.0 or _clip == ""
	if fade < 0.0:                       # (it gets up from nowhere, and brings its hands over from no hold it had)
		picked_up()
		_afresh = true
	elif _sits != null and _sits.goes_down and _sits.clip != clip and _sits.k > 0.0:
		_go_from(fade)                   # (up from the ground)
		fade = 0.0
	# a clip asked for by name is played as authored: a mover's speed match and blend (loco_set, loco_match) are
	# set again after it, by the mover
	_loco = {}
	clip_rate = 1.0
	_change_to(clip, rested, from)
	if fade == PLAY_FADE:
		fade = _fade_s
	elif fade > 0.0 and not rested:
		_fade_s = fade                   # (the posture, the hips and the soles take as long as the clip does)
	_begun = [_both, _jaw_clear, _hands_low]
	_since = 0.0
	_at_end = false
	out_cold = false
	if player.has_animation(clip):
		# (also from the pose it has got to as it gets up: struck down again. Not for the clip it is up and away in: a host may ask for
		# that in every frame)
		if _rise != null:
			if not _rise.held and (_clip != clip or not player.is_playing()):
				gets_up(_rise.loose)
		elif lying or _lie != null and _lie.lies and _let > 0.0:
			gets_up()
		if _rise != null:
			_rise.begin(self)
	if not rested and fade > 0.0 and _rise == null and (_clip != clip or not player.is_playing()):
		_sole_from = {"Left": _sole_way("Left"), "Right": _sole_way("Right")}
		_sole_to = {}
	_clip = clip
	if clip == "" or not player.has_animation(clip):
		_clip = ""
		_fade_is(null)
		player.stop()
		rest_pose()
		return
	# (one that plays once goes back to the last loop when done)
	var once := plays_once(clip, skel, clip_data)
	if not once:
		looping = clip
	elif KCharTread.KSeats.THEN.has(clip):
		looping = KCharTread.KSeats.THEN[clip]       # (sat down it does not stand up again, nor sit down once it has got up)
	_loops(player.get_animation(clip), not once)
	if _rise == null:
		_fade_to(clip, from, fade)
	else:                                # (that leads it out of the pose it lies in: no fade)
		_fade_to(clip, maxf(from, _rise.joins(clip)), 0.0)
	# _body_fix eases its turns by the clip's own time: from here on by the new one's (it took the way from one clip's
	# time to the other's for time gone by and let every turn go at once: a hand or a foot jumped)
	_bf_last = -1.0 if rested else player.current_animation_position
	if rested:
		_let = -1.0


# from how it carries itself, holds its hips and sits now to how it does in `clip` (`rested`: that at once, `from` seconds into it)
func _change_to(clip: String, rested := false, from := 0.0) -> void:
	_pose_from = KCharPosture.angles(posture_clips.get(clip, {})) if rested else _pose_change()
	# (into a clip that changes no more of its posture than this one, it goes on as it is)
	var as_it_is: bool = _clip != "" and _poise_of == _clip and posture_clips.get(clip) == posture_clips.get(_clip) \
			and posture_clip_frames.get(clip) == posture_clip_frames.get(_clip)
	_poise_of = clip if as_it_is else ""
	_hips_from = hips_scale(clip) if rested else lerpf(_hips_from, hips_scale(_clip), in_clip())
	_sat_from = _seat_in(clip, from) if rested else _sat
	var down := 1.0 if _on_floor(clip) else 0.0
	_down_from = down if rested else _down
	_fade_s = DOWN_FADE if absf(down - _down_from) > 0.5 else POSTURE_FADE
	_pose_fade = _fade_s if rested else 0.0


# every figure of a body plays the same clips, and a clip that is set (to what it was already, even) has the player of
# each of them build its tracks afresh in its next step, 1.4 ms a figure
func _loops(a: Animation, on: bool) -> void:
	var mode := Animation.LOOP_LINEAR if on else Animation.LOOP_NONE
	if a.loop_mode != mode:
		a.loop_mode = mode


# ---- one clip into the next (kchar_fade.gd): the player plays the new one alone, and after each of its steps the pose of
# the one it took over from is led into it
const KCharFade := preload("res://krator/character/kchar_fade.gd")
var _fade: KCharFade = null              # the clip on its way out
var _fade_at := 0.0                      # where the new one was in the fade's last step
var _own_step := false                   # the player is moved by the figure itself


func _fade_to(clip: String, begin: float, seconds: float) -> void:
	var a := player.get_animation(clip)
	# (none at rest, nor once a host has stopped the player: the new clip has its pose at once then)
	var was := String(player.assigned_animation) if player.is_animation_active() else ""
	var at := player.current_animation_position if was != "" else 0.0
	var again := was == clip and (at > a.length or is_equal_approx(at, a.length))      # (at its end: it begins afresh)
	var fade := _fade if was != "" and seconds > 0.0 else null
	if was != "" and seconds > 0.0 and (was != clip or again):
		# (a clip that has hardly come in yet is left out: the one before it goes on into the new one)
		if fade == null or fade.left < 0.9:
			fade = KCharFade.new(skeleton, _hips, player.get_animation(was), at, fade, seconds)
		else:
			fade.lasts(seconds)
		fade.into(a, _loose)
	_own_step = true
	if again:
		player.stop(true)                # (play() alone would put its first pose on the skeleton here and now)
	if begin > 0.0 and a.length > 0.0 and (was != clip or again):
		_begin(clip, fposmod(begin, a.length) if a.loop_mode != Animation.LOOP_NONE else minf(begin, a.length))
	else:
		player.play(clip, 0.0)
	_own_step = false
	_fade_is(fade)


# the player put on a clip `at` seconds in, the skeleton left as it is till the next step (seek() after play() would put the
# clip's pose on it here and now)
func _begin(clip: String, at: float) -> void:
	if player.assigned_animation == clip:
		player.seek(at)                  # (it is stopped: play() goes on from there)
		player.play(clip, 0.0)
	else:
		player.play_section(clip, at, -1.0, 0.0)
		player.reset_section()           # (it loops through its beginning)


func _fade_is(fade: KCharFade) -> void:
	if (fade == null) != (_fade == null):
		if fade != null:
			player.mixer_applied.connect(_moved_by_a_host)
			player.current_animation_changed.connect(_changed_by_a_host)
		else:
			player.mixer_applied.disconnect(_moved_by_a_host)
			player.current_animation_changed.disconnect(_changed_by_a_host)
	_fade = fade
	_mix = 1.0 - fade.left if fade != null else 1.0
	if fade != null:
		_fade_at = player.current_animation_position


# the clip and its fade `dt` seconds on. A player advanced where its clip has ended finds that end again and throws away the
# tracks it has read (Godot 4.7.2, animation_player.cpp _blend_post_process): each step of one who stays down read those of
# every clip afresh, 0.6 to 1.6 ms where a moving one takes 0.004. So the player is left alone there, and the clip's last
# pose put on the skeleton instead: in every step, for the passes turn joints on top of it
func _advance(dt: float) -> void:
	var over := _held_clip()
	if over != null:
		KCharFade.last_pose(over, skeleton, _hips)
	else:
		_own_step = true
		player.advance(dt)
		_own_step = false
	if _fade != null:
		_fade_on(dt * absf(player.speed_scale))


# the clip at whose end the player stands, and where a step would leave it standing; null while one runs, and where a host
# has stopped the player or moved it
func _held_clip() -> Animation:
	if player.is_playing() or not player.is_animation_active() or player.speed_scale < 0.0:
		return null
	var a := player.get_animation(player.assigned_animation)
	return a if a.loop_mode == Animation.LOOP_NONE and player.current_animation_position == a.length else null


func _fade_on(dt: float) -> void:
	if _fade.step(dt):
		_mix = 1.0 - _fade.left
		_fade_at = player.current_animation_position
	else:
		_fade_is(null)


# a host (a tool, a test) moves the player itself: the fade goes on as far as the clip has gone. It is over with the clip,
# and where the clip is taken back
func _moved_by_a_host() -> void:
	if _own_step:
		return
	var d := player.current_animation_position - _fade_at
	if d < 0.0 and player.get_animation(player.assigned_animation).loop_mode != Animation.LOOP_NONE:
		d += player.current_animation_length                                           # (round its end)
	if d < 0.0 or not player.is_playing():
		_fade_is(null)
	else:
		_fade_on(d)


# a host puts a clip on the player itself, or stops it: that clip's pose, at once
func _changed_by_a_host(clip: StringName) -> void:
	if not _own_step and (clip != &"" or not player.is_animation_active()):
		_fade_is(null)


# ---- a clip's end. One that plays once goes back to the last loop (`looping`), or stays in its last pose where it is
# itself the one to go back to (a fall: krator/party/kparty_combat.gd). The step it ends in shows that last pose, and the
# passes go over it as over any other, by that clip's own settings (_clip_info): the loop is put on after them. Without
# them the posture dropped for a frame and the head flicked 10 cm forward; by the loop's settings the hands changed places
# on a sword's hilt over the last pose of a two-handed parry
var _at_end := false                     # the clip is over and its last pose held


## the body is in a clip's pose: one plays, or is over and held where it ended. Not at rest, nor once a host has stopped
## the player: nothing writes the pose afresh there, and a pass that turns a joint would turn it further every step
func _in_clip() -> bool:
	return player != null and (player.is_playing() or _at_end)


## the step is done, its passes with it: one that is over goes back to the loop
func _clip_over() -> void:
	if not player.is_playing() and _clip != looping:
		play(looping)


## the playing clip is the one to stay in: played to its end, and its last pose held there (a fall)
func stay_in_clip() -> void:
	if _clip == "" or not player.has_animation(_clip):
		return
	looping = _clip
	_loops(player.get_animation(_clip), false)


## that last pose at once, as if the clip had been played through (one who is down already)
func stay_at_end() -> void:
	if _clip == "" or not player.has_animation(_clip):
		return
	stay_in_clip()
	_fade_is(null)
	player.seek(player.get_animation(_clip).length, true)
	_at_end = not player.is_playing()
	_bf_last = -1.0                      # (and its arms out of the body at once, the posture let go)
	_let = -1.0
	if _rise != null and _rise.held:
		_rise.hold(self)
	else:
		_rise = null
		_seen_at = NAN                   # (its hold too: _grip)


# ---- blinks (the twin of blinks in 50-figure.js): drives mesh 'blink' shapes on animal heads (therians, lizards, frogs)
# and kchar_eye.gdshader's skin-toned lid sweep (eye_blink) on human bodies (mpfb_male, mpfb_female, mpfb_giant). Blinks
# slightly more often and at sentence breaks while speaking; blink() starts one now, blink_hold (0 to 1) holds the lids
var _blink_at := 2.0
var _blink_n := 0
var _blink_t := 0.0
var _blink_b := 0.0                      # this frame's closure (0 open, 1 shut): the skin shader's lids read it too


func blink() -> void:
	_blink_at = _blink_t


func _blinks(dt: float) -> void:
	_blink_t += dt
	var speaking: bool = talking or is_saying()
	if _blink_t > _blink_at + 0.18:
		_blink_n += 1
		var base_iv: float = 1.9 if speaking else 2.5
		var span_iv: float = 2.5 if speaking else 3.5
		_blink_at = _blink_t + base_iv + span_iv * fmod(float(_blink_n) * 0.6180339887, 1.0)
	var t: float = _blink_t - _blink_at
	var b: float = 0.0
	if blink_hold != null:
		b = float(blink_hold)
	elif blink_on and t >= 0.0:
		b = t / 0.07 if t < 0.07 else (1.0 if t < 0.1 else (1.0 - (t - 0.1) / 0.08 if t < 0.18 else 0.0))
	if blink_hold == null:
		b = maxf(b, smoothstep(0.3, 0.8, _droop))      # (out cold: shut, and open as the head comes up)
	_blink_b = b
	var used_morph: bool = false
	for id in _live:
		var mi: MeshInstance3D = _live[id]
		if mi != null and mi.visible and mi.has_meta("built"):
			var k: int = int(mi.get_meta("built").get("blink", -1))
			if k >= 0:
				mi.set_blend_shape_value(k, b)
				used_morph = true
	if not _eye_mats.is_empty():
		var eye_b: float = 0.0 if used_morph else b
		var e: Array = faces.get("eyes", [])
		var has_eyes: bool = eye_b > 0.001 and _head >= 0 and e.size() > 1
		var el := Vector3.ZERO
		var er := Vector3.ZERO
		var eax := Vector3.RIGHT
		var eup := Vector3.UP
		if has_eyes:
			var h := _gp(_head)
			var r := h.basis.get_rotation_quaternion() * _rest_q(_head).inverse()
			el = h.origin + r * Vector3(float(e[0][0]), float(e[0][1]), float(e[0][2]))
			er = h.origin + r * Vector3(float(e[1][0]), float(e[1][1]), float(e[1][2]))
			eax = r * Vector3.RIGHT
			eup = r * Vector3.UP
		for sm_v in _eye_mats:
			var sm_eye := sm_v as ShaderMaterial
			if sm_eye != null:
				sm_eye.set_shader_parameter("eye_blink", eye_b)
				if has_eyes:
					sm_eye.set_shader_parameter("eye_l", el)
					sm_eye.set_shader_parameter("eye_r", er)
					sm_eye.set_shader_parameter("eye_ax", eax)
					sm_eye.set_shader_parameter("eye_up", eup)


# ---- contact (the twin of contacts in 50-figure.js): a strike's or a throw's moment of touch (data/clips.json
# contact: [[t, end, target], ...] in clip seconds), emitted as the playing clip passes each, a loop's on every cycle,
# so a game times the other party's hit, fall or block to it
signal contact(clip: String, t: float, end: String, target: String)


func _contacts(clip: String, t0: float, t1: float) -> void:
	var L = clip_data.get(clip, {}).get("contact")
	if L == null or t1 == t0:
		return
	for e in L:
		var t := float(e[0])
		if (t > t0 and t <= t1) if t1 > t0 else (t > t0 or t <= t1):
			contact.emit(clip, t, String(e[1]), String(e[2]))


# ---- the mouth, lips and brows while talking (twin of talk in 50-figure.js):
# 1. say(text, opts) speaks a line via KChar.speech_plan: timed open/round/wide vowels, partial dental constrictions
#    (f/v/s/t), full m/b/p lip closures, punctuation pauses, sentence-end blinks, shutting cleanly when the line ends.
# 2. talking = true or a clip with talk runs procedural syllables (~5/s) with m/b/p closures and dental constrictions.
# 3. Works across human bodies with baked MakeHuman expr:talk_* shapes (mpfb_male, mpfb_female), Giants & crowd_lite
#    (kchar_skin.gdshader jaw_hinge + jaw_shape lip rounding/widening + 3D teeth & mouth bag), lizard/frog jaws
#    (face_jaw), and therian snouts (coyote, cat, lion, rat, monkey, bird: 'talk_open' blendshape).
const JAW_MAX := 0.24
const TALK_SHAPES := ["expr:talk_open:positive", "expr:talk_round:positive", "expr:talk_wide:positive", "expr:grin:positive"]
const TALK_VOWELS := [[0.58, 0.0, 0.14], [0.28, 0.78, 0.0], [0.26, 0.0, 0.82], [0.18, 0.12, 0.32], [0.0, 0.22, 0.0]]
const PROC_SEQ := [0, 3, 1, 4, 2, 0, 3, 1, 2, 4]
var talking := false
var talk_open := 0.0
var brow_open := 0.0
var talk_hold = null
var talk_vowel = null
var expr_live := {}
var _say_plan: Dictionary = {}
var _say_t: float = 0.0
var _say_strength: float = 1.0
var _jaw_t := 0.0
var _jaw_mis: Array = []
var _jaw_set := false
var _morph_w: PackedFloat64Array = PackedFloat64Array()
var _talk_sh: Array = []          # [mesh, blend index, which of TALK_SHAPES, the record's own weight]
var _talk_extra_sh: Array = []    # [mesh, blend index] for therian 'talk_open'
var _brow_sh: Array = []          # [mesh, blend index] for human 'brow_up'
var _talk_mix := [0.0, 0.0, 0.0]


func say(text: String, opts: Dictionary = {}) -> float:
	var s: String = text.strip_edges()
	if s.is_empty():
		_say_plan = {}
		_say_t = 0.0
		return 0.0
	_say_plan = KChar.speech_plan(s, opts)
	_say_t = 0.0
	_say_strength = float(opts.get("strength", 1.0))
	return float(_say_plan.get("duration", 0.0))


func stop_say() -> void:
	_say_plan = {}
	_say_t = 0.0


func is_saying() -> bool:
	return (not _say_plan.is_empty()) and _say_t < float(_say_plan.get("duration", 0.0))


func _talk_strength() -> float:
	if is_saying():
		return _say_strength
	if talking:
		return 1.0
	if _clip == "":
		return 0.0
	return float(clip_data.get(_clip, {}).get("talk", 0.0))


func _talk_jaw(dt: float) -> void:
	if not _bag_done:
		_mouth_bag()
	if _bag != null:
		_bag.get_parent().visible = not _no_mouth
		(_bag.get_parent() as Node3D).scale = Vector3.ONE * head_k      # a child's mouth in its head's size
	var sample: Dictionary = {}
	if not _say_plan.is_empty():
		_say_t += dt
		if _say_t >= float(_say_plan.get("duration", 0.0)):
			_say_plan = {}
			_say_t = 0.0
		else:
			sample = KChar.speech_sample(_say_plan, _say_t)
			if bool(sample.get("blink", false)) and _blink_t > _blink_at + 0.25 and (_blink_at - _blink_t) > 0.45:
				_blink_at = _blink_t
	var strength := _talk_strength()
	if strength <= 0.0 and talk_hold == null and talk_open <= 0.001 and brow_open <= 0.001 and expr_live.is_empty():
		if _jaw_set:
			for mi_v: Variant in _jaw_mis:
				if is_instance_valid(mi_v):
					(mi_v as MeshInstance3D).set_instance_shader_parameter("jaw_hinge", Vector4.ZERO)
					(mi_v as MeshInstance3D).set_instance_shader_parameter("jaw_shape", Vector3.ZERO)
			_talk_shapes_set([0.0, 0.0, 0.0, 0.0], 0.0)
			_jaw_set = false
			talk_open = 0.0
			brow_open = 0.0
		return
	_jaw_t += dt
	var want: float = 0.0
	var want_brow: float = float(expr_live.get("brow_up", 0.0))
	var v: int = 0
	var ph: float = float(get_instance_id() % 997) * 0.37
	if talk_hold != null:
		want = float(talk_hold)
		v = int(talk_vowel) if talk_vowel != null else 0
	elif bool(sample.get("active", false)):
		want = clampf(float(sample["open"]) * strength, 0.0, 1.6)
		v = int(talk_vowel) if talk_vowel != null else int(sample["vowel"])
		want_brow = maxf(want_brow, float(sample["brow"]) * minf(1.2, strength))
	elif strength > 0.0:
		var n_s: int = int(floor((_jaw_t * 31.0 + ph) / TAU))
		v = int(talk_vowel) if talk_vowel != null else int(PROC_SEQ[int(fposmod(float(n_s) * 3.0 + ph * 2.0, 10.0))])
		var syl: float = maxf(0.0, sin(_jaw_t * 31.0 + ph)) * (0.55 + 0.45 * sin(_jaw_t * 7.3 + ph * 1.7))
		var phrase: float = smoothstep(-0.35, 0.05, sin(_jaw_t * 1.25 + ph * 0.6) + 0.35 * sin(_jaw_t * 0.53 + ph))
		var cons_k: float = 0.0 if v == 4 else (0.36 if v == 3 else 1.0)
		want = clampf(syl * phrase * strength * cons_k, 0.0, 1.6)
		if phrase > 0.7 and syl > 0.72:
			want_brow = maxf(want_brow, 0.30 * minf(1.0, strength))
	var k_open: float = 32.0 if v == 4 else 24.0
	talk_open = lerpf(talk_open, want, clampf(dt * k_open, 0.0, 1.0)) if talk_hold == null else want
	brow_open = lerpf(brow_open, want_brow, clampf(dt * 10.0, 0.0, 1.0)) if talk_hold == null else want_brow
	if _head < 0:
		return
	if not _jaw_set:
		_talk_sh.clear()
		_talk_extra_sh.clear()
		_brow_sh.clear()
		var tix := []
		for nm in TALK_SHAPES:
			tix.append(kit.get("morph", {}).get("targets", []).find(nm))
		for id: String in _live:
			var mi0 := _live[id] as MeshInstance3D
			if mi0 == null or not mi0.visible or not mi0.has_meta("built"):
				continue
			var b_meta: Dictionary = mi0.get_meta("built")
			var shp: PackedInt32Array = b_meta["shapes"]
			if not _beast_head:
				for s in shp.size():
					var k := tix.find(shp[s])
					if k >= 0:
						_talk_sh.append([mi0, s, k, _morph_w[shp[s]] if shp[s] < _morph_w.size() else 0.0])
			var k_to: int = int(b_meta.get("talk_open", -1))
			if k_to >= 0:
				_talk_extra_sh.append([mi0, k_to])
			var k_br: int = int(b_meta.get("brow_up", -1))
			if k_br >= 0 and not _no_mouth:
				_brow_sh.append([mi0, k_br])
		_jaw_mis.clear()
		for id: String in _live:
			var mi := _live[id] as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			for s in mi.mesh.get_surface_count():
				var m := mi.get_surface_override_material(s)
				if m is ShaderMaterial and (m as ShaderMaterial).shader == SKIN_SHADER:
					_jaw_mis.append(mi)
					break
		_jaw_set = true
	var tgt: Array = TALK_VOWELS[clampi(v, 0, 4)]
	var a: float = clampf(dt * 20.0, 0.0, 1.0) if talk_hold == null else 1.0
	var mix := [0.0, 0.0, 0.0, 0.0]
	for k in 3:
		_talk_mix[k] = lerpf(float(_talk_mix[k]), float(tgt[k]), a)
		mix[k] = float(_talk_mix[k]) * talk_open
	for k in TALK_SHAPES.size():
		mix[k] += float(expr_live.get(String(TALK_SHAPES[k]).split(":")[1], 0.0))
	_talk_shapes_set(mix, brow_open)
	if not _talk_sh.is_empty() or _beast_head:
		return
	var o = faces.get("mouth")
	if o == null:
		return
	var h := _gp(_head)
	var q := h.basis.get_rotation_quaternion() * skeleton.get_bone_global_rest(_head).basis.get_rotation_quaternion().inverse()
	var hinge := h.origin + q * Vector3(0.0, float(o[1]) + 0.02, float(o[2]) - 0.09) * head_k
	var shape_v := Vector3(float(mix[1]), float(mix[2]) + 0.7 * float(mix[3]), brow_open)
	for mi_v: Variant in _jaw_mis:
		if not is_instance_valid(mi_v):
			continue
		var mi2 := mi_v as MeshInstance3D
		mi2.set_instance_shader_parameter("jaw_hinge", Vector4(hinge.x, hinge.y, hinge.z, float(mix[0]) * (JAW_MAX / 0.58)))
		mi2.set_instance_shader_parameter("jaw_up", q * Vector3.UP)
		mi2.set_instance_shader_parameter("jaw_fwd", q * Vector3(0.0, 0.0, 1.0))
		mi2.set_instance_shader_parameter("jaw_shape", shape_v)


# the mouth's inside: MakeHuman's body has none (the lips' surface turns in a centimetre and stops), so an open mouth
# showed through the head to what was behind it. A ball on the Head joint behind the lips (clips.json faces mouth), drawn
# from the inside only (its far wall): the face hides it everywhere but through the parted lips; darker up in the throat,
# the tongue's red low down. Built once per human figure (including Giants), kept on its head
var _bag_done := false
var _bag: MeshInstance3D = null
var _no_mouth := false
var _beast_head := false
const BAG_SHADER_CODE := """
shader_type spatial;
render_mode cull_front, unshaded;
varying float h;
void vertex() { h = VERTEX.y; }
void fragment() {
	float t = smoothstep(0.6, -0.9, h);
	ALBEDO = mix(vec3(0.035, 0.006, 0.006), vec3(0.20, 0.035, 0.035), t);
}
"""
static var _bag_mesh: SphereMesh = null
static var _bag_mat: ShaderMaterial = null


func _mouth_bag() -> void:
	_bag_done = true
	if crowd_lite or _head < 0 or faces.get("mouth") == null:
		return
	if _bag_mesh == null:
		_bag_mesh = SphereMesh.new()
		_bag_mesh.radius = 1.0
		_bag_mesh.height = 2.0
		_bag_mesh.radial_segments = 16
		_bag_mesh.rings = 8
		var sh := Shader.new()
		sh.code = BAG_SHADER_CODE
		_bag_mat = ShaderMaterial.new()
		_bag_mat.shader = sh
	var o: Array = faces["mouth"]
	var att := BoneAttachment3D.new()
	att.name = "MouthBag"
	att.bone_name = "Head"
	skeleton.add_child(att)
	# in the head's rest-aligned frame (as _talk_jaw's hinge): the bone's rest turn undone
	var fr := Node3D.new()
	fr.basis = Basis(skeleton.get_bone_global_rest(_head).basis.get_rotation_quaternion().inverse())
	att.add_child(fr)
	_bag = MeshInstance3D.new()
	_bag.mesh = _bag_mesh
	_bag.material_override = _bag_mat
	_bag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bag.transform = Transform3D(Basis.from_scale(Vector3(0.031, 0.024, 0.032)), Vector3(float(o[0]), float(o[1]) - 0.008, float(o[2]) - 0.036))
	fr.add_child(_bag)
	# the teeth and the tongue (clips.json faces teeth): the upper set fixed to the head, the lower with the jaw
	var th = faces.get("teeth")
	if th == null:
		return
	_teeth_jaw = th["jaw"]
	var lip := KChar._v(th["lip"])
	var parts := _mouth_parts()
	for k in 2:
		var mi := MeshInstance3D.new()
		mi.name = "Teeth" + ["Upper", "Lower"][k]
		mi.mesh = parts[k]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = lip
		fr.add_child(mi)
		if k == 1:
			_teeth_lo = mi
			_teeth_lip = lip


# ---- the teeth, the gums and the tongue (the twin of mouthParts in 50-figure.js), in the lips' frame (x left, y up, z
# forward from where the lips meet at their front): five teeth a side on an arch (half an ellipse, 2.4 cm across and
# 2.6 cm deep), the uppers' fronts 12.5 mm behind the lips, their edges 1.2 mm over the lips' line (hidden while the
# lips are shut), the lowers 2.2 mm behind them, their edges half a millimetre under it; a gum along each row; the
# tongue on the floor behind the lower teeth. Each part's colour darkens toward the back of the mouth, where little
# light comes. Two meshes: the upper set, the lower (teeth, gums, tongue), built once and shared
const TOOTH_W := [[0.0085, 0.0068, 0.0078, 0.0070, 0.0068], [0.0055, 0.0060, 0.0070, 0.0070, 0.0072]]
const TOOTH_H := [[0.0105, 0.0090, 0.0100, 0.0080, 0.0075], [0.0090, 0.0090, 0.0095, 0.0080, 0.0075]]
const ARCH_A := 0.024
const ARCH_B := 0.026
var _teeth_lo: MeshInstance3D = null
var _teeth_lip := Vector3.ZERO
var _teeth_jaw: Array = []
static var _mouth_cache := {}


static func _arch(back: float, s: float) -> Array:
	# the arch's point at arc length s from the middle (x, z) and its outward normal's yaw: x = a sin t, z = -b (1 - cos t)
	var t := 0.0
	var acc := 0.0
	var dt := 0.02
	while acc < s and t < 1.6:
		var dx := ARCH_A * cos(t)
		var dz := ARCH_B * sin(t)
		acc += sqrt(dx * dx + dz * dz) * dt
		t += dt
	return [Vector3(ARCH_A * sin(t), 0.0, -back - ARCH_B * (1.0 - cos(t))), atan2(sin(t) / ARCH_A, cos(t) / ARCH_B)]


static func _mp_box(st: SurfaceTool, c: Vector3, yaw: float, sz: Vector3, col: Color) -> void:
	var b := Basis(Vector3.UP, yaw)
	var h := sz * 0.5
	var F := [[Vector3.RIGHT, Vector3.UP, Vector3.BACK], [Vector3.LEFT, Vector3.UP, Vector3.FORWARD], [Vector3.UP, Vector3.BACK, Vector3.RIGHT],
		[Vector3.DOWN, Vector3.FORWARD, Vector3.RIGHT], [Vector3.BACK, Vector3.UP, Vector3.LEFT], [Vector3.FORWARD, Vector3.UP, Vector3.RIGHT]]
	var uvs := [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)]
	for f: Array in F:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var q := []
		for sgn: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			q.append(c + b * ((n + u * sgn.x + v * sgn.y) * h))
		st.set_color(col)
		st.set_normal(b * n)
		# clockwise seen from outside (Godot's front faces)
		for i in [0, 2, 1, 0, 3, 2]:
			st.set_uv(uvs[i])
			st.add_vertex(q[i])


static func _mp_ball(st: SurfaceTool, c: Vector3, r: Vector3, col: Color) -> void:
	var R := 8
	var S := 14
	for i in R:
		for j in S:
			var p := []
			var nn := []
			var uv := []
			for k: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var th := PI * float(k.x) / float(R)
				var ph := TAU * float(k.y) / float(S)
				var d := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
				p.append(c + d * r)
				nn.append(Vector3(d.x / r.x, d.y / r.y, d.z / r.z).normalized())
				uv.append(Vector2(float(k.y) / float(S), float(k.x) / float(R)))
			for m in [0, 1, 2, 0, 2, 3]:
				var back := smoothstep(-0.01, 0.02, -(p[m] as Vector3).z + c.z)
				st.set_color(col * (1.0 - 0.5 * back))
				st.set_normal(nn[m])
				st.set_uv(uv[m])
				st.add_vertex(p[m])


# sRGB to linear (vertex colours are linear), as lin() in 50-figure.js
static func _mp_lin(c: Color) -> Color:
	return Color(pow(c.r, 2.2), pow(c.g, 2.2), pow(c.b, 2.2))


static func _mouth_parts() -> Array:
	if _mouth_cache.has("parts"):
		return _mouth_cache["parts"]
	var enamel_tex: ImageTexture = _mouth_cache.get("tex") as ImageTexture
	if enamel_tex == null:
		var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		for py in 4:
			for px in 4:
				var v := 0.985 + 0.015 * float((px + py) % 2)
				img.set_pixel(px, py, Color(v, v, v * 0.995, 1.0))
		enamel_tex = ImageTexture.create_from_image(img)
		_mouth_cache["tex"] = enamel_tex
	var tooth := _mp_lin(Color(0.70, 0.66, 0.56))
	var gum := _mp_lin(Color(0.62, 0.30, 0.31))
	var out := []
	for k in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var back := 0.0125 + 0.0022 * k
		for side in [-1.0, 1.0]:
			var s := 0.0
			for i in 5:
				var w: float = TOOTH_W[k][i]
				var h: float = TOOTH_H[k][i]
				var a := _arch(back, s + w * 0.5)
				s += w
				var p: Vector3 = a[0]
				p.x *= side
				var yaw: float = float(a[1]) * side
				var dark := 1.0 - 0.7 * smoothstep(0.003, 0.018, absf(p.x))
				# the upper teeth hang to 1.2 mm over the lips' line, the lowers stand to 0.5 mm under it, behind them
				var y := 0.0012 + h * 0.5 if k == 0 else -0.0005 - h * 0.5
				var c := p + Basis(Vector3.UP, yaw) * Vector3(0.0, y, -0.0032)
				_mp_box(st, c, yaw, Vector3(w * 0.88, h, 0.0062 if k == 0 else 0.0058), tooth * dark)
				var gy := y + (h * 0.5 + 0.0025) * (1.0 if k == 0 else -1.0)
				_mp_box(st, p + Basis(Vector3.UP, yaw) * Vector3(0.0, gy, -0.0045), yaw, Vector3(w * 1.02, 0.006, 0.0085), gum * dark)
		if k == 1:
			_mp_ball(st, Vector3(0.0, -0.013, -0.033), Vector3(0.017, 0.006, 0.019), _mp_lin(Color(0.58, 0.25, 0.26)))
		var m := StandardMaterial3D.new()
		m.albedo_texture = enamel_tex
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.55 if k == 0 else 0.6
		var mesh := st.commit()
		mesh.surface_set_material(0, m)
		out.append(mesh)
	_mouth_cache["parts"] = out
	return out


# the talk shapes at these amounts (open, round, wide, grin) plus brow lift and therian jaw, each over the record's own weight
func _talk_shapes_set(mix: Array, brw: float = 0.0) -> void:
	for e: Array in _talk_sh:
		var mi := e[0] as MeshInstance3D
		if is_instance_valid(mi):
			mi.set_blend_shape_value(int(e[1]), float(e[3]) + float(mix[int(e[2])]))
	for e_t: Array in _talk_extra_sh:
		var mi_t := e_t[0] as MeshInstance3D
		if is_instance_valid(mi_t):
			mi_t.set_blend_shape_value(int(e_t[1]), clampf(talk_open, 0.0, 1.0))
	for e_b: Array in _brow_sh:
		var mi_b := e_b[0] as MeshInstance3D
		if is_instance_valid(mi_b):
			mi_b.set_blend_shape_value(int(e_b[1]), clampf(brw, 0.0, 1.2))
	# the lower teeth and the tongue go with the jaw: each shape's reach (faces teeth jaw) times its weight, the
	# record's own and the syllable's
	if _teeth_lo != null and is_instance_valid(_teeth_lo) and not _no_mouth:
		var off := Vector3.ZERO
		var T: Array = kit.get("morph", {}).get("targets", [])
		for k in mini(3, _teeth_jaw.size()):
			var ti := T.find(TALK_SHAPES[k])
			var wk := float(mix[k]) + (_morph_w[ti] if ti >= 0 and ti < _morph_w.size() else 0.0)
			off += KChar._v(_teeth_jaw[k]) * wk
		_teeth_lo.position = _teeth_lip + off


func _process(dt: float) -> void:
	_blinks(dt)
	_talk_jaw(dt)
	if _clip == "":
		if not _kx.is_empty():
			KCharExtraplanar.update(self, dt)
		return
	# the hips start from the base body's rest (a clip without a hips position track leaves them there), so the
	# morph delta below is added once, not once a frame
	skeleton.set_bone_pose_position(_hips, KChar._v(skel["joints"][_hips]["t"]))
	var c0 := _clip
	var t0 := player.current_animation_position if player.is_playing() else -1.0
	_advance(0.0 if out_cold else _pace(dt))
	if t0 >= 0.0:
		_contacts(c0, t0, player.current_animation_position if player.is_playing() else player.get_animation(c0).length)
	_pose_fade += dt * cadence
	if not _loco.is_empty():
		_loco_blend(dt)
	# the clip writes the hips where the base body's are; the morph moves them (in the step a clip ends too)
	skeleton.set_bone_pose_position(_hips, _hips_clip())
	_at_end = not player.is_playing() and (t0 >= 0.0 or _at_end)
	_after_clip(dt)
	_capes_step(dt)
	_skirts_step(dt)
	_chain_fresh = not _lies_on_lap()
	_clip_over()


## the cloth alone stepped on the pose as it stands, no clip advanced: a body held in a pose and moved (carried over a
## shoulder, krator/party/kcaptives.gd) hangs its coat, cape and skirt to the world's down as it goes, and trousers and
## boots under a long coat are drawn in to the legs where they now are (_leg_caps), not where the last full step had them
func settle_cloth(dt: float) -> void:
	if skeleton == null or dt <= 0.0:
		return
	_cloth_step(dt)
	_leg_caps()
	_capes_step(dt)
	_skirts_step(dt)
	_chain_fresh = true


## a step without a clip: something else has the bones (a body thrown loose, krator/combat/kragdoll.gd), and all that goes with them follows.
## `still`: it lies as it did the step before, and only what it wears falls on
func step_loose(dt: float, still := false) -> void:
	if skeleton == null or dt <= 0.0:
		return
	if still:
		_cloth_step(dt)
		_tail(dt)
		_leg_caps()
		_tassels(dt)
	else:
		_go_along(dt)
	_capes_step(dt)
	_skirts_step(dt)
	_chain_fresh = true


## its node has been put somewhere else under a body that stays where it is, and so does what it wears. `was`: the skeleton's
## global_transform before (capes and skirts see to it themselves)
func stay_put(was: Transform3D) -> void:
	var by := skeleton.global_transform.affine_inverse() * was
	var par := skeleton.get_bone_parent(_hips)
	var held := _gp(par) if par >= 0 else Transform3D()
	var hips := held.affine_inverse() * by * _gp(_hips)
	skeleton.set_bone_pose_position(_hips, hips.origin)
	skeleton.set_bone_pose_rotation(_hips, hips.basis.get_rotation_quaternion())
	var strings: Array = [_tl] if _tl.has("x") else []
	for key: String in _cloth:
		strings.append_array(_cloth[key]["chains"])
	for s: Dictionary in strings:
		for k: String in ["x", "xp"]:
			var pts: Array = s.get(k, [])
			for i in pts.size():
				pts[i] = by * (pts[i] as Vector3)


# ---- kilts and skirts as a ring of cloth (kchar_skirt.gd): a legs piece that is a closed tube, a grid in UV, with no
# cloth joints (the Godot-native kilts) wears its repaired mesh (_live_meshes) and, for a figure stepped in full
# (_process, with `cloth` on), hangs from the hips and is pushed out by the legs. `skirt_sim` off: the piece as built
const KCharSkirt := preload("res://krator/character/kchar_skirt.gd")
var skirt_sim := true
var _skirts: Array = []
var _skirts_set := false
var _skirts_on := false


func _skirt_caps() -> Array:
	var caps: Array = []
	for cp_v: Variant in _caps:
		var c: Dictionary = cp_v
		if c.get("pa") != null:
			continue
		var nm := skeleton.get_bone_name(int(c["a"]))
		if not (nm.contains("UpLeg") or nm.ends_with("Leg")):
			continue
		var ends := _cap_ends(c)
		caps.append({"a": ends[0], "b": ends[1], "r": float(c["r"]), "ra": float(c.get("ra", c["r"])), "rb": float(c.get("rb", c["r"])),
			"shin": not nm.contains("UpLeg"), "side": nm.left(1), "bend": 0.0})
	# a bent knee: 1 - (the thigh's way . the shin's way), on both of the leg's capsules
	for th: Dictionary in caps:
		if bool(th["shin"]):
			continue
		for sh: Dictionary in caps:
			if bool(sh["shin"]) and sh["side"] == th["side"]:
				var bend := clampf(1.0 - ((th["b"] as Vector3) - (th["a"] as Vector3)).normalized().dot(((sh["b"] as Vector3) - (sh["a"] as Vector3)).normalized()), 0.0, 1.0)
				th["bend"] = bend
				sh["bend"] = bend
	return caps


func _skirts_step(dt: float) -> void:
	if not skirt_sim or not cloth:
		_skirts_off()
		return
	if not _skirts_set:
		_skirts_set = true
		_skirts.clear()
		for id: String in _live:
			var mi := _live[id] as MeshInstance3D
			if mi == null or not mi.visible or not mi.has_meta("skirt"):
				continue
			var sk_sim: RefCounted = KCharSkirt.make(self, mi, mi.get_meta("skirt"))
			if sk_sim != null:
				_skirts.append(sk_sim)
	if _skirts.is_empty():
		return
	var caps := _skirt_caps()
	for sk_v: Variant in _skirts:
		(sk_v as RefCounted).set("wind", cape_wind)
		(sk_v as RefCounted).call("step", dt, caps)
	_skirts_on = true


func _skirts_off() -> void:
	if not _skirts_on:
		return
	_skirts_on = false
	for sk_v: Variant in _skirts:
		(sk_v as RefCounted).call("off")


# ---- capes as sheets (kchar_cape.gd): a back piece that is a grid in UV with no cloth joints (the Godot-native capes)
# is simulated as a sheet and shown through its shader, for a figure stepped in full (_process, with `cloth` on); a crowd
# figure (step_crowd_lod) wears it as it is skinned. `cape_sim` off: never. `cape_wind`: the world's wind, m/s
const KCharCape := preload("res://krator/character/kchar_cape.gd")
var cape_sim := true
var cape_wind := Vector3.ZERO
var _capes: Array = []
var _capes_set := false
var _capes_on := false


func _capes_step(dt: float) -> void:
	if not cape_sim or not cloth:
		_capes_off()
		return
	_capes_make()
	if _capes.is_empty():
		return
	# the limbs the cloth is kept out of: the thighs and shins from the seat down, the arms
	var caps: Array = []
	for cp_v: Variant in _caps:
		var c: Dictionary = cp_v
		if c.get("pa") != null:
			continue
		var nm := skeleton.get_bone_name(int(c["a"]))
		var leg := nm.contains("UpLeg") or nm.ends_with("Leg")
		if not (leg or nm.contains("Arm")):
			continue
		var ends := _cap_ends(c)
		caps.append({"a": ends[0], "b": ends[1], "r": float(c["r"]), "row0": 2})
	for cape_v: Variant in _capes:
		(cape_v as RefCounted).set("wind", cape_wind)
		(cape_v as RefCounted).call("step", dt, caps)
	_capes_on = true


func _capes_make() -> void:
	if _capes_set:
		return
	_capes_set = true
	_capes.clear()
	for id: String in _live:
		var mi := _live[id] as MeshInstance3D
		if mi == null or not mi.visible or not mi.has_meta("part"):
			continue
		var part: Dictionary = mi.get_meta("part")
		if String(part.get("slot", "")) != "back" or _cloth.has(String(part.get("key", ""))):
			continue
		var cp: RefCounted = KCharCape.make(self, mi)
		if cp != null:
			_capes.append(cp)


## the distance tier (a figure stepped as a crowd figure, near enough for its near pose): the shader leans the cape with
## the air the figure's own motion makes; no simulation (KCharCape.sway)
func _capes_sway(dt: float) -> void:
	if not cape_sim:
		_capes_off()
		return
	_capes_make()
	for cape_v: Variant in _capes:
		(cape_v as RefCounted).set("wind", cape_wind)
		(cape_v as RefCounted).call("sway", dt)
	_capes_on = not _capes.is_empty()


func _capes_off() -> void:
	if not _capes_on:
		return
	_capes_on = false
	for cape_v: Variant in _capes:
		(cape_v as RefCounted).call("off")


# ---- the cloth chains' crowd tier (the owner, 2026-12-01: "Crowd tier for chains"). A figure stepped as a crowd figure
# does not run the chains (_cloth_step). When its clip has moved it (_crowd_cloth), its robes, skirts and coats are hung
# straight down from the hips, each chain from the place on them it was cut at (_chains_hang), or, if it sits, laid over its
# lap (_chains_lap), and the shader is given the legs as they are in this pose (_caps_set). Riding the trunk, which leans as
# much as 17 degrees in a clip, a coat was swept back off the legs; and trousers under a coat,
# drawn in to where the legs last were, came out as spikes. It is done again only once a joint has moved (CROWD_EPS: a
# standing crowd is left be), and not at all while the figure's far mesh is drawn.
# At its near pose each chain also leans out from the body by the air the figure's own motion makes on its side (the air from
# in front of a runner pushes the back of a robe out behind it; a chain the air comes onto from behind does not lean in:
# the legs are there), the lean shared down the chain so it curves, and eased in and out; with `chain_sway` off none leans.
# A figure stepped in full again starts its chains from their rest.
var chain_sway := true
const CHAIN_LEAN := 0.11              # radians a chain leans a (m/s) of air onto its side
const CHAIN_LEAN_MAX := 0.75          # radians at most, the whole chain
const CHAIN_AIR_EPS := 0.06           # m/s: a change of air smaller than this leaves the bones be
const CHAIN_LEG_PAD := 0.035          # metres past a leg a chain of the lap is kept (the cloth's thickness, what the leg wears)
const CHAIN_LAYER_GAP := 0.025        # and this more a layer up (a drape stays over the skirt it hangs on)
const CROWD_TUCK := 0.04
const CROWD_EPS := 0.01               # metres a joint moves before the cloth is hung and pushed out again: a pixel at 10 m
const CROWD_EPS_NEAR := 0.003         # and at the near pose
var _chain_air := Vector3.ZERO
var _chain_prev := Transform3D()
var _chain_has_prev := false
var _chain_fresh := true              # the full step (or a new outfit) last set the chain bones
var _chain_applied := Vector3.ZERO    # the air the bones were last turned for
var _hang_on := false                 # the chains were last hung (or laid over the lap: _lap_on), not left by the full step
var _hang_bent := false               # and some leaned: the links under their first are turned
var _hang_q := Quaternion()           # how what hangs under the hips is turned from the cut: the way they face, no more, on one
var _cloth_busy := false              # who is up, or with the body on one who lies. And some has not turned as far as it is to
var _crowd_at := PackedVector3Array() # where the joints were then (CAP_JOINTS)
# the outfit's, with _caps_prep's: one worn piece the cloth step is for (hidden while the far mesh is drawn); whether a mantle
# or a poncho is worn, which a raised arm lifts; and the chains that hang, by the joint they are bound to: [joint, whether they
# hang from a link further down, the joint's bind, the first hanging links, the places they hang from, their upper joints'
# places, their ways out from the hips, the links under each, how each of those and of the first are turned from the cut to
# clear a layer under them (none: null)]
var _cq_show: MeshInstance3D = null
var _cq_arms := false
var _cq_hang: Array = []
var _cq_hip_in := Transform3D()       # the hips' bind


func _crowd_prep() -> void:
	_cq_show = null
	_cq_arms = false
	_cq_hang = []
	var worn := []
	var links := 0
	for key in _cloth:
		var c: Dictionary = _cloth[key]
		if c["on"]:
			for ch: Dictionary in c["chains"]:
				ch["hip_y"] = c["hip_y"]
				worn.append(ch)
				links += (ch["bones"] as Array).size()
			_cq_show = c["worn"]
	_lap_turn.resize(links)
	if _cq_show == null:                      # no chains: a piece the shader pushes, draws in or tucks
		var mats: Array = _cq_push + _cq_draw + _cq_tuck
		for mi: MeshInstance3D in _live.values():
			for s in mi.get_surface_override_material_count():
				var ov_m := mi.get_surface_override_material(s)
				if _cq_show == null and ov_m is ShaderMaterial and mats.has(ov_m):
					_cq_show = mi
		return
	worn.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("layer", 0)) < int(b.get("layer", 0)))
	_cq_hip_in = worn[0]["binds"].get(_hips, Transform3D(Basis(), -skeleton.get_bone_global_rest(_hips).origin))
	var hip := _cq_hip_in.affine_inverse().origin
	var by := {}
	for ch: Dictionary in worn:
		var bones: Array = ch["bones"]
		var P: Array = ch["p"]
		var joint := int(ch["parent"])
		_cq_arms = _cq_arms or skeleton.get_bone_name(joint) in ["Spine1", "Spine2", "Neck"]
		# the first link that ends below the hip joints; of one from the shoulders down past them, the next, if there is one
		var k0 := 0
		while k0 < bones.size() and (P[k0 + 1] as Vector3).y > float(ch["hip_y"]):
			k0 += 1
		if k0 < bones.size() - 1 and (P[k0] as Vector3).y > float(ch["hip_y"]) * 1.2:
			k0 += 1
		ch["cut"] = P
		# its way out from the body is its places' together: a wrap's edge starts near the body's axis, and from its top alone
		# its way went right round as the hips tipped
		var out := Vector3.ZERO
		for k in range(1, P.size()):
			out += Vector3(P[k].x - hip.x, 0.0, P[k].z - hip.z)
		ch["out"] = out.normalized()
		if k0 >= bones.size():
			continue                          # it ends above them: a shoulder cape goes with the body
		var C := _clear_of(ch, k0, worn, hip)
		ch["cut"] = C
		var id := joint * 2 + mini(k0, 1)
		if not by.has(id):
			by[id] = [joint, k0 > 0, ch["pbind"], [], [], [], [], [], []]
		var g: Array = by[id]
		g[3].append(bones[k0])
		g[4].append(C[k0])
		g[5].append(P[k0 - 1] if k0 > 0 else Vector3.ZERO)
		g[6].append(ch["out"])
		g[7].append(PackedInt32Array(bones.slice(k0 + 1)))
		var turns: Variant = null
		if not is_same(C, P):
			turns = []
			var last := Quaternion()
			for k in range(k0, bones.size()):
				var u := ((P[k + 1] as Vector3) - (P[k] as Vector3)).normalized()
				var v := ((C[k + 1] as Vector3) - (C[k] as Vector3)).normalized()
				var t := Quaternion(u, v) if u.dot(v) < 0.99999 else Quaternion()
				turns.append(last.inverse() * t)
				last = t
			ch["turns"] = turns
		g[8].append(turns)
	for id: int in by:
		var g: Array = by[id]
		_cq_hang.append([g[0], g[1], g[2], PackedInt32Array(g[3]), PackedVector3Array(g[4]), PackedVector3Array(g[5]),
			PackedVector3Array(g[6]), g[7], g[8] if g[8].any(func(t: Variant) -> bool: return t != null) else null])


## a chain's places as it was cut, from its k0th link down moved out clear of the layers it hangs over (_layered's rule, here
## once: a tunic hangs outside a skirt that flares wider than it does)
func _clear_of(ch: Dictionary, k0: int, worn: Array, hip: Vector3) -> Array:
	var P: Array = ch["p"]
	var layer := int(ch.get("layer", 0))
	var C := P
	for k in range(maxi(k0, 1), P.size()):
		var p: Vector3 = P[k]
		var way := Vector2(p.x - hip.x, p.z - hip.z)
		var r := way.length()
		if r < 1e-4:
			continue
		way /= r
		var rq := r
		for o: Dictionary in worn:
			if int(o.get("layer", 0)) >= layer:
				break                             # (the lowest first)
			var Q: Array = o["cut"]
			var q0: Vector3 = Q[0]
			if (o["whole"] and not ch["whole"]) or (q0.x - hip.x) * way.x + (q0.z - hip.z) * way.y <= 0.0:
				continue
			for j in Q.size() - 1:
				var a: Vector3 = Q[j]
				var b: Vector3 = Q[j + 1]
				if a.y < p.y - 0.14 or b.y > p.y + 0.14:
					continue
				var ab := b - a
				var q := a + ab * clampf((p - a).dot(ab) / maxf(1e-9, ab.length_squared()), 0.0, 1.0)
				var d := p.distance_to(q)
				var s := Vector2(q.x - hip.x, q.z - hip.z)
				if d < 0.2 and absf(p.y - q.y) < 0.14 and s.dot(way) > 0.0:
					rq = maxf(rq, s.length() + LGAP * (1.0 - 0.5 * maxf(0.0, d - 0.08) / 0.12))
		if rq > r + 1e-4:
			if is_same(C, P):
				C = P.duplicate()
			C[k] = Vector3(hip.x + way.x * rq, p.y, hip.z + way.y * rq)
	return C


## the crowd step's cloth, on the pose as the clip has just left it
func _crowd_cloth(dt: float, near_ik: bool) -> void:
	if _push_mats.is_empty() and _cloth.is_empty():
		return
	_caps_prep()
	if _cq_show == null or not _cq_show.visible:
		return
	var J := PackedVector3Array()
	J.resize((CAP_JOINTS.size() if four_arms else 16) if _cq_arms else CAP_LEGS)
	var moved := _chain_fresh or _crowd_at.size() != J.size()
	var eps := (CROWD_EPS_NEAR if near_ik else CROWD_EPS) / size
	for i in J.size():
		J[i] = skeleton.get_bone_global_pose(_cq_j[i]).origin
		moved = moved or J[i].distance_squared_to(_crowd_at[i]) > eps * eps
	var air := _crowd_air(dt, near_ik) if not _cq_hang.is_empty() else Vector3.ZERO
	if not moved and not _cloth_busy and air.distance_squared_to(_chain_applied) < CHAIN_AIR_EPS * CHAIN_AIR_EPS:
		return
	_crowd_at = J
	_chain_applied = air
	var hT := skeleton.get_bone_global_pose(_hips)
	if not _cq_hang.is_empty() and not spring_sim:
		var sits := _lies_on_lap() or _seated(J, hT)
		var turning := _hang_way(J, hT, dt, sits)
		if not _chains_lap(J, hT, dt, sits, turning):
			_chains_hang(hT, air)
			_cloth_busy = turning
	_chain_fresh = false
	_caps_set(J, hT, false)


## the air on the figure as it moves, in its own space, eased; past the near pose it dies down
func _crowd_air(dt: float, near_ik: bool) -> Vector3:
	var air := Vector3.ZERO
	if near_ik and chain_sway:
		var xf := skeleton.global_transform
		if _chain_has_prev and dt > 1e-5:
			var m := xf.affine_inverse() * _chain_prev
			if m.origin.length() < 0.9:
				air = m.origin / dt                     # the air a still world makes on the moving figure, in its own space
		_chain_prev = xf
		air += xf.basis.inverse() * cape_wind
	elif _chain_air == Vector3.ZERO:
		return _chain_air
	_chain_has_prev = near_ik and chain_sway
	_chain_air = _chain_air.lerp(air, 1.0 - exp(-dt * 4.0))
	if not _chain_has_prev and (not chain_sway or _chain_air.length_squared() < CHAIN_AIR_EPS * CHAIN_AIR_EPS):
		_chain_air = Vector3.ZERO
	return _chain_air


## the chains as their garments were cut: each joint where it is in the body's bind pose, going with the joint it is bound to;
## hung, those of an upper layer clear of the one under it
func _chains_cut(hung: bool) -> void:
	for key in _cloth:
		var c: Dictionary = _cloth[key]
		if not c["on"]:
			continue
		c["reset"] = true                           # (the full step starts again from the rest)
		if hung:
			c["laid"] = false                       # (nor on a lap)
			c["lap"] = 0.0
		for ch: Dictionary in c["chains"]:
			var bones: Array = ch["bones"]
			var n := bones.size()
			ch["set"] = false
			var P: Array = ch["cut"] if hung else ch["p"]
			var turns: Array = ch.get("turns", []) if hung else []
			var last := Quaternion()                # the link above's turn from the cut
			for k in n:
				var t: Quaternion = turns[k - n + turns.size()] if k >= n - turns.size() else Quaternion()
				skeleton.set_bone_pose_rotation(bones[k], (ch["q0"] as Quaternion) * t if k == 0 else t)
				skeleton.set_bone_pose_position(bones[k], (ch["pbind"] as Transform3D) * (P[0] as Vector3) if k == 0 else last.inverse() * ((P[k] as Vector3) - (P[k - 1] as Vector3)))
				last = last * t


## the way the cloth under the hips hangs (_hang_q): straight down, facing as the hips do; or, the thighs level (one lies down)
## or the hips upside down (a roll), along the body as it was cut. It turns no faster than LAP_RATE: one is down on the ground
## in a tenth of a second, and the hem went 80 centimetres in one step of it. True while it is still turning
func _hang_way(J: PackedVector3Array, hT: Transform3D, dt: float, sits: bool) -> bool:
	var fwd := (J[0] - J[4]).cross(Vector3.UP)
	var to := Quaternion(Vector3.UP, atan2(fwd.x, fwd.z))
	if not sits:
		var legs := ((J[0] - J[1]).normalized() + (J[4] - J[5]).normalized()).y * 0.5
		var stands := smoothstep(0.25, 0.5, legs) * smoothstep(-0.3, 0.05, hT.basis.y.normalized().y)
		if stands < 1.0:
			to = (hT.basis * _cq_hip_in.basis).get_rotation_quaternion().slerp(to, stands)
	var far := _hang_q.angle_to(to)
	var most := INF if _chain_fresh else LAP_RATE * dt
	_hang_q = to if far <= most else _hang_q.slerp(to, most / far)
	return far > most


## the chains hung: of each, the first link that ends below the hip joints turned to hang straight down, as it was cut but the
## way the hips face, from its own place on the hips (a shirt's are bound to the spine: with it they went back into the kilt
## under them); the links above go with the body, those under it hang on in its line. One turn serves every chain of a joint
func _chains_hang(hT: Transform3D, air: Vector3) -> void:
	if _chain_fresh or not _hang_on or _lap_on:
		_chains_cut(true)
		_hang_bent = false
	_hang_on = true
	_lap_on = false
	var on_hips := hT * _cq_hip_in
	var wind := _hang_q.inverse() * air * CHAIN_LEAN
	var leans := wind.length_squared() > 1e-6
	for g: Array in _cq_hang:
		var joint: int = g[0]
		var F := hT if joint == _hips else skeleton.get_bone_global_pose(joint)
		if g[1]:
			F = F * (g[2] as Transform3D)
		var q := F.basis.get_rotation_quaternion().inverse() * _hang_q
		var bones: PackedInt32Array = g[3]
		if joint != _hips:
			var to := F.affine_inverse() * on_hips
			var at: PackedVector3Array = g[4]
			var from: PackedVector3Array = g[5]
			for i in bones.size():
				skeleton.set_bone_pose_position(bones[i], to * at[i] - from[i])
		var cleared: Variant = g[8]
		if not leans and not _hang_bent:
			if cleared == null:
				for b in bones:
					skeleton.set_bone_pose_rotation(b, q)
			else:
				for i in bones.size():
					skeleton.set_bone_pose_rotation(bones[i], q * (cleared[i][0] as Quaternion) if cleared[i] != null else q)
			continue
		var outs: PackedVector3Array = g[6]
		var tails: Array = g[7]
		for i in bones.size():
			var o := outs[i]
			var tail: PackedInt32Array = tails[i]
			var on := clampf(wind.dot(o), 0.0, CHAIN_LEAN_MAX)
			var ax := Vector3(-o.z, 0.0, o.x)           # about it down turns toward o
			var first := Quaternion(ax, on * (0.35 if tail.size() > 0 else 1.0)) if on > 0.0 else Quaternion()
			var each := Quaternion(ax, on * 0.65 / tail.size()) if on > 0.0 and tail.size() > 0 else Quaternion()
			var turns: Variant = cleared[i] if cleared != null else null
			skeleton.set_bone_pose_rotation(bones[i], q * first if turns == null else q * first * (turns[0] as Quaternion))
			for k in tail.size():
				skeleton.set_bone_pose_rotation(tail[k], each if turns == null else each * (turns[k + 1] as Quaternion))
	_hang_bent = leans


# ---- the lap. Turned as one line about its top, a chain that cleared a raised thigh stood out past the knee, and a seated
# figure's skirt with it, stiff as a tent; at its rest it hung through the thighs and left them bare. A seated figure's chains
# are turned joint by joint: each link hangs from the last as the garment was cut, turned out from the body by the least that
# keeps it off the thighs, the knees and the shins (balls along them), so a skirt lies along the lap and falls from the knee.
# Its legs are nearly still: the lap is laid again only when they have moved. No link turns faster than LAP_RATE (laid at once,
# a hem sprang half a metre as one sat down, and a chain that a thigh just caught as far)
const LAP_EPS := 0.012                # metres a knee or an ankle moves, seen from the hips, before the lap is laid again
const LAP_MAX := 2.2                  # radians a link is turned out from hanging, at most
const LAP_WAY := 0.6                  # how far a chain over a thigh is turned from its own way out to the thigh's
const LAP_WIDE := 0.5                 # and of its radius a leg counts as wider for a chain that goes over it
const LAP_RATE := 8.0                 # radians a second a link turns, at most: a jog's thigh
const LAP_OVER := 0.012               # metres over the ground it sits on that the cloth of one who sits there lies
const LAP_DRAW := 0.5                 # metres a second a link is drawn along the one above it, at most: what lies on a lap is gathered up
const LAP_TURN := 7.0                 # radians a second a link turns, at most, as it is laid on a lap or let off it (the hem of six of them goes 17 cm a step)
var _lap_on := false                  # the chains were last laid over the lap
var _lap_turn := PackedFloat32Array() # how far each link of the worn chains is turned out from hanging
var _lap_air := Vector3.ZERO          # in this air
var _lap_was := PackedVector3Array()  # the hip joints, knees and ankles (left, right), from the hips, when it was laid; the ground


## whether there is a lap in this pose for the cloth to lie in, the hips being upright (lying down, a skirt as it was cut lies
## along the legs): both thighs more than 45 degrees out from hanging and neither behind it (one sits, rides, rows, squats), or
## one of them before it, more than 57 with the hips low (a lunge, a crouch) or more than 78 (one kneels on the other knee,
## climbs), till it is less than 41: a walk's and a run's never are, so their cloth does not come and go with every step
func _seated(J: PackedVector3Array, hT: Transform3D) -> bool:
	if hT.basis.y.normalized().y <= 0.7:
		return false
	var tl := (J[1] - J[0]).normalized()
	var tr := (J[5] - J[4]).normalized()
	var fwd := (J[0] - J[4]).cross(Vector3.UP).normalized()
	var both := -0.78 if _lap_on else -0.7
	var low := hT.origin.y + skeleton.position.y / size < 0.85 * _cq_hip_y
	var one := -0.75 if _lap_on else -0.55 if low else -0.2
	if (tl.y < both or tr.y < both or tl.dot(fwd) <= -0.2 or tr.dot(fwd) <= -0.2) \
			and (tl.y < one or tl.dot(fwd) < 0.3) and (tr.y < one or tr.dot(fwd) < 0.3):
		return false
	return true


## the chains laid over the lap of a figure that sits (left be if they lie there already), from hanging when it has just sat
## down; let down again as it gets up. False once they hang, and are _chains_hang's. Whoever sits on something, or on the
## ground, has the strips over its lap where the full step has them (_lap_crowd); the rest of them, and those of one who
## rides, kneels, squats or climbs, are held off the legs link by link
func _chains_lap(J: PackedVector3Array, hT: Transform3D, dt: float, sits: bool, turning: bool) -> bool:
	var lies := _lap_on and not _chain_fresh
	if not sits and not lies:
		return false
	var hip := hT.origin
	var legs := PackedVector3Array([J[0] - hip, J[1] - hip, J[2] - hip, J[4] - hip, J[5] - hip, J[6] - hip])
	# the ground, for one who sits on it: what reaches it lies out on it
	var on_it := _sits != null and _sits.goes_down or _down > 0.0
	var floor_y := -skeleton.position.y / size
	legs.append(Vector3(0.0, floor_y - hip.y, 0.0) if on_it else Vector3.ZERO)
	# on the way down there it curls out before it is at the ground, and lies close once down (let first come to the ground,
	# a hem had to go off sideways at once: it went 8 cm through it)
	var soon := 0.0
	if on_it and (_sits.clip == _clip if _sits != null else _on_floor(_clip)):
		soon = 1.0 - smoothstep(0.7, 1.0, _sits.k if _sits != null else _down)
	if sits and lies and not _cloth_busy and _chain_applied.distance_to(_lap_air) < CHAIN_AIR_EPS:
		var moved := false
		for i in 7:
			moved = moved or legs[i].distance_squared_to(_lap_was[i]) > LAP_EPS * LAP_EPS
		if not moved:
			return true
	var was := _lapped or _lap_eases
	var lap := {}
	if sits:
		var hm: Vector3 = (_binds[_hips] as Transform3D).affine_inverse().origin if _binds.has(_hips) else skeleton.get_bone_global_rest(_hips).origin
		var upright := on_it or not skeleton.is_inside_tree() or skeleton.global_transform.basis.y.normalized().y > 0.95
		lap = _lap_frame((hip.y - floor_y) / maxf(hm.y, 0.3) if upright else INF, on_it)
	else:
		_lapped = false
	var had := _links() if (was or _lapped) and not _chain_fresh else []
	if not lies:
		_chains_cut(false)
		_lap_turn.fill(0.0)
	var most := INF if _chain_fresh else LAP_RATE * dt
	_lap_on = true
	_cloth_busy = turning or soon > 0.0
	_hang_on = true
	_lap_was = legs
	_lap_air = _chain_applied
	_lap_crowd(lap, floor_y + 0.008 / size)
	var on_hips := hT * _cq_hip_in
	var fwd := (legs[0] - legs[3]).cross(Vector3.UP).normalized()
	var hangs := Basis(_hang_q)
	var side := Vector3.UP.cross(fwd)               # (the figure's left)
	# the way each thigh goes, on the level (the right's, the left's): forward, as far as it hangs or goes back (that of a
	# thigh just off hanging is any way at all, and a chain that follows it sprang from the front to the back)
	var way: Array[Vector3] = []
	for i: int in [3, 0]:
		var t := legs[i + 1] - legs[i]
		var l := t.length()
		t = Vector3(t.x, 0.0, t.z)
		t -= fwd * minf(t.dot(fwd), 0.0)
		way.append((t + fwd * l * (1.0 - smoothstep(0.3, 0.7, t.length() / l))).normalized())
	# the legs as balls a hand apart, their radii as the colliders taper
	var balls := PackedVector4Array()
	for e in 2:
		for s in 2:
			var cuts := 4 - s
			for q in cuts:
				var t := float(q + 1) / cuts
				var at := hip + legs[e * 3 + s].lerp(legs[e * 3 + s + 1], t)
				balls.append(Vector4(at.x, at.y, at.z, lerpf(_cq_lap_r[s * 4 + e * 2], _cq_lap_r[s * 4 + e * 2 + 1], t)))
	var next := 0                                   # the next chain's first link in _lap_turn
	for key in _cloth:
		var c: Dictionary = _cloth[key]
		if not c["on"]:
			continue
		var hip_y: float = c["hip_y"]
		var on_lap: bool = _lapped and c["laid"]
		var share := move_toward(float(c.get("lap", 0.0)), float(on_lap), dt * 6.0) if not _chain_fresh else float(on_lap)
		_cloth_busy = _cloth_busy or share != float(on_lap)
		c["lap"] = share
		for ch: Dictionary in c["chains"]:
			var bones: Array = ch["bones"]
			var P: Array = ch["p"]
			var n := bones.size()
			var link := next
			next += n
			if n == 0:
				continue
			var out: Vector3 = ch["out"]
			if on_lap and ch["laid"]:
				# (how far out it lies: it goes on from there when it is let off the lap)
				var to := side * out.x + fwd * out.z
				for k in n:
					var v0: Vector3 = hangs * ((P[k + 1] as Vector3) - (P[k] as Vector3))
					var v1: Vector3 = ch["x"][k + 1] - ch["x"][k]
					_lap_turn[link + k] = clampf(atan2(v1.dot(to), -v1.y) - atan2(v0.dot(to), -v0.y), 0.0, LAP_MAX)
				ch["set"] = true
				continue
			if ch.get("set", false):                    # (its joints as far apart as they were cut again)
				ch["set"] = false
				for k in range(1, n):
					skeleton.set_bone_pose_position(bones[k], (P[k] as Vector3) - (P[k - 1] as Vector3))
			# a chain that starts at the waist starts on the hips, whatever it is bound to (as _chains_hang's), one from the
			# shoulders on its own joint
			var G := skeleton.get_bone_global_pose(int(ch["parent"]))
			var on := on_hips if (P[0] as Vector3).y < hip_y * 1.2 else G * (ch["pbind"] as Transform3D)
			var tp := on * (P[0] as Vector3)
			skeleton.set_bone_pose_position(bones[0], G.affine_inverse() * tp)
			var o := side * out.x + fwd * out.z
			if o == Vector3.ZERO:
				continue
			# a chain over a thigh goes the thigh's way (fanned out from the middle, the cloth was stretched across the knees)
			var th := way[0].lerp(way[1], clampf(0.5 + 4.0 * o.dot(side), 0.0, 1.0)).normalized()
			o = o.lerp(th, LAP_WAY * clampf(o.dot(th) * 1.5, 0.0, 1.0)).normalized()
			var ax := Vector3(-o.z, 0.0, o.x)           # about it down turns toward o
			var pad := CHAIN_LEG_PAD + CHAIN_LAYER_GAP * float(int(ch.get("layer", 0)) % 3)
			# the balls the chain's upright plane cuts: how far down and out from its top, and the cut's radius (its top lies on
			# the body: no ball reaches over it)
			var cut := PackedVector3Array()
			for s in balls:
				var rx := s.x - tp.x
				var rz := s.z - tp.z
				var co := rx * o.x + rz * o.z
				# (half its radius wider for a chain that goes over it: between two chains, one on the thigh and one let down beside
				# it, the knee came through. Not for one that hangs beside or behind it: a shirt's tail stood out round the waist)
				var w := maxf(absf(rx * ax.x + rz * ax.z) - LAP_WIDE * clampf(co, 0.0, s.w), 0.0)
				var q2 := (s.w + pad) * (s.w + pad) - w * w
				if q2 > 0.0:
					var cd := tp.y - s.y
					cut.append(Vector3(cd, co, minf(sqrt(q2), sqrt(cd * cd + co * co) * 0.98)))
			var body := on.basis.orthonormalized()
			var inv := G.basis.orthonormalized().transposed()
			var grow := G.basis.x.length()              # (a giant's joints carry its scale)
			var lean := clampf(CHAIN_LEAN * _lap_air.dot(o), 0.0, CHAIN_LEAN_MAX)
			var deep := tp.y - floor_y - LAP_OVER / size * float(1 + int(ch.get("layer", 0)) % 3) if on_it else INF
			var qd := 0.0
			var qo := 0.0
			for k in n:
				# above the hip joints the cloth lies on the body and goes with it; below, it hangs
				var B := body if (P[k + 1] as Vector3).y > hip_y else hangs
				var v: Vector3 = B * ((P[k + 1] as Vector3) - (P[k] as Vector3))
				var vo := v.x * o.x + v.z * o.z
				var l := sqrt(v.y * v.y + vo * vo) * grow
				var a0 := atan2(vo, -v.y)
				var a1 := a0 + lean * (0.35 + 0.65 * float(k) / float(maxi(n - 1, 1)))
				for q in cut:
					var cd := q.x - qd
					var co := q.y - qo
					var rho := sqrt(cd * cd + co * co)
					if rho - q.z >= l:
						continue
					var half := PI * 0.5
					if rho > q.z:
						half = asin(q.z / rho) if rho * rho - q.z * q.z <= l * l else acos(clampf((l * l + rho * rho - q.z * q.z) / (2.0 * l * rho), -1.0, 1.0))
					a1 = maxf(a1, atan2(co, cd) + half)
				# the ground: the link is turned so far out as ends on it, at once; on the way down, along a quarter round to it
				var least := 0.0
				if on_it:
					var room := maxf(deep - qd, 0.0) / maxf(l, 1e-4)
					if room < 1.0:
						least = acos(room) - a0
						a1 = maxf(a1, a0 + least)
					a1 = maxf(a1, lerpf(a1, PI * 0.5 - room, soon))
				var turn := minf(a1, maxf(a0, LAP_MAX)) - a0 if sits else 0.0
				var from := _lap_turn[link + k]
				if absf(turn - from) > most:
					turn = maxf(from + (most if turn > from else -most), least)
					_cloth_busy = true
				_lap_turn[link + k] = turn
				qd += l * cos(a0 + turn)
				qo += l * sin(a0 + turn)
				var R := Basis(ax, turn) * B if turn > 1e-4 else B
				skeleton.set_bone_pose_rotation(bones[k], (inv * R).get_rotation_quaternion())
				inv = R.transposed()
	if not had.is_empty():
		_lap_eases = _links_ease(had, minf(most, LAP_TURN * dt), LAP_DRAW * dt / size)
		_cloth_busy = _cloth_busy or _lap_eases
	else:
		_lap_eases = false
	_links_at = _links_put()
	return sits or _cloth_busy


## where each link of the worn chains is put, from the one above it, one after the other
func _links_put() -> PackedVector3Array:
	var out := PackedVector3Array()
	for key in _cloth:
		if _cloth[key]["on"]:
			for ch: Dictionary in _cloth[key]["chains"]:
				for b: int in ch["bones"]:
					out.append(skeleton.get_bone_pose_position(b))
	return out


## how each link of the worn chains lies now: its turn in the figure's space, its place from the link above (where the last lap
## put it: the posture has since moved the first link of each with the joint it moves, hold_what_hangs, and eased on from there it
## went a little further off every step, metres in a second)
func _links() -> Array:
	var out := []
	var at := _links_at
	if at.is_empty():
		at = _links_put()
	for key in _cloth:
		if _cloth[key]["on"]:
			for ch: Dictionary in _cloth[key]["chains"]:
				for b: int in ch["bones"]:
					var i := out.size() / 2
					out.append(skeleton.get_bone_global_pose(b).basis.get_rotation_quaternion())
					out.append(at[i] if i < at.size() else skeleton.get_bone_pose_position(b))
	return out


## each link brought from there (`had`: _links) no further than `most` radians and `far` towards where it has just been put:
## cloth lies on a lap or hangs, and went from the one to the other in one step. True while one has further to go
func _links_ease(had: Array, most: float, far: float) -> bool:
	var on_way := false
	var i := 0
	for key in _cloth:
		if not _cloth[key]["on"]:
			continue
		for ch: Dictionary in _cloth[key]["chains"]:
			var to := skeleton.get_bone_global_pose(int(ch["parent"])).basis.get_rotation_quaternion()
			var by := to                                # the link above as it lies, where it is to lie
			for b: int in ch["bones"]:
				var q0 := skeleton.get_bone_pose_rotation(b)
				var p0 := skeleton.get_bone_pose_position(b)
				var from: Quaternion = had[i]
				var at: Vector3 = had[i + 1]
				i += 2
				to = (to * q0).normalized()
				var q := to
				var off := from.angle_to(to)
				if off > most:
					q = from.slerp(to, most / off)
					on_way = true
				if at.distance_to(p0) > far:
					skeleton.set_bone_pose_position(b, at.move_toward(p0, far))
					on_way = true
				if on_way:
					skeleton.set_bone_pose_rotation(b, (by.inverse() * q).normalized())
				by = q
	return on_way


# Fast C++ skeletal animation + distance-tiered garment/prop IK for ambient crowd NPCs.
func step_crowd_lod(dt: float, near_ik: bool = true) -> void:
	_talk_jaw(dt)          # shut again once the talk is over (a talking figure is stepped by _process)
	_bf_last = -1.0        # (no arm is kept off the body in this step: hold() went on from where it had kept one the last time something was put in a hand)
	if near_ik:
		_capes_sway(dt)
	else:
		_capes_off()
		_two_way = NAN                       # (no grip in this step: the next one with a grip begins afresh)
		_afresh = true
	_skirts_off()
	if _clip == "":
		return
	if not _shifted.is_empty():
		_unshift()
	skeleton.set_bone_pose_position(_hips, KChar._v(skel["joints"][_hips]["t"]))
	var ran := player.is_playing()
	_advance(0.0 if out_cold else _pace(dt))
	_pose_fade += dt * cadence
	# (the morph moves the hips the clip has set, in the step a clip ends too: a child stood a grown one's height for it)
	skeleton.set_bone_pose_position(_hips, _hips_clip())
	_at_end = not player.is_playing() and (ran or _at_end)
	# a hold turns the arms, in clips with no track for the hands (draw_water, the kk_*) too: the weapon went round in the
	# right one, by up to 75 degrees in one step
	var two: bool = near_ik and held["both"]
	if two:
		_unturn(dt)
	_let_go(dt)
	var rounds := _goes_round()
	if rounds or near_ik and _on_legs() and (_mix < 1.0 or _is_down() or _is_low()):
		_bears_itself(dt, rounds)
		if _down > 0.0:
			_toes_flat()                     # (on its way to the ground and up from it a foot points down at it)
	else:
		if not _on_legs():
			_sunk = 0.0
			_posture()
		elif _is_down():
			_legs_far()
		else:
			_posture_crowd(dt)
		_lie_down(dt)
	_sit(dt)
	_hang_head(dt)
	if _lie != null:
		_lie.bring_own(self, _let, false)
	_sit_own(false)
	_climb_on(dt)
	if near_ik:                          # (in the step a clip ends too: the hands left an axe by half a metre for it)
		if foot_ik or _fik_live:              # (off unless a host turns it on for a near figure)
			_foot_ik(dt)
		_grip(dt)
		if held["R"] != null or held["L"] != null:
			_two_hands(dt)
			_to_face()
			_stand_up()
		_hands_on(dt)                      # (nothing unless a host laid the hands on a load)
	if _rise != null:
		_rise.roll(self)
	_crowd_cloth(dt, near_ik)
	if near_ik:
		if not _hangs.is_empty():
			_hang(dt)
		if not _tassel_map.is_empty():
			_tassels(dt)
	if two:
		_leave_turns()
	_clip_over()


# whether its legs are the clip's: not one who lies, gets up, or has been sat down by its host (KCharLie, KCharRise and KCharSit see
# to those)
func _on_legs() -> bool:
	return _sits == null and _lie == null and _rise == null


# on a chair or on the ground, by its clip
func _is_down() -> bool:
	return _sat.x > 0.0 or _down > 0.0


# so low that a knee may be on the ground (_kneels)
const IS_LOW := 0.75                     # of the hips' height as it stands
func _is_low() -> bool:
	return skeleton.get_bone_pose_position(_hips).y < IS_LOW * (morph["t"][_hips] as Vector3).y


# the legs of one who sits, further off, and his arms if his hands lie on his legs: brought to the floor and to them once, and for as long as
# nothing changes turned by as much from where the clip has them
const HAND_BONES := ["LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand"]
var _legs_held := []                     # [the clip, the seat, [bone, how far it turns], ..]


func _legs_far() -> void:
	# (the clip is all there, and the hips have come down to the seat; it need not be what it goes back to: KratorSimCrowd._begin_clip)
	var still := _mix >= 1.0 and in_clip() >= 1.0 and player.has_animation(_clip) and player.get_animation(_clip).loop_mode != Animation.LOOP_NONE
	var as_before: bool = still and not _legs_held.is_empty() and _legs_held[0] == _clip and is_same(_legs_held[1], seat_h)
	var feet := [] if as_before else _feet()
	var laid := [] if as_before or _down <= 0.0 else _hands_laid()
	_sunk = 0.0
	_posture()
	if as_before:
		for k in range(2, _legs_held.size()):
			var b: int = _legs_held[k][0]
			skeleton.set_bone_pose_rotation(b, (skeleton.get_bone_pose_rotation(b) * (_legs_held[k][1] as Quaternion)).normalized())
		return
	var moved := SEAT_BONES if laid.is_empty() else SEAT_BONES + HAND_BONES
	var was := moved.map(func(b: String) -> Quaternion: return skeleton.get_bone_pose_rotation(skeleton.find_bone(b)))
	_hands_laid_back(laid)
	_feet_back(feet)
	_legs_held.clear()
	if still:
		_legs_held = [_clip, seat_h]
		for i in moved.size():
			var b := skeleton.find_bone(moved[i])
			_legs_held.append([b, (was[i] as Quaternion).inverse() * skeleton.get_bone_pose_rotation(b)])


# Welds coincident 0.25 mm vertices on procedural low-poly outfit meshes (`nv <= 10000`) to round off sharp 90° edges & facet seams
# without bleeding across opposite 180° faces of thin two-sided hems (`dot > -0.35`), skipping dense 100k+ Meshy sculpts.
static func _bevel_surface_normals(verts: PackedVector3Array, norms: PackedVector3Array, indices: Variant) -> PackedVector3Array:
	var nv := verts.size()
	if nv == 0 or nv > 10000 or norms.size() != nv:
		return norms
	var weights := PackedFloat32Array()
	weights.resize(nv)
	weights.fill(1e-5)
	if indices is PackedInt32Array and (indices as PackedInt32Array).size() >= 3:
		var ix: PackedInt32Array = indices
		var nt := ix.size() / 3
		for t in nt:
			var i0 := ix[t * 3]
			var i1 := ix[t * 3 + 1]
			var i2 := ix[t * 3 + 2]
			var w := (verts[i1] - verts[i0]).cross(verts[i2] - verts[i0]).length()
			weights[i0] += w
			weights[i1] += w
			weights[i2] += w
	else:
		var nt2 := nv / 3
		for t in nt2:
			var j0 := t * 3
			var w2 := (verts[j0 + 1] - verts[j0]).cross(verts[j0 + 2] - verts[j0]).length()
			weights[j0] += w2
			weights[j0 + 1] += w2
			weights[j0 + 2] += w2

	var buckets := {}
	for i in nv:
		var v := verts[i]
		var key := Vector3i(int(roundf(v.x * 4000.0)), int(roundf(v.y * 4000.0)), int(roundf(v.z * 4000.0)))
		if buckets.has(key):
			(buckets[key] as Array).append(i)
		else:
			buckets[key] = [i]

	var out := norms.duplicate()
	for key in buckets:
		var grp: Array = buckets[key]
		if grp.size() <= 1:
			continue
		for a_raw in grp:
			var a_idx: int = int(a_raw)
			var n0 := norms[a_idx]
			var acc := Vector3.ZERO
			for b_raw in grp:
				var b_idx: int = int(b_raw)
				var nb := norms[b_idx]
				var d := n0.dot(nb)
				if d > -0.35:
					var k_ang := smoothstep(-0.35, 0.55, d)
					acc += nb * (weights[b_idx] * k_ang)
			if acc.length_squared() > 1e-10:
				var n_bev := acc.normalized()
				out[a_idx] = n0.lerp(n_bev, 0.80).normalized()
	return out
