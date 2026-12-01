extends SceneTree
## The characters' portraits: head and shoulders, so a face can be read at the size of a thumbnail, each from an angle
## of its own (a three-quarter view from one side or the other, a little above or below), as a squad's portraits are.
## Windowed, on the GPU lane (from the repo root):
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tools/portrait_thumbs.gd
##   ... -- --only=pc_kira,pc_kiri      just these      --sheet=<png>   also one sheet of them all, to look over
## Writes res://data/characters/preset_thumbs/<id>.png (270 x 330) for every built-in character, and the same picture
## into the user's own thumbnail folder for every character saved there (a saved picture wins over the built-in one, so
## an old full-figure one would hide the new). The figure stands in its idle pose with its hands empty, turned so its
## face is at its angle; the frame runs from the crown (or what is worn on it, within reason) to the chest.

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const W := 270
const H := 330
const SS := 2                                # drawn at twice the size, then brought down
const YAWS := [-34.0, -24.0, -13.0, 13.0, 24.0, 34.0]       # degrees the FACE is turned from the viewer
const LIFTS := [-0.05, 0.0, 0.04, 0.09]                     # metres the viewer's eye is above the face

var stage: Node3D
var cam: Camera3D
var list: Array = []
var only: PackedStringArray = PackedStringArray()
var sheet_path := ""
var sheet: Array = []
var at := -1
var fig: KCharFigure = null
var frames := 0
var builtin: Dictionary = {}


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := raw.strip_edges()
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",", false)
		elif a.begins_with("--sheet="):
			sheet_path = a.trim_prefix("--sheet=").trim_prefix("\"").trim_suffix("\"")
	DisplayServer.window_set_size(Vector2i(W * SS, H * SS))
	root.size = Vector2i(W * SS, H * SS)
	var seen := {}
	for p_v: Variant in PlayerAvatar.make_default_presets():
		builtin[str((p_v as Dictionary).get("id", ""))] = true
		seen[str((p_v as Dictionary).get("id", ""))] = true
		list.append(p_v)
	for p_v2: Variant in PlayerAvatar.get_presets():
		if not seen.has(str((p_v2 as Dictionary).get("id", ""))):
			seen[str((p_v2 as Dictionary).get("id", ""))] = true
			list.append(p_v2)
	if not only.is_empty():
		list = list.filter(func(p: Variant) -> bool: return only.has(str((p as Dictionary).get("id", ""))))
	stage = Node3D.new()
	root.add_child(stage)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.085, 0.082, 0.090)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.64, 0.72)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_agx_contrast = 1.10
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	stage.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28.0, 34.0, 0.0)
	key.light_color = Color(1.0, 0.95, 0.88)
	key.light_energy = 1.7
	key.shadow_enabled = true
	stage.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-14.0, -150.0, 0.0)
	rim.light_color = Color(0.70, 0.84, 1.0)
	rim.light_energy = 0.9
	stage.add_child(rim)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.1, 1.5, 1.9)
	fill.light_color = Color(1.0, 0.90, 0.80)
	fill.light_energy = 0.45
	fill.omni_range = 6.0
	stage.add_child(fill)
	# a soft pool of light on the wall behind, so a dark head still has an edge
	var back := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(4.0, 4.0)
	back.mesh = qm
	back.position = Vector3(0.0, 1.5, -1.1)
	var bsh := Shader.new()
	bsh.code = "shader_type spatial;\nrender_mode unshaded;\nvoid fragment() {\n\tfloat d = distance(UV, vec2(0.5, 0.47));\n\tALBEDO = mix(vec3(0.060, 0.062, 0.075), vec3(0.010, 0.010, 0.013), smoothstep(0.0, 0.34, d));\n}\n"
	var bm := ShaderMaterial.new()
	bm.shader = bsh
	back.material_override = bm
	stage.add_child(back)
	cam = Camera3D.new()
	cam.fov = 21.0
	cam.near = 0.1
	stage.add_child(cam)
	cam.make_current()


static func _pick(id: String, n: int, salt: int) -> int:
	# an integer hash of the id: the same character always gets the same angle
	var h := 2166136261 + salt * 16777619
	for i in range(id.length()):
		h = ((h ^ id.unicode_at(i)) * 16777619) & 0xFFFFFFFF
	return int((h >> 7) % n)


## the top of what is on the head (hair, a hat, a helm), no more than `cap` above the head's joint
func _crown(head_y: float, cap: float, bare: float) -> float:
	var top := bare
	var stack: Array = [fig]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if String(n.name).begins_with("Hold_") or String(n.name).begins_with("Prop_"):
			continue
		if n is MeshInstance3D and (n as MeshInstance3D).visible and (n as MeshInstance3D).mesh != null:
			var mi := n as MeshInstance3D
			var bb := mi.global_transform * mi.mesh.get_aabb()
			# only what sits on the head: a mesh whose box does not come down to the neck is not counted from its top
			if bb.position.y > head_y - 0.05 and bb.end.y > top:
				top = bb.end.y
		for c in n.get_children():
			stack.append(c)
	return minf(top, head_y + cap)


