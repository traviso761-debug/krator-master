extends SceneTree
## A clip on the Animation Lab's cast of six (core/charactermodels/src/92-animlab.js CAST: the man and the woman, each short
## and broad, neutral, tall and lanky, in the lab's plain clothes), side by side and in step, holding the props the clip's
## hold names; stills at fractions of the clip, for the eye (made clips: tools/xanadu_clips.py, tools/trade_clips.py).
## Windowed, on the GPU:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1800x640 --script res://tests/character/clip_cast_shots.gd
## CAST_CLIP: clip keys, comma separated; CAST_N: stills per clip (4, from 0 to just short of the clip's end);
## CAST_YAW: camera bearings in degrees, comma separated (25); CAST_OUT: the path stem (<stem>-<clip>-y<yaw>-<nn>.png);
## CAST_PICK: which of the six to stand, by index (0-2 the man short, neutral, tall; 3-5 the woman); CAST_DIST: the camera's
## distance (8.2 m).
## A net_haul clip gets the fishing boat's gunwale before each figure (xanadu_clips.py GUNWALE_Y, GUNWALE_Z).

const DIR := "res://data/characters"
const BUILD := {"short": {"height": -0.8, "weight": 0.6, "muscle": 0.6}, "neutral": {}, "tall": {"height": 0.75, "weight": -0.8, "muscle": -0.4}}
const OUTFIT := {
	"mpfb_male": {"hair": "short02", "torso": "elvs_crude_t-shirt_male", "legs": "cortu_cargo_pants", "feet": "toigo_ankle_boots_male",
		"skin": "#b98a66", "hair_color": "#3a2a1e", "eye_color": "#5a3a22"},
	"mpfb_female": {"hair": "braid01", "torso": "joepal_crude_t-shirt_female", "legs": "cortu_cargo_pants", "feet": "toigo_ankle_boots_female",
		"skin": "#c99a74", "hair_color": "#2c2019", "eye_color": "#4e6a80"}}
const GUNWALE_Y := 0.56
const GUNWALE_Z := 0.32

var figs: Array[KCharFigure] = []
var extras: Array[Node3D] = []
var cam: Camera3D
var clips: PackedStringArray = []
var yaws: Array[float] = []
var n := 4
var ci := 0
var k := 0
var yi := 0
var f := 0
var entries := {}
var dist := 8.2


func _initialize() -> void:
	clips = OS.get_environment("CAST_CLIP").split(",")
	if OS.get_environment("CAST_N") != "":
		n = int(OS.get_environment("CAST_N"))
	for y in (OS.get_environment("CAST_YAW") if OS.get_environment("CAST_YAW") != "" else "25").split(","):
		yaws.append(float(y))
	for e in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/clips.json"))["clips"]:
		entries[e["key"]] = e
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.56, 0.60, 0.66)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.72, 0.74)
	e.ambient_light_energy = 0.8
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46.0, 150.0, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40.0, 40.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.46, 0.42, 0.36)
	ground.material_override = gm
	root.add_child(ground)
	cam = Camera3D.new()
	cam.fov = 40.0
	root.add_child(cam)
	cam.make_current()
	var pick: Array = []
	for x in OS.get_environment("CAST_PICK").split(",", false):
		pick.append(int(x))
	if OS.get_environment("CAST_DIST") != "":
		dist = float(OS.get_environment("CAST_DIST"))
	var i := 0
	var placed := 0
	var count := 6 if pick.is_empty() else pick.size()
	for body in ["mpfb_male", "mpfb_female"]:
		for b in ["short", "neutral", "tall"]:
			i += 1
			if not pick.is_empty() and not pick.has(i - 1):
				continue
			var fig := KCharFigure.new()
			fig.load_body(DIR, body)
			fig.position = Vector3((float(placed) - float(count - 1) * 0.5) * 1.25, 0.0, 0.0)
			placed += 1
			root.add_child(fig)
			var o: Dictionary = OUTFIT[body]
			var rec := KChar.blank(fig.kit)
			rec["hair"] = o["hair"]
			for sl in ["torso", "legs", "feet"]:
				rec["armour"][sl] = o[sl]
			for kk in ["skin", "hair_color", "eye_color"]:
				rec[kk] = o[kk]
			rec["morph"] = (BUILD[b] as Dictionary).duplicate()
			fig.apply(rec)
			figs.append(fig)
	_start(clips[0])


func _start(clip: String) -> void:
	for x in extras:
		x.queue_free()
	extras.clear()
	var ent: Dictionary = entries.get(clip, {})
	var want := {}
	var hold: Dictionary = ent.get("hold", {})
	for side in hold:
		want[side] = (hold[side] as Array)[0]
	want["both"] = ent.has("two_hands")
	for fig in figs:
		fig.hold(want)
		fig.play(clip)
		if clip == "net_haul":
			var g := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(1.0, GUNWALE_Y, 0.06)
			g.mesh = bm
			var mm := StandardMaterial3D.new()
			mm.albedo_color = Color(0.42, 0.30, 0.20)
			g.material_override = mm
			g.position = fig.position + Vector3(0.0, GUNWALE_Y * 0.5, GUNWALE_Z + 0.03)
			root.add_child(g)
			extras.append(g)


func _process(_dt: float) -> bool:
	f += 1
	if f < 6:
		return false
	var clip := clips[ci]
	var step := (f - 6) % 6
	if step == 0:
		for fig in figs:
			var pl: AnimationPlayer = fig.get("player")
			if not pl.has_animation(clip):
				print("FAIL  no clip ", clip)
				quit(1)
				return true
			var ln := pl.get_animation(clip).length
			pl.play(clip)
			pl.seek(ln * float(k) / float(maxi(1, n)), true)
			pl.pause()
		var a := deg_to_rad(yaws[yi])
		var c := Vector3(0.0, 0.9, 0.0)
		cam.look_at_from_position(c + Vector3(sin(a) * dist, 0.35, cos(a) * dist), c)
	if step == 5:
		var stem := OS.get_environment("CAST_OUT")
		root.get_texture().get_image().save_png("%s-%s-y%d-%02d.png" % [stem, clip, int(yaws[yi]), k])
		yi += 1
		if yi >= yaws.size():
			yi = 0
			k += 1
		if k >= n:
			k = 0
			ci += 1
			if ci >= clips.size():
				quit(0)
				return false
			_start(clips[ci])
	return false
