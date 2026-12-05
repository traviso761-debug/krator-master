# GPU shots of the Xanadu long-tail ferry (godot/krator/xa_longtail_ferry.gd) on core/water's open surface (krator/water.gd's
# KWater on shaders/water.gdshader, a lake's swell from tests/water/golden.json's pond, brought to level 0 at the origin),
# under a sun and sky with AgX. The craft is attached as RideCars does it (attach_watercraft_hull on an AnimatableBody3D),
# its pivots posed by RideCars._step_watercraft_hull. Xanadu strangers (KCharFigure, the "xanadu" people) on the mid-deck
# and the helmsman at the tiller when the character pieces are present.
# Never run headless (godot/CLAUDE.md 1): on a GPU lane,
#   $env:KRATOR_GL="gpu"; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900 --script res://tests/xa_longtail_ferry_shots.gd
# Writes shots/longtail-ferry/*.png (git-ignored) at the repo root.
extends SceneTree

const RideCarsScript := preload("res://krator/ride_cars.gd")
const B := preload("res://krator/xa_longtail_ferry.gd")
const DIR := "res://data/characters"

var cam: Camera3D
var ferry: AnimatableBody3D
var hull: Node3D
var sweep_body: AnimatableBody3D
var water_root: Node3D
var rowers: Array = []   # the sweep ferry's oarsmen, held at its row clock
var out_dir := ""
var t := 0.0

## [file, camera position, look at, gangway down (at a stop), show the sweep variant instead, the oarsmen's clip time to
## hold for the shot (-1: wherever the stroke has run to)]
const SHOTS := [
	["1-side", Vector3(21.0, 2.4, -1.2), Vector3(0.0, 1.1, -1.2), false, false],
	["2-bow-three-quarter", Vector3(9.5, 3.2, 15.5), Vector3(0.0, 1.3, 2.6), false, false],
	["3-deck", Vector3(0.75, 1.72, -6.55), Vector3(0.0, 1.25, 4.0), true, false],
	["4-bow-post", Vector3(2.9, 2.7, 11.2), Vector3(0.0, 2.55, 7.9), false, false],
	["5-drive", Vector3(3.6, 1.9, -10.6), Vector3(0.0, 0.7, -8.4), false, false],
	["6-at-the-quay", Vector3(10.5, 4.6, 6.5), Vector3(0.0, 0.8, -0.5), true, false],
	["7-sweep-variant", Vector3(19.0, 3.0, -6.0), Vector3(0.0, 1.0, -2.5), false, true, 0.85],
	["8-oarsmen", Vector3(4.2, 2.7, -8.6), Vector3(0.0, 1.1, -3.6), false, true, 0.55],
	["9-oars-at-the-finish", Vector3(7.5, 0.9, -1.2), Vector3(1.8, 0.5, -4.0), false, true, 0.95],
	["10-oarsmen-from-the-bow", Vector3(-0.6, 2.25, 1.6), Vector3(0.0, 1.0, -4.5), false, true, 1.6],
	["11-at-the-quay-resting", Vector3(10.5, 4.6, 6.5), Vector3(0.0, 0.8, -1.5), true, true, -1.0],
	["12-seated-forward", Vector3(2.6, 2.0, 6.6), Vector3(0.0, 0.8, 2.6), true, true, -1.0],
	["13-seated-aft-engine", Vector3(-1.9, 2.1, -0.4), Vector3(0.0, 0.7, -4.0), true, false],
]


func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/shots/longtail-ferry"
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	_world()
	ferry = _craft("xanadu_longtail_ferry", Vector3.ZERO)
	hull = ferry.get_child(0) as Node3D
	sweep_body = _craft("xanadu_longtail_ferry_sweep", Vector3(0.0, 0.0, 0.0))
	sweep_body.visible = false
	_figures()
	_oarsmen()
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
	sun.directional_shadow_max_distance = 60.0
	root.add_child(sun)
	# the lake: the golden's pond (a lake's swell, no shared field) at level 0 round the origin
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
	water_root = KratorWater.build(sec, null, atm, 0.5)
	root.add_child(water_root)
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.05
	root.add_child(cam)
	cam.current = true


func _craft(key: String, at: Vector3) -> AnimatableBody3D:
	var b := AnimatableBody3D.new()
	b.name = key
	root.add_child(b)
	b.position = at
	var h := RideCarsScript.attach_watercraft_hull(b, key, true)
	if h == null:
		push_error("no hull for " + key)
	return b


