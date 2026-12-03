extends SceneTree
## Full-body portraits of people tiers, as the crowd dresses them (KratorSimCrowd.build_cultural_record + StudioData overrides),
## to check that a tier's garments load (no bare bodies). One PNG per entry.
##   godot --path godot --script res://tools/tier_portraits.gd -- --out=<dir> people:tier:body[,people:tier:body...]
## Prints TIER_OK <png> meshes=<n> missing=<ids not on disk> per entry.

const StudioData := preload("res://krator/character_lab/studio_data.gd")

var out_dir := ""
var jobs: Array = []
var peoples_by_id: Dictionary = {}
var cam: Camera3D
var holder: Node3D
var _i := -1
var _wait := 0


func _initialize() -> void:
	for raw in OS.get_cmdline_user_args():
		var a := String(raw)
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.contains(":"):
			for j in a.split(","):
				jobs.append(j.split(":"))
	DirAccess.make_dir_recursive_absolute(out_dir)
	DisplayServer.window_set_size(Vector2i(640, 800))
	peoples_by_id = StudioData.build_peoples_by_id(StudioData.load_merged_peoples())
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.32, 0.36, 0.42)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.62, 0.66)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = env
	root.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35.0, 25.0, 0.0)
	key.light_energy = 1.6
	root.add_child(key)
	cam = Camera3D.new()
	cam.fov = 30.0
	cam.current = true
	root.add_child(cam)
	cam.look_at_from_position(Vector3(0.6, 1.25, 5.2), Vector3(0.0, 0.95, 0.0), Vector3.UP)


func _process(_dt: float) -> bool:
	if _wait > 0:
		_wait -= 1
		if _wait == 0:
			var j: PackedStringArray = jobs[_i]
			var p := out_dir.path_join("%s_%s_%s.png" % [j[0], j[1], j[2]])
			root.get_viewport().get_texture().get_image().save_png(p)
			var nm := 0
			for m: Node in holder.find_children("*", "MeshInstance3D", true, false):
				nm += 1
			print("TIER_OK ", p, " meshes=", nm, " missing=", holder.get_meta("missing", []))
		return false
	_i += 1
	if _i >= jobs.size():
		quit(0)
		return true
	if holder != null:
		holder.queue_free()
	holder = Node3D.new()
	root.add_child(holder)
	var j: PackedStringArray = jobs[_i]
	var fg := KratorSimCrowd.create_cached_figure(j[2])
	holder.add_child(fg)
	var rec := KratorSimCrowd.build_cultural_record(4242, fg.kit, j[0], j[1])
	if peoples_by_id.has(j[0]):
		StudioData.apply_outfit_set_overrides(rec, peoples_by_id[j[0]] as Dictionary, j[2], j[1])
	var missing: Array = []
	for slot in (rec.get("armour", {}) as Dictionary):
		var id: Variant = rec["armour"][slot]
		if id != null and not FileAccess.file_exists("res://data/characters/pieces/%s/%s.glb" % [j[2], str(id)]):
			missing.append(str(id))
	holder.set_meta("missing", missing)
	fg.apply(rec)
	fg.play("")
	fg.rest_pose()
	_wait = 6
	return false
