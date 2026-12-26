extends SceneTree
## THE FLOWER STUDIO: the wildflowers' layer (krator/wildflowers) alone on a rolling field, under the open world's sky and picture settings. Half a
## minute's work where the open world takes ten. Needs a renderer (not --headless):
##   godot --path godot --resolution 1600x900 --script res://tests/lplant/flower_studio.gd -- --palette=meadow,pastel --out=<folder>
##     [--hours=8.6,17] [--views=foot,near,pair,top,far] [--tag=<a word in the pictures' names>] [--old-flowers]
## foot: a walker at a drift's rim, looking in; near: bent down to it; pair: the ten steps' plants in the round and the same as cards, side by
## side; top: from 45 m up, the drifts' shape; far: from 14 m up over the far patches
const WF := preload("res://krator/wildflowers/wildflowers.gd")
const Plants := preload("res://krator/wildflowers/flower_plants.gd")
const SKY := preload("res://krator/sky.gd")
const LOOK := preload("res://krator/look.gd")
const XALOOK := preload("res://xanadu/xa_look.gd")

var sky: Node3D
var xl: RefCounted
var cam: Camera3D
var hills := FastNoiseLite.new()


func _arg(k: String, d := "") -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(k + "="):
			return a.substr(k.length() + 1)
	return d


func _initialize() -> void:
	_go()


func _h(x: float, z: float) -> float:
	return hills.get_noise_2d(x, z) * 3.2 + hills.get_noise_2d(x * 7.0, z * 7.0) * 0.25


func _go() -> void:
	if DisplayServer.get_name() == "headless":
		print("flower_studio: nothing to draw with (--headless): not run")
		quit(0)
		return
	var out := _arg("--out", "user://flower_studio")
	DirAccess.make_dir_recursive_absolute(out)
	hills.frequency = 0.011
	hills.fractal_octaves = 2
	sky = SKY.new()
	sky.set("site_px", Vector2(841.0, 1507.9))
	sky.set("pressure", 1.70)
	sky.set("day", 30.0)
	sky.set("hour", 8.6)
	root.add_child(sky)
	await process_frame       # the sky's own _ready first: the look reads its environment
	xl = XALOOK.new()
	xl.call("setup", sky, LOOK.from_args(OS.get_cmdline_user_args()), root, "", -520.0, "layers")
	_field()
	cam = Camera3D.new()
	cam.fov = 50.0
	cam.far = 9000.0
	root.add_child(cam)
	cam.current = true
	root.msaa_3d = Viewport.MSAA_2X           # (as the open world has it)
	for i in 10:
		await process_frame
	var tag := _arg("--tag", "")
	var views := _arg("--views", "foot,near").split(",", false)
	for pal: String in _arg("--palette", "meadow").split(",", false):
		var wf: Node3D = WF.new()
		root.add_child(wf)
		wf.call("setup", 7, Vector2.ZERO, 60.0, _h, func(x: float, z: float) -> bool: return absf(x) > 398.0 or absf(z) > 398.0)
		wf.call("configure", {"layout": _arg("--layout", "clusters"), "palette": pal, "coverage": 0.14, "cluster_m": 44.0, "scatter_k": 0.28,
			"far_r": 390.0 if views.has("far") or views.has("top") else 0.0})
		wf.call("rebuild")
		print("%s: %s" % [pal, wf.get("stats")])
		var rim := _rim(wf)
		var e: Vector2 = rim[0]
		var way: Vector2 = rim[1]
		wf.set("eye_fn", func() -> Vector2: return Vector2(cam.global_position.x, cam.global_position.z))
		for h: String in _arg("--hours", "8.6").split(","):
			sky.set("hour", float(h))
			for v: String in views:
				var y := _h(e.x, e.y)
				var side := Vector2(-way.y, way.x)
				match v:
					"foot":
						cam.look_at_from_position(Vector3(e.x, y + 1.7, e.y), Vector3(e.x + way.x * 9.0, y + 0.1, e.y + way.y * 9.0))
					"near":
						var p := e + way * 5.0
						cam.look_at_from_position(Vector3(p.x, _h(p.x, p.y) + 0.75, p.y), Vector3(p.x + way.x * 1.6, _h(p.x, p.y) + 0.38, p.y + way.y * 1.6))
					"low":
						var p := e + way * 4.0
						cam.look_at_from_position(Vector3(p.x, _h(p.x, p.y) + 0.42, p.y), Vector3(p.x + way.x * 3.0, _h(p.x, p.y) + 0.48, p.y + way.y * 3.0))
					"top":
						cam.look_at_from_position(Vector3(e.x, y + 45.0, e.y), Vector3(e.x + way.x * 24.0, y, e.y + way.y * 24.0))
					"far":
						cam.look_at_from_position(Vector3(e.x, y + 14.0, e.y), Vector3(e.x + side.x * 140.0, y, e.y + side.y * 140.0))
					"pair":
						_pair(wf, e, way)
				for i in 14 if v == views[0] else 5:
					await process_frame
				await RenderingServer.frame_post_draw
				var f := "%s/%s_%s%s_%s.png" % [out, pal, v, "_" + tag if tag != "" else "", h.replace(".", "")]
				root.get_texture().get_image().save_png(f)
				print("  ", f.get_file())
				if v == "pair":
					for c: Node in root.get_children():
						if c.name.begins_with("Pair"):
							c.queue_free()
					wf.visible = true
		wf.queue_free()
		await process_frame
	quit(0)


