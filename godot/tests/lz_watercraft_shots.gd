# Non-headless Vulkan Forward+ visual showcase & audit shots of the three Lizardman Rift lake watercraft:
#   - `lizardman_canoe` (`godot/krator/lz_canoe.gd`)
#   - `lizardman_fishing_boat` (`godot/krator/lz_fishing_boat.gd`)
#   - `lizardman_cargo_ferry` (`godot/krator/lz_cargo_ferry.gd` + `lz_cargo_hold.gd`)
# Floated on KratorWater's open lake surface under warm high-pressure Rift sun & AgX tonemapping, with a basalt
# Allotment slip quay to starboard for the cargo ferry's gangway shot.
# Run under Xvfb/Vulkan Forward+ (never headless):
#   xvfb-run -a ~/godot/Godot_v4.7.2-stable_linux.x86_64 --audio-driver Dummy --path godot --rendering-method forward_plus --rendering-driver vulkan --resolution 1600x900 --script res://tests/lz_watercraft_shots.gd
# Writes shots/lz-watercraft/*.png (git-ignored) at the repo root.
extends SceneTree

const RideCarsScript := preload("res://krator/ride_cars.gd")
const Canoe := preload("res://krator/lz_canoe.gd")
const Fish := preload("res://krator/lz_fishing_boat.gd")
const Ferry := preload("res://krator/lz_cargo_ferry.gd")

var cam: Camera3D
var canoe_body: AnimatableBody3D
var fish_body: AnimatableBody3D
var ferry_body: AnimatableBody3D
var canoe_hull: Node3D
var fish_hull: Node3D
var ferry_hull: Node3D
var quay: MeshInstance3D
var out_dir := ""
var t := 0.0

# Positions for the three craft floating abreast on the Rift lake surface
const POS_CANOE := Vector3(-11.0, 0.0, 1.0)
const POS_FISH := Vector3(-5.8, 0.0, 0.4)
const POS_FERRY := Vector3(1.8, 0.0, 0.0)

## [filename, eye, look_at, under_way, show_quay, show_all]
const SHOTS := [
	# 1. Three-craft Rift lake fleet lineup (canoe, fishing boat, loaded cargo ferry)
	["1-fleet-lineup", Vector3(-10.0, 5.2, 16.5), Vector3(-2.6, 1.4, 0.5), true, false, true],
	# 2. Lizardman Canoe — 3/4 bow hero close-up (7 bone ribs, curled horns, bronze taotie, spiral eyes, leiwen)
	["2-canoe-hero", Vector3(-15.0, 2.2, 6.2), Vector3(-11.0, 0.55, 0.8), true, false, false],
	# 3. Lizardman Fishing Boat — 3/4 starboard bow (9 bone ribs, 5-rib pointed hide shelter, harpoon pulpit, night-lure brazier, net drape, creels, lakecake)
	["3-fishing-boat-hero", Vector3(-0.2, 2.9, 6.4), Vector3(-5.8, 0.95, 0.2), true, false, false],
	# 4. Lizardman Cargo Ferry — 3/4 starboard bow under way (11 bone ribs, reed sponsons, 5-spar bone sheerlegs crane, 3 silent bells, stowed Allotment hold)
	["4-cargo-ferry-hero", Vector3(13.8, 5.0, 13.5), Vector3(1.8, 2.1, 0.5), true, false, false],
	# 5. Lizardman Cargo Ferry — overhead hold & stowed Allotment cargo close-up (15 goods: grain, salt, lakecake, copper/tin/bronze ingots, lacquer chests, spiral-eye relic coffers, clay water jars)
	["5-cargo-hold-close", Vector3(-0.3, 4.9, -4.6), Vector3(1.8, 0.75, 0.9), false, false, false],
	# 6. Lizardman Cargo Ferry — docked at basalt slip with starboard cane-and-bone gangway swung out & pointed poop shelter
	["6-ferry-quay-gangway", Vector3(11.6, 3.8, -10.8), Vector3(4.2, 1.45, -3.0), false, true, false],
]


