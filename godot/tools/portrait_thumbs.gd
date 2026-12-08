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
const KPortrait := preload("res://krator/kportrait.gd")
const W := 270
const H := 330
const SS := 2                                # drawn at twice the size, then brought down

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
	KPortrait.build_studio(stage)
	cam = Camera3D.new()
	cam.fov = 21.0
	cam.near = 0.1
	stage.add_child(cam)
	cam.make_current()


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
	KPortrait.dress(stage, p)
	frames = 0


## the figure turned to its angle and the frame set on its head: krator/kportrait.gd's, which the game's run-time
## portraits share
func _turn(p: Dictionary) -> void:
	KPortrait.turn(fig, p)


func _frame(p: Dictionary) -> void:
	KPortrait.frame(fig, cam, p)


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
