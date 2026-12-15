extends SceneTree
## The dinosaur trial's shots (TRIAL.md at the repo root). Loads `tools/dino_trial/care.py`'s GLBs at run time (no
## import step), faces each head along +X from its skeleton, poses one frame of a clip and saves a PNG per job.
##
##   python <harness> lock --priority --lane rtx -- <Godot_v4.7.2-stable_win64.exe> --path godot \
##       --script res://tests/dino_trial/dino_shots.gd -- --dino-jobs=<jobs.json>
##
## jobs.json: {"dir": "<folder of the GLBs and *_meta.json>", "out": "<png folder>", "shots": [
##   {"name": "raptor_real", "dino": "velociraptor", "mode": "asis|styl|real|wire", "lod": 0, "clip": "Idle",
##    "t": 0.5, "yaw": 35, "pitch": 8, "dist": 1.3, "aim": [0, 0, 0], "fov": 35, "w": 1600, "h": 1000}]}
## yaw 0 looks at the creature's left flank; 90 at its face. dist is in creature lengths. "aim" shifts the look-at
## point in metres (x forward, y up); with "aim_bone" ("Head") it is an offset from that bone's rest position.
## "dinos": [...] in a shot puts more creatures in it: [{"dino", "mode", "clip",
## "t", "pos": [x, y, z], "yaw"}].

var jobs: Dictionary = {}
var shots: Array = []
var si := -1
var wait := 0
var holder: Node3D = null
var cam: Camera3D = null
var tex_cache := {}
var report := {"shots": [], "renderer": ""}


func _initialize() -> void:
	var path := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--dino-jobs="):
			path = a.substr(12)
	jobs = JSON.parse_string(FileAccess.get_file_as_string(path))
	shots = jobs["shots"]
	DirAccess.make_dir_recursive_absolute(str(jobs["out"]))
	report["renderer"] = "%s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()]
	print("renderer: ", report["renderer"])
	_stage()


