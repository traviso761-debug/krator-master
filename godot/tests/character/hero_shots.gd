extends SceneTree
## Close shots of hero presets, posed, from several sides: for before/after pictures of an outfit fix (the hero outfit
## audit, 2026-12-07). Each preset is spawned as the yard spawns a party member (PlayerAvatar.spawn_figure_from_preset),
## in the portrait studio's light (KPortrait.build_studio), its clip stepped at 30 Hz from a stop to --t seconds, then
## shot from each view: the whole figure, and a closer frame on the upper body. Not headless (it renders): run it under
## the GPU lock.
##   python tools/harness.py lock --lane rtx -- <godot> --path godot -s res://tests/character/hero_shots.gd -- \
##       --ids=pc_bus_wizard,pc_howl_trickster_runner --out=<dir> [--clip=idle] [--t=1.5] [--views=front,left,back,right]
## writes <dir>/<id>_<clip>_<view>_body.png and _upper.png

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KPortrait := preload("res://krator/kportrait.gd")
const VIEWS := {"front": 0.0, "left": 90.0, "back": 180.0, "right": -90.0, "front3q": 35.0, "back3q": 145.0}

var ids: Array = []
var out := ""
var clip := "idle"
var t_at := 1.5
var views: Array = ["front", "left", "back", "right"]
var stage: Node3D
var cam: Camera3D
var fig: KCharFigure = null
var queue: Array = []          # [[id, view, kind]]
var cur_id := ""
var wait := 0
var frame := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ids="):
			ids = Array(a.trim_prefix("--ids=").split(",", false))
		elif a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--clip="):
			clip = a.trim_prefix("--clip=")
		elif a.begins_with("--t="):
			t_at = float(a.trim_prefix("--t="))
		elif a.begins_with("--views="):
			views = Array(a.trim_prefix("--views=").split(",", false))
	if out == "":
		out = ProjectSettings.globalize_path("user://hero_shots")
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(900, 1200)
	stage = Node3D.new()
	root.add_child(stage)
	KPortrait.build_studio(stage)
	(stage.get_node("Backdrop") as Node3D).position = Vector3(0.0, 1.0, -2.5)
	(stage.get_node("Backdrop") as Node3D).scale = Vector3(3.0, 3.0, 1.0)
	cam = Camera3D.new()
	cam.fov = 30.0
	stage.add_child(cam)
	cam.current = true
	for id: String in ids:
		for v: String in views:
			for kind: String in ["body", "upper"]:
				queue.append([id, v, kind])


func _preset(id: String) -> Dictionary:
	for p_v: Variant in PlayerAvatar.make_default_presets():
		if str((p_v as Dictionary).get("id", "")) == id:
			return p_v
	return PlayerAvatar.get_preset_by_id(id)


func _pose(id: String) -> bool:
	if fig != null:
		stage.remove_child(fig)
		fig.free()
		fig = null
	var p := _preset(id)
	if p.is_empty():
		push_error("hero_shots: no preset %s" % id)
		return false
	fig = PlayerAvatar.spawn_figure_from_preset(p, false, true)
	if fig == null:
		return false
	fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	stage.add_child(fig)
	if clip != "" and fig.player != null and fig.player.has_animation(clip):
		fig.play(clip)
	var t := 0.0
	while t < t_at:
		fig._process(1.0 / 30.0)
		t += 1.0 / 30.0
	return true


func _aim(view: String, kind: String) -> void:
	var yaw := deg_to_rad(float(VIEWS.get(view, 0.0)))
	var dir := Vector3(sin(yaw), 0.0, cos(yaw))
	var head := fig.skeleton.find_bone("Head")
	var hp: Vector3 = fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(head).origin
	var top := hp.y + 0.30
	var bottom := 0.0 if kind == "body" else hp.y - 0.75
	var mid := Vector3(0.0, (top + bottom) * 0.5, 0.0)
	var dist := ((top - bottom) * 0.5) / tan(deg_to_rad(cam.fov * 0.5)) + 0.4
	cam.look_at_from_position(mid + dir * dist + Vector3(0.0, 0.05, 0.0), mid, Vector3.UP)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	if queue.is_empty():
		quit(0)
		return true
	var q: Array = queue[0]
	if str(q[0]) != cur_id:
		cur_id = str(q[0])
		if not _pose(cur_id):
			while not queue.is_empty() and str(queue[0][0]) == cur_id:
				queue.pop_front()
			return false
		wait = 0
	if wait == 0:
		fig._process(1.0 / 3000.0)          # the pose held; the cloth's state drawn
		_aim(str(q[1]), str(q[2]))
	wait += 1
	if wait < 4:
		return false
	var img := root.get_texture().get_image()
	var path := "%s/%s_%s_%s_%s.png" % [out, cur_id, clip, str(q[1]), str(q[2])]
	img.save_png(path)
	print("HERO_SHOT " + path)
	queue.pop_front()
	wait = 0
	return false
