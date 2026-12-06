# GPU shots of the Xanadu cargo ferry (godot/krator/xa_cargo_ferry.gd) on core/water's open surface (the ferry shots' lake:
# tests/water/golden.json's pond at level 0), under a sun and sky with AgX. The craft is attached as RideCars does it
# (attach_watercraft_hull on an AnimatableBody3D), its pivots posed by RideCars._step_watercraft_hull; its hold loaded with a
# mixed cargo from a quay's stock (XaCargoHold.load_now) and drawn (sync_cargo). A plain stone quay lies to starboard for the
# gangway's shots. Its crew are Xanadu strangers (the boatmen's dress) when the character pieces are present: the helmsman at
# the tiller, two hands on the side decks.
# Never run headless (godot/CLAUDE.md 1): on a GPU lane,
#   $env:KRATOR_GL="gpu"; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900 --script res://tests/xa_cargo_ferry_shots.gd
# Writes shots/cargo-ferry/*.png (git-ignored) at the repo root.
extends SceneTree

const RideCarsScript := preload("res://krator/ride_cars.gd")
const C := preload("res://krator/xa_cargo_ferry.gd")
const B := preload("res://krator/xa_fishing_boat.gd")
const KEY := "xanadu_cargo_ferry"
const DIR := "res://data/characters"

var cam: Camera3D
var boat: AnimatableBody3D
var hull: Node3D
var out_dir := ""
var t := 0.0
var quay: MeshInstance3D

## [file, camera position, look at, under way, the quay shown]
const SHOTS := [
	["1-starboard", Vector3(19.0, 4.8, 1.0), Vector3(0.0, 3.5, 0.5), true, false],
	["2-bow-three-quarter", Vector3(10.5, 4.5, 15.0), Vector3(0.0, 2.5, 2.5), true, false],
	["3-port-the-sail", Vector3(-20.0, 6.3, 2.0), Vector3(0.0, 4.9, 0.5), true, false],
	["4-the-hold-from-aloft", Vector3(0.8, 7.7, -5.2), Vector3(0.0, 0.5, 1.2), false, true],
	["5-the-cargo-close", Vector3(-1.6, 2.8, -2.4), Vector3(0.2, 0.7, 0.6), false, false],
	["6-gangway-to-the-quay", Vector3(7.5, 3.7, -8.5), Vector3(2.8, 1.2, -2.2), false, true],
	["7-derrick-and-mast", Vector3(-2.6, 3.7, -0.8), Vector3(0.0, 2.7, 3.4), false, false],
	["8-stern-rudder-awning", Vector3(4.2, 3.1, -12.5), Vector3(0.0, 1.7, -6.5), true, false],
]


func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/shots/cargo-ferry"
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	_world()
	boat = AnimatableBody3D.new()
	boat.name = KEY
	root.add_child(boat)
	hull = RideCarsScript.attach_watercraft_hull(boat, KEY, true)
	if hull == null:
		push_error("no hull for " + KEY)
	# a mixed cargo, the heavy goods first (they go low)
	var quay := {}
	var manifest := [["grain", 40], ["salt", 16], ["cacao", 12], ["tools", 6], ["pottery", 8], ["tea", 14], ["silk", 8],
		["brocade", 6], ["mats", 8], ["honey", 10], ["water", 4], ["fish", 8], ["fruit", 8], ["saffron", 6]]
	for m: Array in manifest:
		quay[m[0]] = float(m[1])
	var h = C.hold_of(hull)
	for m: Array in manifest:
		h.load_now(quay, str(m[0]), int(m[1]))
	C.sync_cargo(hull)
	print("aboard: %d packs, %.0f kg; faults %s" % [h.count(), h.kg(), str(h.check())])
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
	# the quay: a stone block to starboard, its top a little under the gangway's foot
	var q := MeshInstance3D.new()
	quay = q
	var bm := BoxMesh.new()
	bm.size = Vector3(8.0, 2.6, 22.0)
	q.mesh = bm
	q.position = Vector3(4.95 + 4.0, 1.05 - 1.3, -1.0)
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.55, 0.50, 0.44)
	sm.roughness = 0.9
	q.material_override = sm
	root.add_child(q)
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.05
	root.add_child(cam)
	cam.current = true


func _crew() -> void:
	if not FileAccess.file_exists(DIR + "/peoples.json") or not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR + "/pieces/mpfb_male")):
		print("no character pieces: the shots go without figures")
		return
	var peoples := {}
	for p in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/peoples.json"))["peoples"]:
		peoples[p["id"]] = p
	var spec: Dictionary = RideCarsScript.WATERCRAFT_SPECS[KEY]
	var crew := B.crew_people(peoples[str(spec["crew"]["people"])])
	crew["tiers"] = (spec["crew"] as Dictionary)["tiers"].duplicate(true)
	var pax: Array = spec["passenger_offsets"]
	for c: Array in [[spec["helm_offset"], "mpfb_male", 9, 0.0], [pax[0], "mpfb_male", 21, 1.4], [pax[1], "mpfb_female", 33, -2.0]]:
		var fig := KCharFigure.new()
		fig.load_body(DIR, str(c[1]))
		boat.add_child(fig)
		fig.position = c[0]
		fig.rotation.y = float(c[3])
		fig.apply(KChar.stranger(int(c[2]), fig.kit, crew))
		fig.play("idle")


func _run() -> void:
	await process_frame
	_crew()
	for s: Array in SHOTS:
		cam.position = s[1]
		quay.visible = bool(s[4])
		cam.look_at(s[2], Vector3.UP)
		for k in 40:
			t += 0.1
			RideCarsScript._step_watercraft_hull(hull, t, 0.1, bool(s[3]))
			await process_frame
		var img := root.get_viewport().get_texture().get_image()
		var path := out_dir + "/" + str(s[0]) + ".png"
		img.save_png(path)
		print("wrote " + path)
	quit(0)
