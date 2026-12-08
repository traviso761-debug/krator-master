extends Node
## A character's portrait made at run time (the owner, 2026-12-04: a new character, or one recruited, gets a thumbnail
## portrait): head and shoulders, framed as tools/portrait_thumbs.gd frames the built-in characters' (the framing is
## here, and that tool calls it), drawn in a studio of its own (a SubViewport with its own world, off screen) and saved
## as the preset's user thumbnail (PlayerAvatar.save_preset_thumbnail_image), so every portrait button reads it.
##   KPortrait.ensure(host, preset, done)  -> true when a portrait is being made (none on disk yet); done(id, texture)
##   KPortrait.has_portrait(preset)        -> true when a drawn portrait exists for it (built-in or the user's)
##   request(preset, done)                 -> on a studio already in the tree: one more in its queue
## Headless (no renderer) nothing is drawn: ensure() returns false and the silhouette card stays.

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const W := 270
const H := 330
const SS := 2                                # drawn at twice the size, then brought down
const YAWS := [-34.0, -24.0, -13.0, 13.0, 24.0, 34.0]       # degrees the FACE is turned from the viewer
const LIFTS := [-0.05, 0.0, 0.04, 0.09]                     # metres the viewer's eye is above the face

var vp: SubViewport = null
var stage: Node3D = null
var cam: Camera3D = null
var fig: KCharFigure = null
var queue: Array = []                        # [{preset, done}]
var frames := -1
var made: Array = []                         # ids drawn (a test reads it)


static func _clean(id: String) -> String:
	return id.replace("/", "_").replace("\\", "_").replace(":", "_")


static func has_portrait(preset: Dictionary) -> bool:
	var id := _clean(str(preset.get("id", "")))
	if id == "":
		return false
	return FileAccess.file_exists(ProjectSettings.globalize_path("%s/%s.png" % [PlayerAvatar.USER_THUMB_DIR, id])) \
		or FileAccess.file_exists(ProjectSettings.globalize_path("%s/%s.png" % [PlayerAvatar.RES_THUMB_DIR, id]))


static func can_draw() -> bool:
	return DisplayServer.get_name() != "headless"


## the studio under `host` (one per tree, made on first use), asked for `preset`'s portrait if it has none drawn
static func ensure(host: Node, preset: Dictionary, done: Callable = Callable()) -> bool:
	if str(preset.get("id", "")) == "" or has_portrait(preset) or not can_draw() or host == null or not host.is_inside_tree():
		return false
	var tree_root := host.get_tree().root
	var studio: Node = tree_root.get_node_or_null("KPortraitStudio")
	if studio == null:
		studio = (load("res://krator/kportrait.gd") as GDScript).new()
		studio.name = "KPortraitStudio"
		tree_root.add_child.call_deferred(studio)
	studio.call("request", preset, done)
	return true


func request(preset: Dictionary, done: Callable = Callable()) -> void:
	for q_v: Variant in queue:
		if str(((q_v as Dictionary)["preset"] as Dictionary).get("id", "")) == str(preset.get("id", "")):
			return
	queue.append({"preset": preset.duplicate(true), "done": done})


func _ready() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(W * SS, H * SS)
	vp.own_world_3d = true
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	stage = Node3D.new()
	vp.add_child(stage)
	build_studio(stage)
	cam = Camera3D.new()
	cam.fov = 21.0
	cam.near = 0.1
	stage.add_child(cam)
	cam.current = true


## the studio's light and its dark wall (the tool's and this one's)
static func build_studio(at: Node3D) -> void:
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
	at.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28.0, 34.0, 0.0)
	key.light_color = Color(1.0, 0.95, 0.88)
	key.light_energy = 1.7
	key.shadow_enabled = true
	at.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-14.0, -150.0, 0.0)
	rim.light_color = Color(0.70, 0.84, 1.0)
	rim.light_energy = 0.9
	at.add_child(rim)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.1, 1.5, 1.9)
	fill.light_color = Color(1.0, 0.90, 0.80)
	fill.light_energy = 0.45
	fill.omni_range = 6.0
	at.add_child(fill)
	# a soft pool of light on the wall behind, so a dark head still has an edge
	var back := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(4.0, 4.0)
	back.mesh = qm
	back.position = Vector3(0.0, 1.5, -1.1)
	back.name = "Backdrop"
	rim.name = "Rim"
	var bsh := Shader.new()
	bsh.code = "shader_type spatial;\nrender_mode unshaded;\nuniform vec3 glow = vec3(0.060, 0.062, 0.075);\nvoid fragment() {\n\tfloat d = distance(UV, vec2(0.5, 0.47));\n\tALBEDO = mix(glow, vec3(0.010, 0.010, 0.013), smoothstep(0.0, 0.34, d));\n}\n"
	var bm := ShaderMaterial.new()
	bm.shader = bsh
	back.material_override = bm
	at.add_child(back)


## the studio dressed for `p`: a preset may name its own light (its "portrait" light: a colour for the rim light and the
## glow on the wall behind; the twins Kira and Kiri, the Sun-Dyad and the Moon-Dyad, have gold and silver-blue), else
## the studio's own
static func dress(at: Node3D, p: Dictionary) -> void:
	var own := str(_hint(p, "light", "")) != ""
	var tint := Color(str(_hint(p, "light", ""))) if own else Color(0.70, 0.84, 1.0)
	var rim := at.get_node_or_null("Rim") as DirectionalLight3D
	if rim != null:
		rim.light_color = tint
		rim.light_energy = 1.25 if own else 0.9
	var back := at.get_node_or_null("Backdrop") as MeshInstance3D
	if back != null and back.material_override is ShaderMaterial:
		var g := Vector3(0.060, 0.062, 0.075)
		if own:
			g = Vector3(tint.r, tint.g, tint.b) * 0.16
		(back.material_override as ShaderMaterial).set_shader_parameter("glow", g)