# the ground: a field of rough grass by its colour alone
func _field() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 200
	const C := 4.0
	for j in N + 1:
		for i in N + 1:
			var x := (i - N / 2) * C
			var z := (j - N / 2) * C
			st.set_uv(Vector2(x, z))
			st.add_vertex(Vector3(x, _h(x, z), z))
	for j in N:
		for i in N:
			var a := j * (N + 1) + i
			for k: int in [a, a + 1, a + N + 1, a + 1, a + N + 2, a + N + 1]:
				st.add_index(k)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type spatial;
render_mode specular_disabled;
varying vec2 at;
float h(vec2 p) { return fract(sin(dot(mod(p, 512.0), vec2(12.9898, 78.233))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { at = UV; }
void fragment() {
	float a = n(at * 0.31) * 0.5 + n(at * 2.3) * 0.3 + n(at * 17.0) * 0.35 * smoothstep(60.0, 8.0, length(VERTEX));
	ALBEDO = mix(vec3(0.040, 0.062, 0.020), vec3(0.105, 0.115, 0.045), a);
	ROUGHNESS = 1.0;
}"""
	mi.material_override = m
	root.add_child(mi)


# where a walker comes to a drift: the place, and the way in
func _rim(wf: Node3D) -> Array:
	var pts: PackedVector2Array = wf.get("cluster_points")
	if pts.is_empty():
		return [Vector2.ZERO, Vector2(0.0, -1.0)]
	var best := pts[0]
	for p in pts:
		if p.length() < best.length():
			best = p
	# out of it by the way on which the flowers stop soonest
	var buf: PackedFloat32Array = (wf.get("squares_of") as Callable).call() if wf.get("squares_of") is Callable else PackedFloat32Array()
	var thick := {}
	for nm: String in ["_squares"]:
		var S: Variant = wf.get(nm)
		if S is Dictionary:
			for k: Vector3i in S:
				var c := Vector2i(k.x, k.y)
				thick[c] = int(thick.get(c, 0)) + (S[k].buf as PackedFloat32Array).size() / 16
	var way := Vector2(0.0, 1.0)
	var out := 14.0
	if not thick.is_empty():
		out = INF
		for a in 16:
			var d := Vector2.from_angle(TAU * a / 16.0)
			for s in range(3, 34):
				var q := best + d * s
				if int(thick.get(Vector2i(floori(q.x / 4.0), floori(q.y / 4.0)), 0)) < 6:
					if s < out:
						out = s
						way = d
					break
		if out == INF:
			out = 14.0
	return [best + way * (out + 1.5), -way]


# the same plants, in the round to the left and as cards to the right
func _pair(wf: Node3D, e: Vector2, way: Vector2) -> void:
	wf.visible = false
	var side := Vector2(-way.y, way.x)
	var S: Dictionary = wf.get("_squares")
	var d := float(_arg("--pair", "3.2"))
	for form in 4:
		var buf := PackedFloat32Array()
		var k := 0
		for q: Vector3i in S:
			if q.z != form:
				continue
			var b: PackedFloat32Array = S[q].buf
			for i in mini(b.size() / 16, 1):
				if k >= 3:
					break
				var one := b.slice(i * 16, i * 16 + 16)
				var p := e + way * (d + 0.5 * (k % 2)) + side * ((form - 1.5) * 0.52 + k * 0.17 - 1.25)
				one[3] = p.x
				one[11] = p.y
				one[7] = _h(p.x, p.y)
				buf.append_array(one)
				k += 1
		if buf.is_empty():
			continue
		for half in 2:
			var b2 := buf.duplicate()
			for i in b2.size() / 16:
				if half == 1:
					b2[i * 16 + 3] += side.x * 2.5
					b2[i * 16 + 11] += side.y * 2.5
					b2[i * 16 + 7] = _h(b2[i * 16 + 3], b2[i * 16 + 11])
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = Plants.near(form) if half == 0 else Plants.card(form)
			mm.instance_count = b2.size() / 16
			mm.buffer = b2
			var mi := MultiMeshInstance3D.new()
			mi.name = "Pair%d%d" % [form, half]
			mi.multimesh = mm
			var m := ((wf.get("_m_round") if half == 0 else wf.get("_m_card")) as ShaderMaterial).duplicate() as ShaderMaterial
			m.set_shader_parameter("reach", Vector2(-1.0, 1.0e6))
			mi.material_override = m
			root.add_child(mi)
	var y := _h(e.x, e.y)
	cam.look_at_from_position(Vector3(e.x, y + 0.9, e.y), Vector3(e.x + way.x * d, _h(e.x + way.x * d, e.y + way.y * d) + 0.34, e.y + way.y * d))