func _figures() -> void:
	if not FileAccess.file_exists(DIR + "/peoples.json") or not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR + "/pieces/mpfb_male")):
		print("no character pieces: the shots go without figures")
		return
	var peoples := {}
	for p in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/peoples.json"))["peoples"]:
		peoples[p["id"]] = p
	var spec: Dictionary = RideCarsScript.WATERCRAFT_SPECS["xanadu_longtail_ferry"]
	var pax: Array = spec["passenger_offsets"]
	# five passengers on the mid-deck, two seated forward, the helmsman at the tiller
	var cast := [[pax[0], "mpfb_female", 3, "idle", PI], [pax[3], "mpfb_male", 11, "idle", 0.4], [pax[5], "mpfb_female", 21, "idle", -2.4],
		[pax[6], "mpfb_male", 5, "idle", PI * 0.85], [pax[2], "mpfb_male", 17, "idle", -0.3],
		[spec["helm_offset"] + Vector3(0.0, 0.0, 0.05), "mpfb_male", 9, "idle", 0.0]]
	for c: Array in cast:
		var fig := KCharFigure.new()
		fig.load_body(DIR, str(c[1]))
		ferry.add_child(fig)
		fig.position = c[0]
		fig.rotation.y = float(c[4])
		fig.apply(KChar.stranger(int(c[2]), fig.kit, peoples["xanadu"]))
		fig.play(str(c[3]))


func _oarsmen() -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR + "/pieces/mpfb_male")):
		return
	var peoples := {}
	for p in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/peoples.json"))["peoples"]:
		peoples[p["id"]] = p
	var spec: Dictionary = RideCarsScript.WATERCRAFT_SPECS["xanadu_longtail_ferry_sweep"]
	var cast := [["mpfb_male", 31], ["mpfb_male", 44], ["mpfb_female", 52]]
	var k := 0
	for r_v: Variant in spec["rowers"]:
		var r: Dictionary = r_v
		var fig := KCharFigure.new()
		fig.load_body(DIR, str(cast[k][0]))
		sweep_body.add_child(fig)
		fig.position = r["seat"]
		fig.rotation.y = float(r["yaw"])
		fig.apply(KChar.stranger(int(cast[k][1]), fig.kit, peoples["xanadu"]))
		fig.play(str(r["clip"]))
		rowers.append(fig)
		k += 1
	# the helmsman at the sweep's loom, passengers on the mid-deck
	var pax: Array = spec["passenger_offsets"]
	for c: Array in [[spec["helm_offset"] + Vector3(0.0, 0.0, 0.1), "mpfb_male", 61, 0.0], [pax[1], "mpfb_female", 63, PI * 0.9],
			[pax[4], "mpfb_male", 67, 0.6], [pax[7], "mpfb_female", 71, -2.6]]:
		var fig := KCharFigure.new()
		fig.load_body(DIR, str(c[1]))
		sweep_body.add_child(fig)
		fig.position = c[0]
		fig.rotation.y = float(c[3])
		fig.apply(KChar.stranger(int(c[2]), fig.kit, peoples["xanadu"]))
		fig.play("idle")


func _hold_rowers() -> void:
	var sh := sweep_body.get_child(0) as Node3D
	for fig: KCharFigure in rowers:
		fig.player.seek(B.row_clip_time(sh), true)


func _pose(moving: bool, dt: float) -> void:
	t += dt
	RideCarsScript._step_watercraft_hull(hull, t, dt, moving)
	RideCarsScript._step_watercraft_hull(sweep_body.get_child(0) as Node3D, t, dt, moving)
	_hold_rowers()


## passengers on the benches (bench_seats, seated by XaLongtailFerry.sit_on: needs the tree live)
func _seat_passengers() -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR + "/pieces/mpfb_male")):
		return
	var peoples := {}
	for p in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/peoples.json"))["peoples"]:
		peoples[p["id"]] = p
	var n := 0
	for pair: Array in [[ferry, "xanadu_longtail_ferry", [0, 3, 5, 6, 9, 10]], [sweep_body, "xanadu_longtail_ferry_sweep", [0, 1, 3]]]:
		var seats: Array = RideCarsScript.WATERCRAFT_SPECS[pair[1]]["bench_seats"]
		for i: int in pair[2]:
			var fig := KCharFigure.new()
			fig.load_body(DIR, "mpfb_female" if (n % 2) == 0 else "mpfb_male")
			(pair[0] as Node3D).add_child(fig)
			fig.apply(KChar.stranger(80 + n, fig.kit, peoples["xanadu"]))
			B.sit_on(fig, seats[i])
			n += 1


func _run() -> void:
	await process_frame
	_seat_passengers()
	for s: Array in SHOTS:
		ferry.visible = not bool(s[4])
		sweep_body.visible = bool(s[4])
		cam.position = s[1]
		cam.look_at(s[2], Vector3.UP)
		for k in 40:   # the gangway swings over the frames; the figures settle into their clip
			_pose(not bool(s[3]), 0.1)
			await process_frame
		if s.size() > 5 and float(s[5]) >= 0.0:   # hold the stroke where the shot wants it
			var sh := sweep_body.get_child(0) as Node3D
			sh.set_meta("row_t", float(s[5]))
			RideCarsScript._step_watercraft_hull(sh, t, 0.0, true)
			_hold_rowers()
			await process_frame
			_hold_rowers()
			await process_frame
		var img := root.get_viewport().get_texture().get_image()
		var path := out_dir + "/" + str(s[0]) + ".png"
		img.save_png(path)
		print("wrote " + path)
	quit(0)
