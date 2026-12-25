extends SceneTree
## A SCULPTOR'S TURNTABLE. One thing out of the kit (a statue, a tree, a chair) with nothing round it: seconds, where the zone it stands in takes
## minutes. It is lit as a room would light it: one warm lamp from the front and above with a shadow, a cool sky, a floor to stand on.
##
##   godot --path godot --resolution 960x720 --script res://sanctum/tools/see_part.gd -- --of=res://sanctum/sn_colossus.gd:orans --args='[14.2]'
##       --zone=res://sanctum/sn_z_gate.gd --eyes='[[0,1.7,30, 0,8,0, 40]]' --out=<folder> [--name=orans] [--sky=0.5] [--sun=2.0] [--put]
##
## --of     a file and a static function in it, called with a kit and --args (JSON)
## --put    the function makes a part and returns its name: stand it at the origin
## --up     lift it so many metres: what hangs from its origin (a curtain, a lamp) is under the floor else
## --zone   whose `materials()` to add to the common table (more than one: a comma between them)
## --eyes   from where: [eye x, y, z, at x, y, z, fov] each

const Kit := preload("res://sanctum/sn_kit.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
var o := {"args": "[]", "eyes": "[[0,1.7,12,0,1.5,0,50]]", "name": "part", "sky": "0.5", "sun": "2.0", "zone": "", "out": "", "of": "", "from": "[0.5,0.75,0.8]"}
var cam: Camera3D
var eyes: Array = []
var i := 0
var wait := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		var q := a.trim_prefix("--").split("=", true, 1)
		o[q[0]] = q[1] if q.size() > 1 else "1"
	var root3 := Node3D.new()
	root.add_child(root3)
	var mats: RefCounted = Mats.new()
	mats.call("common")
	for f: String in str(o["zone"]).split(",", false):
		(load(f) as Script).call("materials", mats)
	var at := str(o["of"]).rsplit(":", true, 1)
	var k := Kit.new()
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, float(o.get("up", "0")), 0)))
	var made: Variant = (load(at[0]) as Script).callv(at[1], [k] + (JSON.parse_string(o["args"]) as Array))
	if o.has("put"):
		k.put(str(made), Transform3D.IDENTITY)
	var body := StaticBody3D.new()
	root3.add_child(body)
	print("SEE %s: %s" % [o["of"], str(k.build(root3, mats, body))])
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	fl.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.16, 0.16, 0.17)
	fm.roughness = 0.6
	fl.material_override = fm
	fl.position.y = -0.002
	root3.add_child(fl)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.42, 0.46, 0.52)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.80, 0.92)
	env.ambient_light_energy = float(o["sky"])
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	var we := WorldEnvironment.new()
	we.environment = env
	root3.add_child(we)
	var f: Array = JSON.parse_string(o["from"])
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.90, 0.74)
	sun.light_energy = float(o["sun"])
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	root3.add_child(sun)
	sun.look_at_from_position(Vector3(f[0], f[1], f[2]) * 50.0, Vector3.ZERO)
	var rp := ReflectionProbe.new()      # (metal wants something to see)
	rp.size = Vector3(200, 100, 200)
	rp.position = Vector3(0, 20, 30)
	root3.add_child(rp)
	cam = Camera3D.new()
	cam.far = 2000.0
	root3.add_child(cam)
	eyes = JSON.parse_string(o["eyes"])
	_look()


func _look() -> void:
	var e: Array = eyes[i]
	cam.look_at_from_position(Vector3(e[0], e[1], e[2]), Vector3(e[3], e[4], e[5]))
	cam.fov = float(e[6])
	wait = 14


func _process(_dt: float) -> bool:
	wait -= 1
	if wait > 0:
		return false
	var p := str(o["out"]).path_join("%s_%d.png" % [o["name"], i])
	root.get_viewport().get_texture().get_image().save_png(p)
	print("SEE wrote ", p)
	i += 1
	if i >= eyes.size():
		return true
	_look()
	return false
