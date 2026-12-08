extends SceneTree
## Shots of the Rift war's tack and carts (godot/tools/build_rift_war_fauna_tack.py, build_rift_war_carts.py):
## the cataphract horse in its walk at three frames, the riding set, the head, the draught hexapod, the limber and
## the war sledge, each drawn through KratorCaravanSpawner (trailers with their colliders converted, the two presets
## posed on a track as the corridors pose them).
##   godot --path godot --rendering-driver opengl3 -s res://tests/rift_war_fauna_shots.gd -- --out=<dir> [--only=<name>[,<name>...]]

const Spawner := preload("res://krator/caravan_spawner.gd")

# [name, kind, key, slots, clip, t, cam pos, cam target]
const SHOTS := [
	["cataphract_walk_a", "fauna", "horse", ["Slot_Tack_XanaduCataphract"], "walk", 0.0, Vector3(4.2, 1.7, 0.6), Vector3(0, 1.15, 0.1)],
	["cataphract_walk_b", "fauna", "horse", ["Slot_Tack_XanaduCataphract"], "walk", 0.37, Vector3(4.2, 1.7, 0.6), Vector3(0, 1.15, 0.1)],
	["cataphract_walk_c", "fauna", "horse", ["Slot_Tack_XanaduCataphract"], "walk", 0.73, Vector3(4.2, 1.7, 0.6), Vector3(0, 1.15, 0.1)],
	["cataphract_threequarter", "fauna", "horse", ["Slot_Tack_XanaduCataphract"], "trot", 0.25, Vector3(2.8, 2.2, 3.4), Vector3(0, 1.2, 0.2)],
	["cataphract_rear", "fauna", "horse", ["Slot_Tack_XanaduCataphract"], "walk", 0.5, Vector3(-2.2, 2.0, -3.2), Vector3(0, 1.1, -0.3)],
	["cataphract_head", "fauna", "horse", ["Slot_Tack_XanaduCataphract"], "idle", 0.0, Vector3(1.3, 2.1, 2.3), Vector3(0, 1.7, 1.0)],
	["riding_side", "fauna", "horse", ["Slot_Tack_XanaduRiding"], "walk", 0.2, Vector3(-4.0, 1.7, 0.4), Vector3(0, 1.15, 0.1)],
	["riding_threequarter", "fauna", "horse", ["Slot_Tack_XanaduRiding"], "idle", 0.0, Vector3(2.6, 2.4, 2.8), Vector3(0, 1.35, 0.2)],
	["hexapod_draught", "fauna", "rift-pack-hexapod", ["Slot_Tack_LizWarSledgeDraught"], "walk", 0.3, Vector3(3.4, 2.4, 2.6), Vector3(0, 0.9, -0.3)],
	["hexapod_draught_rear", "fauna", "rift-pack-hexapod", ["Slot_Tack_LizWarSledgeDraught"], "walk", 0.6, Vector3(-2.6, 2.2, -3.6), Vector3(0, 0.9, -0.8)],
	["limber_pole", "cart", "xw_gun_limber", ["Slot_Draught_Pole"], "", 0.0, Vector3(3.8, 2.4, 4.2), Vector3(0, 0.7, 0.9)],
	["limber_rear", "cart", "xw_gun_limber", ["Slot_Draught_Shafts"], "", 0.0, Vector3(-2.6, 1.9, -3.2), Vector3(0, 0.7, 0.4)],
	["sledge", "cart", "lzw_war_sledge", [], "", 0.0, Vector3(3.6, 2.6, 3.6), Vector3(0, 0.6, 0.0)],
	["sledge_team", "rig", "lizardmen_war_sledge", [], "walk", 0.3, Vector3(6.5, 3.6, 7.0), Vector3(0, 0.8, 4.2)],
	# the preset: the spawner hitches the pair on the pole (caravan_spawner.gd _hitch_pair)
	["limber_horse", "rig", "xanadu_gun_limber", [], "walk", 0.3, Vector3(6.0, 3.0, 8.0), Vector3(0, 1.0, 5.0)],
	["limber_pair", "pair", "", [], "walk", 0.3, Vector3(6.0, 3.2, 5.5), Vector3(0, 1.0, 1.4)],
]

var _out := "user://shots"
var _i := 0
var _frames := 0
var _holder: Node3D
var _cam: Camera3D
var _sp: Node3D
var _rig: Dictionary = {}
var _only := ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	DirAccess.make_dir_recursive_absolute(_out)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = ProceduralSkyMaterial.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.85, 0.75, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.45, 0.42, 0.36)
	ground.material_override = gm
	root.add_child(ground)
	_cam = Camera3D.new()
	_cam.fov = 45.0
	root.add_child(_cam)
	_sp = Spawner.make()
	root.add_child(_sp)
	_skip()
	_show()


func _skip() -> void:
	while _only != "" and _i < SHOTS.size() and not (str(SHOTS[_i][0]) in _only.split(",")):
		_i += 1


func _beast(key: String, slots: Array, clip: String, t: float) -> Node3D:
	var b: Dictionary = _sp.spawn_fauna(key, slots)
	var r := b["root"] as Node3D
	var ap := b["anim_player"] as AnimationPlayer
	if ap != null and clip != "" and ap.has_animation(clip):
		ap.play(clip)
		ap.seek(t, true)
	return r


func _cart(key: String, slots: Array) -> Node3D:
	var t: Dictionary = _sp.spawn_trailer(key, slots)
	return t["root"] as Node3D


func _show() -> void:
	if _holder != null:
		_holder.queue_free()
	if not _rig.is_empty():
		(_rig["container"] as Node).queue_free()
		_sp.active_rigs.erase(_rig)
		_rig = {}
	_holder = Node3D.new()
	root.add_child(_holder)
	var it: Array = SHOTS[_i]
	var kind := str(it[1])
	if kind == "fauna":
		_holder.add_child(_beast(str(it[2]), it[3], str(it[4]), float(it[5])))
	elif kind == "cart":
		_holder.add_child(_cart(str(it[2]), it[3]))
	elif kind == "rig":
		_rig = _sp.spawn_hitched_rig(str(it[2]))
		_rig_step()
	elif kind == "pair":
		var lim := _cart("xw_gun_limber", ["Slot_Draught_Pole"])
		_holder.add_child(lim)
		for side: String in ["L", "R"]:
			var h := _beast("horse", ["Slot_Tack_XanaduRiding"], "walk", float(it[5]) + (0.0 if side == "L" else 0.12))
			_holder.add_child(h)
			var sock := lim.find_child("Socket_DraughtPair_" + side, true, false) as Node3D
			h.position = sock.global_position
	_cam.look_at_from_position(it[6] as Vector3, it[7] as Vector3)
	_frames = 0


## the rig walks a straight track north; a few steps seat the trailer behind its beast
func _rig_step() -> void:
	var track := PackedVector3Array([Vector3(0, 0, -20), Vector3(0, 0, 30)])
	_sp.pose_along_polyline(_rig, track, 25.0 + _frames * 0.02, 1.4, 1.0 / 60.0)


func _process(_dt: float) -> bool:
	_frames += 1
	if not _rig.is_empty():
		_rig_step()
	if _frames == 20:
		var img := root.get_viewport().get_texture().get_image()
		img.save_png("%s/%s.png" % [_out, str(SHOTS[_i][0])])
		print("shot ", SHOTS[_i][0])
		_i += 1
		_skip()
		if _i >= SHOTS.size():
			return true
		_show()
	return false
