# GPU shots of the Xanadu fishing boat (godot/krator/xa_fishing_boat.gd) on core/water's open surface (the ferry shots' lake:
# tests/water/golden.json's pond at level 0), under a sun and sky with AgX. The craft is attached as RideCars does it
# (attach_watercraft_hull on an AnimatableBody3D), its pivots posed by RideCars._step_watercraft_hull. Its crew are Xanadu
# strangers (KCharFigure, the "xanadu" people in the boatmen's dress: B.crew_people) when the character pieces are present: the helmsman at the steering oar's
# tiller, one standing amidships, three on the thwarts (XaLongtailFerry.sit_on on SPEC["bench_seats"]).
# Never run headless (godot/CLAUDE.md 1): on a GPU lane,
#   $env:KRATOR_GL="gpu"; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900 --script res://tests/xa_fishing_boat_shots.gd
# Writes shots/fishing-boat/*.png (git-ignored) at the repo root.
extends SceneTree

const RideCarsScript := preload("res://krator/ride_cars.gd")
const F := preload("res://krator/xa_longtail_ferry.gd")
const B := preload("res://krator/xa_fishing_boat.gd")
const KEY := "xanadu_fishing_boat"
const DIR := "res://data/characters"

var cam: Camera3D
var boat: AnimatableBody3D
var hull: Node3D
var out_dir := ""
var t := 0.0

## [file, camera position, look at, under way]
const SHOTS := [
	["1-starboard", Vector3(11.0, 3.0, 0.8), Vector3(0.0, 2.1, 0.5), true],
	["2-bow-three-quarter", Vector3(6.2, 2.6, 9.0), Vector3(0.0, 1.5, 1.8), true],
	["3-port-the-sail", Vector3(-11.5, 3.4, 1.4), Vector3(0.0, 2.4, 0.4), true],
	["4-deck-from-the-stern", Vector3(0.45, 2.05, -4.7), Vector3(0.0, 0.8, 2.2), false],
	["5-the-net", Vector3(1.9, 2.1, 0.6), Vector3(0.0, 0.35, 2.3), false],
	["6-the-lamp-and-post", Vector3(1.7, 1.85, 6.1), Vector3(0.1, 1.45, 4.25), false],
	["7-awning-and-baskets", Vector3(-1.5, 1.55, -3.5), Vector3(0.0, 0.55, -1.3), false],
	["8-stern-steering-oar", Vector3(3.2, 1.5, -6.3), Vector3(0.4, 0.4, -3.6), true],
]


func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/shots/fishing-boat"
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	_world()
	boat = AnimatableBody3D.new()
	boat.name = KEY
	root.add_child(boat)
	hull = RideCarsScript.attach_watercraft_hull(boat, KEY, true)
	if hull == null:
		push_error("no hull for " + KEY)
	_run()


func _world() -> void:
	var env := WorldEnvironment.new()
	var E := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.20, 0.42, 0.78)
	psm.sky_horizon_color = Color(0.70, 0.80, 0.90)
	psm.ground_horizon_color = Color(0.62, 0.72, 0.80)
	psm.ground_bottom_color = Color(0.18, 0.28, 0.34)
	sky.sky_material = psm
	E.background_mode = Environment.BG_SKY
	E.sky = sky
	E.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	E.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	E.tonemap_mode = Environment.TONE_MAPPER_AGX
	E.ssao_enabled = true
	env.environment = E
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-42.0), deg_to_rad(35.0), 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	root.add_child(sun)
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/water/golden.json"))
	var sec: Dictionary = (g["section"] as Dictionary).duplicate(true)
	var pond: Dictionary = {}
	for r_v: Variant in sec["surfaces"]:
		if str((r_v as Dictionary)["name"]) == "pond":
			pond = r_v
	pond["level"] = 0.0
	pond["base"] = 0.0
	pond["bounds"] = [-160, -160, 160, 160]
	pond["extent"] = [-160, -160, 160, 160]
	sec["surfaces"] = [pond]
	sec["probes"] = []
	var atm: Object = load("res://krator/atmos.gd").new()
	atm.call("load_presets", {"presets": {"waves": g["waves"]}})
	root.add_child(KratorWater.build(sec, null, atm, 0.5))
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.05
	root.add_child(cam)
	cam.current = true


## the crew: the helmsman, one standing amidships, three on the thwarts (sit_on needs the tree live)
func _crew() -> void:
	if not FileAccess.file_exists(DIR + "/peoples.json") or not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR + "/pieces/mpfb_male")):
		print("no character pieces: the shots go without figures")
		return
	var peoples := {}
	for p in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/peoples.json"))["peoples"]:
		peoples[p["id"]] = p
	var spec: Dictionary = RideCarsScript.WATERCRAFT_SPECS[KEY]
	var crew := B.crew_people(peoples[str(spec["crew"]["people"])])   # the lake's boatmen
	for c: Array in [[spec["helm_offset"], "mpfb_male", 9, 0.25], [(spec["passenger_offsets"] as Array)[1], "mpfb_female", 21, -2.2]]:
		var fig := KCharFigure.new()
		fig.load_body(DIR, str(c[1]))
		boat.add_child(fig)
		fig.position = c[0]
		fig.rotation.y = float(c[3])
		fig.apply(KChar.stranger(int(c[2]), fig.kit, crew))
		fig.play("idle")
	var seats: Array = spec["bench_seats"]
	var n := 0
	for i: int in [0, 1, 3]:
		var fig := KCharFigure.new()
		fig.load_body(DIR, "mpfb_male" if n != 1 else "mpfb_female")
		boat.add_child(fig)
		fig.apply(KChar.stranger(40 + n, fig.kit, crew))
		F.sit_on(fig, seats[i])
		n += 1


func _run() -> void:
	await process_frame
	_crew()
	for s: Array in SHOTS:
		cam.position = s[1]
		cam.look_at(s[2], Vector3.UP)
		for k in 30:
			t += 0.1
			RideCarsScript._step_watercraft_hull(hull, t, 0.1, bool(s[3]))
			await process_frame
		var img := root.get_viewport().get_texture().get_image()
		var path := out_dir + "/" + str(s[0]) + ".png"
		img.save_png(path)
		print("wrote " + path)
	quit(0)
