extends SceneTree
## SEVERAL MOODS OF ONE ROOM IN ONE LOAD: the same views again and again, each time with other lamps, so that a light is chosen by looking.
##
##   godot --path godot --resolution 640x360 --script res://sanctum/tools/moods.gd -- --zones=well --job=<file.json>
##
## {"zone": "well", "out": "<folder>", "rest": 40,
##  "views": ["25", "28", {"name": "in", "eye": [43.2, 136.6, -74.9], "at": [60, 142.5, -103.9], "fov": 76}],      (a number: one of views.json; else world metres)
##  "moods": [{"name": "a"},
##            {"name": "b", "eye": 1.1, "set": [["Hoop", "light_energy", "*0.4"], ["@0,142,0", "light_color", "Color(1, 0.98, 0.95, 1)"],
##                                              ["gi", "interior", true], ["SunfallAir", "sp:k", 0.02]]}]}
##
## A line of "set" is [who, what, value]. Who: a part of a node's name; "@x,y,z" the lamps within a metre of that place, in the zone's own axes; "mat:l." every
## material of the table whose name begins so (a parameter of its shader: ["mat:l.", "sp:back", 0.9]); "gi" the
## bounced light; "env" the picture's own settings (what the room's air sets is set again in every frame). What: a property, or "sp:<name>" a parameter of its shader. "*0.4" is four tenths of what it was at first; every mood starts from the
## first state. "eye" is the zone's own (how far the eye opens); "air": {"fog": 2.4, "gif": 0.12, …} any other word of its air in the plan, for this mood. "rest" is the frames before each picture: at 40 the first state comes back to a quarter of a
## step in 255, at 12 a picture still wears the eye and the fog of the one before it. Writes <out>/<mood>_<view>.png.
##
## The second mood to try is always the one with every fill lamp out: it shows what the room's one light is worth, and what drowns it.

var host: Node = null
var job := {}
var n := 0
var zone: Node3D = null
var todo: Array = []
var i := 0
var wait := 0
var was := {}


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--job="):
			job = JSON.parse_string(FileAccess.get_file_as_string(a.substr(6)))
	if job == null or not job.has("moods"):
		_stop("no --job=<file.json> with \"moods\" in it")
		return
	DirAccess.make_dir_recursive_absolute(str(job["out"]))
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
	root.add_child(host)


func _stop(why: String) -> void:
	printerr("MOODS ", why)
	quit(1)


func _view(q: Variant) -> Dictionary:
	if q is Dictionary:
		return q
	for v: Dictionary in (JSON.parse_string(FileAccess.get_file_as_string("res://sanctum/views.json")) as Array):
		if String(v["name"]).get_slice("_", 0) == str(q):
			return {"name": str(q), "eye": v["eye"], "at": v["at"], "fov": v.get("fov", 72.0)}
	_stop("no view %s in views.json" % q)
	return {}


func _go(v: Dictionary) -> void:
	host.set("walk_mode", false)
	var e := Vector3(v["eye"][0], v["eye"][1], v["eye"][2])
	var d := (Vector3(v["at"][0], v["at"][1], v["at"][2]) - e).normalized()
	host.set("yaw", atan2(-d.x, -d.z))
	host.set("pitch", asin(d.y))
	var cam: Camera3D = host.get("cam")
	cam.global_position = e
	cam.fov = float(v.get("fov", 72.0))


func _who(w: String) -> Array:
	if w == "gi":
		return [(zone.get("gi") as VoxelGI).data]
	if w == "env":
		return [(host.get("sky") as Object).get("env")]
	if w.begins_with("mat:"):
		var made: Dictionary = (host.get("mats") as Object).get("_m")
		return made.keys().filter(func(k: String) -> bool: return k.begins_with(w.substr(4)) and made[k] is ShaderMaterial).map(func(k: String) -> Material: return made[k])
	var out := []
	for q: Node in zone.find_children("*", "Node3D", true, false):
		if w.begins_with("@"):
			var p := w.substr(1).split_floats(",")
			if q is Light3D and (q as Node3D).position.distance_to(Vector3(p[0], p[1], p[2])) < 1.0:
				out.append(q)
		elif String(q.name).contains(w):
			out.append(q)
	return out


func _paint(q: Object) -> ShaderMaterial:
	return q as ShaderMaterial if q is ShaderMaterial else ((q as MeshInstance3D).material_override as ShaderMaterial if q is MeshInstance3D else null)


func _put(q: Object, what: String, v: Variant) -> void:
	if what.begins_with("sp:"):
		_paint(q).set_shader_parameter(what.substr(3), v)
	else:
		q.set(what, v)


func _apply(m: Dictionary) -> bool:
	if not was.has("spec"):
		was["spec"] = (zone.get("spec") as Dictionary).duplicate()
	zone.set("spec", (was["spec"] as Dictionary).merged({"eye": float(m.get("eye", was["eye"]))}, true).merged(m.get("air", {}), true))      # (the plan itself is a constant)
	for k: Variant in was:
		if k is Array:      # back to what it was first
			_put(instance_from_id(k[0]), k[1], was[k])
	for s: Array in m.get("set", []):
		var what := String(s[1])
		var took := 0
		for q: Object in _who(s[0]):
			if (_paint(q) == null) if what.begins_with("sp:") else not (what in q):
				continue      # (a lamp and the light in its air share a name)
			took += 1
			var key := [q.get_instance_id(), what]
			if not was.has(key):
				was[key] = _paint(q).get_shader_parameter(what.substr(3)) if what.begins_with("sp:") else q.get(what)
			var v: Variant = s[2]
			if v is String:
				v = was[key] * float((v as String).substr(1)) if (v as String).begins_with("*") else str_to_var(v)
			if v == null:      # (a colour with three numbers is none: it put the lamps out, and nobody said so)
				_stop("cannot read %s" % s[2])
				return false
			_put(q, what, v)
		if took == 0:
			_stop("nobody called %s has a %s" % [s[0], what])
			return false
	return true


func _process(_d: float) -> bool:
	n += 1
	if host == null:
		return true
	if n == 3:
		(host.get("ui") as Object).call("set_chrome_visible", false)
		zone = (host.get("zones") as Dictionary)[job["zone"]]
		was["eye"] = float((zone.get("spec") as Dictionary).get("eye", 1.0))
		for m: Dictionary in job["moods"]:
			for q: Variant in job["views"]:
				todo.append([m, _view(q)])
		_go(todo[0][1])
	if n < 8:
		return false
	if wait > 0:
		wait -= 1
		if wait == 0:
			var im := root.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			var f := "%s/%s_%s.png" % [job["out"], todo[i][0]["name"], todo[i][1]["name"]]
			im.save_png(f)
			print("MOODS ", f)
			i += 1
			if i >= todo.size():
				print("MOODS done")
				quit()
				return true
		return false
	if not _apply(todo[i][0]):
		return true
	_go(todo[i][1])
	wait = int(job.get("rest", 40))
	return false
