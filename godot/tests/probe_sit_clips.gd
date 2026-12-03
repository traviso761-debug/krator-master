extends SceneTree
## probe (not a test): the seated clips a figure has, and where each puts the hips and feet over the figure's origin

const PlayerAvatar := preload("res://krator/player_avatar.gd")

var fig: KCharFigure
var clips: Array = []
var i := -1
var frames := 0


func _initialize() -> void:
	fig = PlayerAvatar.spawn_figure_from_preset({"name": "Probe", "culture": "jimjam", "gender": "male"}, false, false)
	var root := Node3D.new()
	get_root().add_child(root)
	root.add_child(fig)
	for a: String in ["sit", "sit_drink", "sit_down", "stand_up", "ual_sit", "ual_sit_down", "ual_sit_up", "ual_sit_talk", "sit_answer", "sit_f", "ual_consume", "voth_eat_tamale_flatbread", "sit_crosslegged", "sit_floor", "monk_chant_seated", "clap_sit"]:
		if fig.player.has_animation(a):
			clips.append(a)


func _process(_dt: float) -> bool:
	frames += 1
	if frames < 3:
		return false
	if i >= 0:
		_read(clips[i])
	i += 1
	if i >= clips.size():
		return true
	fig.play(clips[i])
	fig._process(fig.player.get_animation(clips[i]).length * 0.4)
	return false


func _read(clip: String) -> void:
	var sk := fig.skeleton
	var out := []
	for b: String in ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "Head", "LeftHand", "RightHand"]:
		var bi := sk.find_bone(b)
		var p := sk.global_transform * sk.get_bone_global_pose(bi).origin
		out.append("%s(%.2f,%.2f,%.2f)" % [b, p.x, p.y, p.z])
	print("%s len %.2f loop %s: %s" % [clip, fig.player.get_animation(clip).length, str(fig.player.get_animation(clip).loop_mode), " ".join(out)])
