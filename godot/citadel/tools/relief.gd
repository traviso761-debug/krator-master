extends SceneTree
## the residents, one by one, from the side, measured instead of painted: how far every point of them stands out towards the eye. From this tools/make_relief.py cuts the
## figures along the great stairs (cd_relief.gd):
##   -s res://citadel/tools/relief.gd -- <out folder> <px wide> <px high> <metres wide> <who>.<n>:<movement>[@seconds][:<thing in the hand or ->[:<turned towards us, degrees>]] ...
## writes <out folder>/<nn>.f32 (metres towards the eye from the middle of the body, plus 1; 0 = nobody there) and <nn>.rgb (their colours in an even light, linear, half floats)
const Folk := preload("res://citadel/cd_folk.gd")
const Looks := preload("res://citadel/cd_folk_looks.gd")
const MEASURE := """shader_type spatial;
render_mode unshaded, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D deep : hint_depth_texture, filter_nearest, repeat_disable;
void fragment() {
	float d = texture(deep, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	float t = 5.0 + v.z / v.w;
	ALBEDO = vec3(d <= 0.0 || t < -0.95 ? 0.0 : (t + 1.0) * 0.5);
	ALPHA = 1.0;
}"""
var a: PackedStringArray
var vp: SubViewport
var folk: Node3D
var gauge: MeshInstance3D
var n := 0
var wait := 0


func _initialize() -> void:
	a = OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(a[0])
	vp = SubViewport.new()
	vp.size = Vector2i(int(a[1]), int(a[2]))
	vp.own_world_3d = true
	vp.use_hdr_2d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color.BLACK
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 1.0
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	we.environment = e
	vp.add_child(we)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = float(a[3])
	cam.near = 0.05
	cam.far = 12.0
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(-5.0, float(a[3]) * float(a[2]) / float(a[1]) * 0.5 - 0.06, 0.0), Vector3(0.0, float(a[3]) * float(a[2]) / float(a[1]) * 0.5 - 0.06, 0.0))
	cam.current = true
	gauge = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(9, 9)
	gauge.mesh = q
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = MEASURE
	gauge.material_override = m
	gauge.position = Vector3(0, 0, -0.5)
	cam.add_child(gauge)
	folk = Folk.new()
	vp.add_child(folk)
	folk.setup()


func _process(_dt: float) -> bool:
	if wait == 0:
		if n >= a.size() - 4:
			print("relief ", n)
			Folk.forget()
			return true
		var q := a[4 + n].split(":")
		var g := q[0].split(".")
		var look: Dictionary = Looks.look(g[0], int(g[1]) if g.size() > 1 else 0)
		var mv := q[1].get_slice("@", 0)
		var at := float(q[1].get_slice("@", 1)) if q[1].contains("@") else 0.4
		var hold: String = Looks.held(look, mv)
		if q.size() > 2 and q[2] != "":
			hold = "" if q[2] == "-" else q[2]
		folk.dress(n, look)
		folk.put(n, Vector3.ZERO, -deg_to_rad(float(q[3]) if q.size() > 3 else 16.0), mv, {"at": at, "now": true, "prop": hold})
		for j in n:
			folk.who[j]["seen"] = false
		folk.draw(0.0, Vector3(-1, 1, 0))
		gauge.visible = false
	wait += 1
	if wait == 5:
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGBH)
		var f := FileAccess.open("%s/%02d.rgb" % [a[0], n], FileAccess.WRITE)
		f.store_buffer(im.get_data())
		f.close()
		gauge.visible = true
	elif wait == 9:
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RF)
		var f := FileAccess.open("%s/%02d.f32" % [a[0], n], FileAccess.WRITE)
		f.store_buffer(im.get_data())
		f.close()
		n += 1
		wait = 0
	return false
