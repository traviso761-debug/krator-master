extends Node3D
## KLPLANT's test scene (lplant_demo.tscn): the bush's four variants in a row at LOD 0, the same at LODs 1 and 2 behind
## them, and a field of them on a plain ground, under a sun and a sky; nothing of the open world.
##   <godot> --path godot res://krator/lplant/lplant_demo.tscn -- --shot=<png>   (a shot after the plants stand, then quit)

const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KLPlantField := preload("res://krator/lplant/lplant_field.gd")

var shot := ""
var frames := 0
var cam: Camera3D = null


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			shot = a.get_slice("=", 1)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sky.sky_material = sm
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ssao_enabled = true
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, -35.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)
	var gr := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(200.0, 200.0)
	gr.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.22, 0.2, 0.15)
	gm.roughness = 0.95
	gr.material_override = gm
	add_child(gr)
	var lib := KLPlantLib.variants("bush", 7, 4)
	for v in range(lib.size()):
		var vd: Dictionary = lib[v]
		for li in range(3):
			var mi := MeshInstance3D.new()
			mi.mesh = vd["meshes"][li]
			mi.material_override = vd["material"]
			mi.position = Vector3(-4.5 + 3.0 * v, 0.0, -4.0 * li)
			add_child(mi)
		print("lplant demo: variant %d: %s triangles, %.2f m, built in %.0f ms" % [v, str(vd["tris"]), vd["height"], vd["ms"]])
	var f: Node3D = KLPlantField.new()
	f.call("setup", "bush", 7, Vector2(0.0, -30.0), 18.0, func(_x: float, _z: float) -> float: return 0.0)
	add_child(f)
	f.call("rebuild")
	print("lplant demo: field %s" % JSON.stringify(f.get("stats")))
	cam = Camera3D.new()
	cam.fov = 55.0
	add_child(cam)
	cam.look_at_from_position(Vector3(0.0, 2.2, 6.5), Vector3(0.0, 0.7, -3.0))


func _process(_dt: float) -> void:
	frames += 1
	if shot != "" and frames == 90:
		var img := get_viewport().get_texture().get_image()
		img.save_png(shot)
		print("lplant demo: shot %s" % shot)
		get_tree().quit()