func _spawn(p: Dictionary) -> void:
	if fig != null and is_instance_valid(fig):
		stage.remove_child(fig)
		fig.free()
	fig = PlayerAvatar.spawn_figure_from_preset(p, false, false)
	if fig == null:
		return
	fig.set_process(false)
	stage.add_child(fig)
	if fig.player.has_animation("idle"):
		fig.play("idle")
	for i in range(6):
		fig._process(1.0 / 30.0)
	_turn(p)
	_frame(p)
	frames = 0


## the figure turned so its FACE is at its angle to the viewer, as the pose has it now (an idle may stand the body any
## way round, and turn the head as it plays)
func _turn(p: Dictionary) -> void:
	var want := deg_to_rad(float(YAWS[_pick(str(p.get("id", "")), YAWS.size(), 1)]))
	var face := _face_dir()
	fig.rotation.y += wrapf(want - atan2(face.x, face.z), -PI, PI)


## the way the face points, in the world: from the middle of the skull to the eyes and the mouth (measured on the face
## itself: the head joint's own forward is turned some twenty degrees from it on one of the bodies)
func _face_dir() -> Vector3:
	var skull: Array = fig._face_point("head")
	var eyes: Array = fig._face_point("eyes")
	var mouth: Array = fig._face_point("mouth")
	if skull.is_empty() or eyes.is_empty() or mouth.is_empty():
		return (fig.skeleton.global_transform.basis * fig.face_forward()).normalized()
	var d: Vector3 = fig.skeleton.global_transform.basis * (((eyes[0] as Vector3) + (mouth[0] as Vector3)) * 0.5 - (skull[0] as Vector3))
	d.y = 0.0
	return d.normalized() if d.length() > 1e-4 else Vector3(0, 0, 1)


## aim the frame at the head where it now is: from the crown, or what is worn on it within reason, to the chest
func _frame(p: Dictionary) -> void:
	var id := str(p.get("id", ""))
	var face: Vector3 = Vector3.ZERO
	var head := fig.skeleton.find_bone("Head")
	var hp: Vector3 = fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(head).origin
	var sc := fig.size if fig.size > 0.1 else 1.0
	# the top of the frame: just over the skull itself when the head is bare or its cover sits close (so no empty
	# wall is left over a head), over what is worn when that stands taller, within reason
	var skull: Array = fig._face_point("head")
	var bare := hp.y + 0.19 * sc
	if skull.size() >= 2 and float(skull[1]) > 0.0:
		bare = (fig.skeleton.global_transform * (skull[0] as Vector3)).y + float(skull[1]) * sc
	var top := maxf(bare, _crown(hp.y, 0.30 * sc, bare)) + 0.012 * sc
	var bottom := hp.y - 0.27 * sc                 # the chest, under the shoulders
	var span := top - bottom
	# the face is ahead of the head's joint: the frame's middle goes a little that way
	face = _face_dir()
	var mid := Vector3(hp.x + face.x * 0.05 * sc, (top + bottom) * 0.5, hp.z)
	var dist := (span * 0.5) / tan(deg_to_rad(cam.fov * 0.5))
	var lift := float(LIFTS[_pick(id, LIFTS.size(), 2)]) * sc
	cam.look_at_from_position(mid + Vector3(0.0, lift, dist), mid, Vector3.UP)


func _process(_dt: float) -> bool:
	if at >= 0 and fig != null:
		# the idle plays for a moment (the cloth hangs, the pose settles); then the pose is all but held, the figure
		# is turned to its angle by where the face points at that moment, the frame is set on the head, and it is drawn
		fig._process(1.0 / 30.0 if frames < 22 else 1.0 / 2000.0)
		frames += 1
		if frames == 23 or frames == 26:
			_turn(list[at] as Dictionary)
			_frame(list[at] as Dictionary)
		if frames < 31:
			return false
		var img := root.get_texture().get_image()
		img.resize(W, H, Image.INTERPOLATE_LANCZOS)
		var p: Dictionary = list[at]
		var id := str(p.get("id", "")).replace("/", "_").replace("\\", "_").replace(":", "_")
		if builtin.has(str(p.get("id", ""))):
			img.save_png(ProjectSettings.globalize_path("%s/%s.png" % [PlayerAvatar.RES_THUMB_DIR, id]))
		var user_png := ProjectSettings.globalize_path("%s/%s.png" % [PlayerAvatar.USER_THUMB_DIR, id])
		if FileAccess.file_exists(user_png) or not builtin.has(str(p.get("id", ""))):
			DirAccess.make_dir_recursive_absolute(user_png.get_base_dir())
			img.save_png(user_png)
		sheet.append(img)
		print("portrait %s  (%s)" % [id, str(p.get("name", ""))])
	at += 1
	if at >= list.size():
		if sheet_path != "" and not sheet.is_empty():
			var cols := mini(8, sheet.size())
			var rows := int(ceil(float(sheet.size()) / float(cols)))
			var big := Image.create(cols * W, rows * H, false, (sheet[0] as Image).get_format())
			for i in range(sheet.size()):
				big.blit_rect(sheet[i] as Image, Rect2i(0, 0, W, H), Vector2i((i % cols) * W, (i / cols) * H))
			big.save_png(sheet_path)
		print("portrait_thumbs: %d written" % sheet.size())
		quit(0)
		return true
	_spawn(list[at] as Dictionary)
	return false