## one of a preset's own portrait settings (its "portrait" dictionary: sanitize_preset keeps it), else `d`
static func _hint(p: Dictionary, key: String, d: Variant) -> Variant:
	var h: Variant = p.get("portrait", {})
	return (h as Dictionary)[key] if h is Dictionary and (h as Dictionary).has(key) else d


static func pick(id: String, n: int, salt: int) -> int:
	# an integer hash of the id: the same character always gets the same angle
	var h := 2166136261 + salt * 16777619
	for i in range(id.length()):
		h = ((h ^ id.unicode_at(i)) * 16777619) & 0xFFFFFFFF
	return int((h >> 7) % n)


## the top of what is on the head (hair, a hat, a helm), no more than `cap` above the head's joint
static func crown(f: KCharFigure, head_y: float, cap: float, bare: float) -> float:
	var top := bare
	var stack: Array = [f]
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


## the way the face points, in the world: from the middle of the skull to the mouth (measured on the face itself: the
## head joint's own forward is turned some twenty-five degrees from it on one of the bodies)
static func face_dir(f: KCharFigure) -> Vector3:
	var skull: Array = f._face_point("head")
	var mouth: Array = f._face_point("mouth")
	if skull.is_empty() or mouth.is_empty():
		return (f.skeleton.global_transform.basis * f.face_forward()).normalized()
	var d: Vector3 = f.skeleton.global_transform.basis * ((mouth[0] as Vector3) - (skull[0] as Vector3))
	d.y = 0.0
	return d.normalized() if d.length() > 1e-4 else Vector3(0, 0, 1)


## the figure turned so its FACE is at its angle to the viewer, as the pose has it now
## (a preset may name its own: its "portrait" yaw in degrees, as the twins do, turned to show each one's own armoured
## shoulder; else the angle is picked from its id)
static func turn(f: KCharFigure, p: Dictionary) -> void:
	var deg: float = float(_hint(p, "yaw", YAWS[pick(str(p.get("id", "")), YAWS.size(), 1)]))
	var want := deg_to_rad(deg)
	var face := face_dir(f)
	f.rotation.y += wrapf(want - atan2(face.x, face.z), -PI, PI)


## aim `c` at the head where it now is: from the crown, or what is worn on it within reason, to the chest
static func frame(f: KCharFigure, c: Camera3D, p: Dictionary) -> void:
	var id := str(p.get("id", ""))
	var head := f.skeleton.find_bone("Head")
	var hp: Vector3 = f.skeleton.global_transform * f.skeleton.get_bone_global_pose(head).origin
	var sc := f.size if f.size > 0.1 else 1.0
	var skull: Array = f._face_point("head")
	var bare := hp.y + 0.19 * sc
	if skull.size() >= 2 and float(skull[1]) > 0.0:
		bare = (f.skeleton.global_transform * (skull[0] as Vector3)).y + float(skull[1]) * sc
	var top := maxf(bare, crown(f, hp.y, 0.30 * sc, bare)) + 0.012 * sc
	# the chest, under the shoulders (its "portrait" chest: metres under the head's joint, for one whose look is on her
	# shoulders and arms rather than her face)
	var bottom := hp.y - float(_hint(p, "chest", 0.27)) * sc
	var span := top - bottom
	var face := face_dir(f)
	var mid := Vector3(hp.x + face.x * 0.05 * sc, (top + bottom) * 0.5, hp.z)
	var dist := (span * 0.5) / tan(deg_to_rad(c.fov * 0.5))
	var lift: float = float(_hint(p, "lift", LIFTS[pick(id, LIFTS.size(), 2)])) * sc
	c.look_at_from_position(mid + Vector3(0.0, lift, dist), mid, Vector3.UP)


func _spawn(p: Dictionary) -> bool:
	if fig != null and is_instance_valid(fig):
		stage.remove_child(fig)
		fig.free()
	fig = PlayerAvatar.spawn_figure_from_preset(p, false, false)
	if fig == null:
		return false
	fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	stage.add_child(fig)
	if fig.player != null and fig.player.has_animation("idle"):
		fig.play("idle")
	for i in range(6):
		fig._process(1.0 / 30.0)
	turn(fig, p)
	frame(fig, cam, p)
	dress(stage, p)
	return true


func _process(_dt: float) -> void:
	if queue.is_empty():
		return
	var q: Dictionary = queue[0]
	var p: Dictionary = q["preset"]
	if frames < 0:
		if not _spawn(p):
			queue.pop_front()
			return
		frames = 0
		return
	# the idle plays for a moment (the cloth hangs, the pose settles); then the pose is all but held, turned and framed
	fig._process(1.0 / 30.0 if frames < 22 else 1.0 / 2000.0)
	frames += 1
	if frames == 23 or frames == 26:
		turn(fig, p)
		frame(fig, cam, p)
	if frames < 31:
		return
	var img := vp.get_texture().get_image()
	img.resize(W, H, Image.INTERPOLATE_LANCZOS)
	var id := str(p.get("id", ""))
	PlayerAvatar.save_preset_thumbnail_image(id, img)
	made.append(id)
	frames = -1
	queue.pop_front()
	if fig != null and is_instance_valid(fig):
		stage.remove_child(fig)
		fig.queue_free()
		fig = null
	var done: Callable = q["done"]
	if done.is_valid():
		done.call(id, PlayerAvatar.get_preset_thumbnail_texture(p))
