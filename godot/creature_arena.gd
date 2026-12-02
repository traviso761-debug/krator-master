extends Node3D
## The creature arena: animals and the Mechs kit's walkers fighting on open ground, nobody at the keys
## (krator/combat/kcombat_bestiary.gd, kcombat_creature.gd; kparty_combat.add_creature).
##   <godot> --path godot res://creature_arena.tscn
##   ... '--' --shots=<prefix> --at=2.5,4,6   one PNG a time (<prefix>_<t>.png), then quit
##   ... '--' --bout=<n>                      0: a lynx against a horse, 1: a walker against two mules, 2: a mammoth and an
##                                            aurochs against two Ancient troopers; default all three, side by side
## Keys: 1-3 frame a bout, Space pauses, R restarts.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")

const BOUTS := [
	{"at": Vector3(-16, 0, 0), "party": [["fauna", "horse", Vector3(0, 0, 0)]], "foe": [["fauna", "suevite_lynx", Vector3(4, 0, 3)]]},
	{"at": Vector3(0, 0, 0), "party": [["fauna", "mule", Vector3(5, 0, 0)], ["fauna", "mule", Vector3(-4, 0, 3)]], "foe": [["mech", "iz_lictor", Vector3(0, 0, -2)]]},
	{"at": Vector3(22, 0, 0), "party": [["fauna", "two-snout-mammoth", Vector3(0, 0, -4)], ["fauna", "great-aurochs", Vector3(-5, 0, 2)]], "foe": [["mech", "an_trooper", Vector3(4, 0, 4)], ["mech", "an_trooper", Vector3(6, 0, -1)]]},
]

var combats: Array = []
var cam: Camera3D = null
var spawner: KratorCaravanSpawner = null
var loader: KratorVehiclesLoader = null
var paused := false
var t := 0.0
var shots: Array = []
var shot_prefix := ""
var only := -1
var _cam_at := Vector3(0, 9, 22)
var _cam_look := Vector3(0, 1.2, 0)


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shot_prefix = a.trim_prefix("--shots=")
		elif a.begins_with("--at="):
			for s: String in a.trim_prefix("--at=").split(","):
				shots.append(float(s))
		elif a.begins_with("--bout="):
			only = int(a.trim_prefix("--bout="))
		elif a.begins_with("--cam="):
			var c := a.trim_prefix("--cam=").split(",")
			_cam_at = Vector3(float(c[0]), float(c[1]), float(c[2]))
		elif a.begins_with("--look="):
			var l := a.trim_prefix("--look=").split(",")
			_cam_look = Vector3(float(l[0]), float(l[1]), float(l[2]))
	_stage()
	spawner = KratorCaravanSpawner.new()
	add_child(spawner)
	loader = KratorVehiclesLoader.new()
	_start()


func _stage() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.32, 0.5, 0.78)
	sm.sky_horizon_color = Color(0.72, 0.76, 0.8)
	sm.ground_horizon_color = Color(0.55, 0.5, 0.42)
	sky.sky_material = sm
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(200, 200)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.46, 0.41, 0.31)
	gm.roughness = 0.95
	g.material_override = gm
	add_child(g)
	cam = Camera3D.new()
	cam.fov = 55.0
	add_child(cam)
	cam.position = _cam_at
	cam.look_at(_cam_look, Vector3.UP)


func _flat(_x: float, _z: float) -> float:
	return 0.0


func _start() -> void:
	for c_v: Variant in combats:
		(c_v as Node).queue_free()
	combats.clear()
	t = 0.0
	for i in range(BOUTS.size()):
		if only >= 0 and i != only:
			continue
		var bout: Dictionary = BOUTS[i]
		var combat := PartyCombat.new()
		combat.name = "Bout%d" % i
		add_child(combat)
		combat.setup(null, false)
		var at: Vector3 = bout["at"]
		for side: String in ["party", "foe"]:
			var n := 0
			for e_v: Variant in bout[side]:
				var e: Array = e_v
				var c: KCombatCreature = KCombatCreature.fauna(spawner, String(e[1]), _flat) if e[0] == "fauna" else KCombatCreature.mech(loader, String(e[1]), 0, _flat)
				if c == null:
					push_warning("creature_arena: no %s" % str(e[1]))
					continue
				n += 1
				c.who = "%s %d" % [c.who, n]
				combat.add_child(c)
				c.position = at + (e[2] as Vector3)
				var to := at - c.position
				c.yaw = atan2(to.x, to.z)
				combat.call("add_creature", c, side)
		combats.append(combat)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and (ev as InputEventKey).pressed:
		var k := (ev as InputEventKey).keycode
		if k == KEY_SPACE:
			paused = not paused
		elif k == KEY_R:
			_start()
		elif k >= KEY_1 and k <= KEY_3:
			var at: Vector3 = BOUTS[k - KEY_1]["at"]
			cam.position = at + Vector3(0, 6, 13)
			cam.look_at(at + Vector3(0, 1.2, 0), Vector3.UP)


func _process(dt: float) -> void:
	if paused:
		return
	var step := 1.0 / 30.0 if shot_prefix != "" else minf(dt, 0.05)
	for c_v: Variant in combats:
		(c_v as Node).call("step", step)
	t += step
	if shot_prefix != "" and not shots.is_empty() and t >= float(shots[0]):
		var at := float(shots.pop_front())
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var p := "%s_%04.1f.png" % [shot_prefix, at]
		img.save_png(p)
		print("WROTE_SHOT ", p)
		var lines := []
		for c_v2: Variant in combats:
			for f_v: Variant in (c_v2 as Node).get("fighters"):
				var f: Dictionary = f_v
				lines.append("%s[%s] %s %s" % [(f["member"] as Node3D).get("who"), f["side"], (c_v2 as Node).call("condition", f["member"]), (f["brain"] as KCombatBrain).current_clip])
		print("STATE t=%.1f " % at, lines)
		if shots.is_empty():
			get_tree().quit()