func _stage() -> void:
	var env := WorldEnvironment.new()
	var E := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.32, 0.5, 0.78)
	sm.sky_horizon_color = Color(0.72, 0.78, 0.84)
	sm.ground_horizon_color = Color(0.6, 0.56, 0.5)
	sm.ground_bottom_color = Color(0.3, 0.27, 0.22)
	sky.sky_material = sm
	E.background_mode = Environment.BG_SKY
	E.sky = sky
	E.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	E.ambient_light_energy = 0.9
	E.tonemap_mode = Environment.TONE_MAPPER_AGX
	E.ssao_enabled = true
	E.ssao_radius = 1.2
	E.ssao_intensity = 1.6
	E.ssil_enabled = true
	E.fog_enabled = true
	E.fog_density = 0.0012
	E.fog_light_color = Color(0.72, 0.78, 0.86)
	env.environment = E
	root.add_child.call_deferred(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -35, 0)
	sun.light_energy = 2.4
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	root.add_child.call_deferred(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	var lib := ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/core/materials/library/ground.dirt/"
	gm.albedo_texture = _tex(lib + "albedo.jpg")
	gm.normal_enabled = true
	gm.normal_texture = _tex(lib + "normal.jpg")
	gm.roughness_texture = _tex(lib + "roughness.png")
	gm.uv1_triplanar = true
	gm.uv1_world_triplanar = true
	gm.uv1_scale = Vector3(0.4, 0.4, 0.4)
	g.material_override = gm
	root.add_child.call_deferred(g)
	cam = Camera3D.new()
	root.add_child.call_deferred(cam)


func _tex(p: String) -> Texture2D:
	if not tex_cache.has(p):
		var im := Image.load_from_file(p)
		im.generate_mipmaps()
		tex_cache[p] = ImageTexture.create_from_image(im)
	return tex_cache[p]


func _meta(dino: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(str(jobs["dir"]) + "/" + dino + "_meta.json"))


## One creature: loaded, scaled to metres, head along +X, the asked LOD shown, the read set, the clip posed.
func _creature(spec: Dictionary) -> Node3D:
	var dino := str(spec["dino"])
	var mode := str(spec.get("mode", "real"))
	var file := dino + ("_asis.glb" if mode == "asis" else "_care.glb")
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(str(jobs["dir"]) + "/" + file, st)
	if err != OK:
		push_error("dino: cannot load " + file)
		return Node3D.new()
	var scene := doc.generate_scene(st) as Node3D
	var meta := _meta(dino)
	var wrap := Node3D.new()
	var face := Node3D.new()
	wrap.add_child(face)
	face.add_child(scene)
	scene.scale = Vector3.ONE * float(meta["scale_to_m"])
	var lod := int(spec.get("lod", 0))
	var tris := 0
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if mode != "asis":
			mi.visible = mi.name.ends_with("LOD%d" % lod) or mi.name.ends_with("Eyes") or mi.name.ends_with("Feathers")
		if mode == "styl" and mi.visible and not mi.name.ends_with("Eyes") and not mi.name.ends_with("Feathers"):
			var m := (mi.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
			m.albedo_texture = _tex(str(jobs["dir"]) + "/" + dino + "_styl_albedo.jpg")
			m.normal_enabled = false
			m.roughness_texture = null
			m.roughness = 0.86
			mi.material_override = m
		if mi.visible:
			for s in mi.mesh.get_surface_count():
				tris += mi.mesh.surface_get_array_index_len(s) / 3
	var sk := scene.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var ap := scene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var clip := ""
	for n: StringName in ap.get_animation_list():
		if str(n).ends_with("_" + str(spec.get("clip", "Idle"))):
			clip = str(n)
	if clip != "":
		ap.play(clip)
		ap.seek(float(spec.get("t", 0.0)) * ap.get_animation(clip).length, true)
		ap.pause()
	wrap.set_meta("tris", tris)
	wrap.set_meta("clip", clip)
	wrap.set_meta("length", float(meta["source_extent_m"].max()))
	wrap.set_meta("sk", sk)
	wrap.set_meta("face", face)
	return wrap


func _face(wrap: Node3D) -> void:
	# head along +X, from the rest skeleton (the clip may turn the head)
	var sk: Skeleton3D = wrap.get_meta("sk")
	var face: Node3D = wrap.get_meta("face")
	var h := sk.global_transform * sk.get_bone_global_rest(sk.find_bone("Head")).origin
	var p := sk.global_transform * sk.get_bone_global_rest(sk.find_bone("Hips")).origin
	var d := Vector3(h.x - p.x, 0, h.z - p.z).normalized()
	face.rotate_y(atan2(d.z, d.x))


func _process(_dt: float) -> bool:
	if wait > 0:
		wait -= 1
		if wait == 0:
			var job: Dictionary = shots[si]
			var img := root.get_viewport().get_texture().get_image()
			var out := str(jobs["out"]) + "/" + str(job["name"]) + ".png"
			img.save_png(out)
			print("shot ", out)
		return false
	si += 1
	if si >= shots.size():
		var f := FileAccess.open(str(jobs["out"]) + "/shots.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(report, " "))
		f.close()
		quit()
		return true
	var job: Dictionary = shots[si]
	if holder:
		holder.queue_free()
	holder = Node3D.new()
	root.add_child(holder)
	root.get_viewport().debug_draw = Viewport.DEBUG_DRAW_WIREFRAME if str(job.get("mode", "")) == "wire" or bool(job.get("wire", false)) else Viewport.DEBUG_DRAW_DISABLED
	DisplayServer.window_set_size(Vector2i(int(job.get("w", 1600)), int(job.get("h", 1000))))
	var main := _creature(job)
	holder.add_child(main)
	_face(main)
	var rec := {"name": job["name"], "tris": main.get_meta("tris"), "clip": main.get_meta("clip")}
	for extra: Dictionary in job.get("dinos", []):
		var c := _creature(extra)
		holder.add_child(c)
		_face(c)
		var pp: Array = extra.get("pos", [0, 0, 0])
		c.position = Vector3(pp[0], pp[1], pp[2])
		c.rotation_degrees.y = float(extra.get("yaw", 0))
	report["shots"].append(rec)
	var L: float = main.get_meta("length")
	var aim: Array = job.get("aim", [0, 0, 0])
	var at := Vector3(aim[0], L * 0.18 + float(aim[1]), aim[2])
	if job.has("aim_bone"):   # a bone's rest position (the head for a close-up), "aim" then an offset from it
		var sk: Skeleton3D = main.get_meta("sk")
		at = sk.global_transform * sk.get_bone_global_rest(sk.find_bone(str(job["aim_bone"]))).origin
		at += Vector3(aim[0], aim[1], aim[2])
	var yaw := deg_to_rad(float(job.get("yaw", 35)))
	var pitch := deg_to_rad(float(job.get("pitch", 8)))
	var dist := float(job["dist_m"]) if job.has("dist_m") else float(job.get("dist", 1.3)) * L   # dist_m: metres
	var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	cam.fov = float(job.get("fov", 35))
	cam.global_position = at + dir * dist
	cam.look_at(at, Vector3.UP)
	wait = int(job.get("frames", 12))
	return false