func _initialize() -> void:
	out_dir = ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/shots/lz-watercraft"
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	_setup_world()

	canoe_body = AnimatableBody3D.new()
	canoe_body.name = "LzCanoeShot"
	canoe_body.position = POS_CANOE
	root.add_child(canoe_body)
	canoe_hull = RideCarsScript.attach_watercraft_hull(canoe_body, "lizardman_canoe", true)

	fish_body = AnimatableBody3D.new()
	fish_body.name = "LzFishShot"
	fish_body.position = POS_FISH
	root.add_child(fish_body)
	fish_hull = RideCarsScript.attach_watercraft_hull(fish_body, "lizardman_fishing_boat", true)

	ferry_body = AnimatableBody3D.new()
	ferry_body.name = "LzFerryShot"
	ferry_body.position = POS_FERRY
	root.add_child(ferry_body)
	ferry_hull = RideCarsScript.attach_watercraft_hull(ferry_body, "lizardman_cargo_ferry", true)

	# Load a representative Rift Allotment & Ley-Relic manifest (heavy ingots & salt low, non-bearing coffers/creels/jars on top)
	var manifest := [
		["copper", 10], ["tin", 8], ["bronze", 10], ["salt", 18], ["evaporites", 12],
		["grain", 24], ["lakecake", 12], ["meat_hide", 8], ["bronze_ware", 10],
		["bone", 10], ["reed_lacquer", 8], ["produce", 10], ["fish", 8], ["relics", 6], ["water", 8],
	]
	var q_stock := {}
	for m: Array in manifest:
		q_stock[m[0]] = float(m[1])
	var h := Ferry.hold_of(ferry_hull)
	for m: Array in manifest:
		h.load_now(q_stock, str(m[0]), int(m[1]))
	Ferry.sync_cargo(ferry_hull)
	print("ferry hold stowed: %d packs, %.0f kg, faults=%s" % [h.count(), h.kg(), str(h.check())])

	_capture_all()


func _setup_world() -> void:
	var env := WorldEnvironment.new()
	var E := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	# Warm high-pressure Rift lake sky (1.96 atm humid amber-teal horizon)
	psm.sky_top_color = Color(0.18, 0.39, 0.64)
	psm.sky_horizon_color = Color(0.76, 0.78, 0.72)
	psm.ground_horizon_color = Color(0.58, 0.64, 0.56)
	psm.ground_bottom_color = Color(0.14, 0.24, 0.24)
	sky.sky_material = psm
	E.background_mode = Environment.BG_SKY
	E.sky = sky
	E.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	E.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	E.tonemap_mode = Environment.TONE_MAPPER_AGX
	E.ssao_enabled = false
	env.environment = E
	root.add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-38.0), deg_to_rad(36.0), 0.0)
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 75.0
	root.add_child(sun)

	# Rift lake water via KratorWater
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/water/golden.json"))
	var sec: Dictionary = (g["section"] as Dictionary).duplicate(true)
	var pond: Dictionary = {}
	for r_v: Variant in sec["surfaces"]:
		if str((r_v as Dictionary)["name"]) == "pond":
			pond = r_v
	pond["level"] = 0.0
	pond["base"] = 0.0
	pond["bounds"] = [-180, -180, 180, 180]
	pond["extent"] = [-180, -180, 180, 180]
	sec["surfaces"] = [pond]
	sec["probes"] = []
	var atm: Object = load("res://krator/atmos.gd").new()
	atm.call("load_presets", {"presets": {"waves": g["waves"]}})
	root.add_child(KratorWater.build(sec, null, atm, 0.45))

	# Basalt slip quay to starboard of the cargo ferry for the docked gangway shot
	quay = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(8.5, 2.8, 22.0)
	quay.mesh = bm
	quay.position = Vector3(POS_FERRY.x + 4.95 + 4.25, 1.08 - 1.4, -1.0)
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.28, 0.30, 0.28)
	sm.roughness = 0.88
	quay.material_override = sm
	root.add_child(quay)

	cam = Camera3D.new()
	cam.fov = 50.0
	cam.near = 0.05
	root.add_child(cam)
	cam.current = true


func _capture_all() -> void:
	var skip_existing := "--skip-existing" in (OS.get_cmdline_args() + OS.get_cmdline_user_args())
	await process_frame
	for s: Array in SHOTS:
		var fname := str(s[0])
		var path := out_dir + "/" + fname + ".png"
		if skip_existing and FileAccess.file_exists(path):
			print("skip existing " + path)
			continue
		var eye: Vector3 = s[1]
		var tgt: Vector3 = s[2]
		var moving := bool(s[3])
		var show_quay := bool(s[4])
		var show_all := bool(s[5])

		quay.visible = show_quay
		canoe_body.visible = show_all or fname.contains("canoe")
		fish_body.visible = show_all or fname.contains("fishing")
		ferry_body.visible = show_all or fname.contains("ferry") or fname.contains("cargo")

		cam.position = eye
		cam.look_at(tgt, Vector3.UP)
		for _k in 36:
			t += 0.1
			RideCarsScript._step_watercraft_hull(canoe_hull, t, 0.1, moving)
			RideCarsScript._step_watercraft_hull(fish_hull, t, 0.1, moving)
			RideCarsScript._step_watercraft_hull(ferry_hull, t, 0.1, moving)
		await process_frame
		await process_frame
		var img := root.get_viewport().get_texture().get_image()
		img.save_png(path)
		print("wrote " + path)
	quit(0)
