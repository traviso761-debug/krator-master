extends "res://tools/prop_audit/sweep.gd"
## THE PROP AUDIT'S PICTURES (2026-12-22): every piece on one neutral stage beside a 1.75 m figure, laid into contact sheets.
##
##   godot --path godot -s res://tools/prop_audit/shots.gd -- --out=<dir> --name=<sheet prefix> [--groups=stations,boats,...] [--only=<id,id>]
##       [--list=<json from static_audit.py's listing>] [--cell=300] [--cols=6] [--rows=6] [--count]
##
## A rigged piece (the sweep's groups, driven as sweep.gd drives it) has six cells: front, back and side at rest, then three points of its
## travel. A still one (--list) has two: with the figure, and close. Floor lines are 1 m apart. Not headless: it draws.
## The rigged pieces' poses go to <name>/sweep.json and sweep.bin, as sweep.gd writes them.
## It writes <name>-NN.jpg and <name>.json (which piece is on which sheet, column and row); label.py writes the names on the sheets.

var name_ := "sheet"
var list_path := ""
var cell := 300
var cols := 6
var rows := 6
var vp: SubViewport
var cam: Camera3D
var figure: Node3D
var wall: MeshInstance3D
var sheet: Image = null
var at := 0
var page := 0
var index: Array = []
var holder: Node3D
var loader: KratorVehiclesLoader = null
var glbs := {}
var tex_seen := {}
var count_only := false               # --count: no pictures, only <name>.json with each piece's textures
var pack_dir := "res://data/vehicles"   # --packs=<dir>: a fresh export to compare with the shipped one


func _initialize() -> void:
	super._initialize()
	groups = PackedStringArray()
	for a: String in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		if a.begins_with("--name="): name_ = v
		elif a.begins_with("--list="): list_path = a.trim_prefix("--list=")
		elif a.begins_with("--cell="): cell = int(v)
		elif a == "--count": count_only = true
		elif a.begins_with("--packs="): pack_dir = a.trim_prefix("--packs=")
		elif a.begins_with("--cols="): cols = int(v)
		elif a.begins_with("--rows="): rows = int(v)
		elif a.begins_with("--groups="): groups = v.split(",")


func _process(_dt: float) -> bool:
	if started:
		return true
	started = true
	DirAccess.make_dir_recursive_absolute(out_dir)
	DirAccess.make_dir_recursive_absolute(out_dir + "/" + name_)
	bin = FileAccess.open(out_dir + "/" + name_ + "/sweep.bin", FileAccess.WRITE)
	_build_stage()
	stage = holder
	for g: String in groups:
		match g:
			"stations": _stations()
			"furniture": _furniture()
			"boats": _boats()
			"trailers": _trailers()
			"lifts": _lifts()
			"doors": _doors()
	if list_path != "":
		_still(JSON.parse_string(FileAccess.get_file_as_string(list_path)) as Array)
	_flush()
	var f := FileAccess.open(out_dir + "/" + name_ + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify(index))
	f.close()
	bin.close()
	f = FileAccess.open(out_dir + "/" + name_ + "/sweep.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"phases": PHASES, "meshes": meshes, "subjects": subjects}, "", false))
	f.close()
	print("%d passed, 0 failed" % index.size())
	quit(0)
	return true


func _build_stage() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(cell, cell)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.45, 0.55, 0.68)
	psm.sky_horizon_color = Color(0.72, 0.74, 0.76)
	psm.ground_horizon_color = Color(0.6, 0.6, 0.6)
	psm.ground_bottom_color = Color(0.35, 0.35, 0.35)
	sky.sky_material = psm
	env.sky = sky
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.56, 0.58, 0.60)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	for s: Array in [[Vector3(-42, 34, 0), 1.6, true], [Vector3(-20, -150, 0), 0.5, false]]:
		var l := DirectionalLight3D.new()
		l.rotation_degrees = s[0]
		l.light_energy = s[1]
		l.shadow_enabled = s[2]
		l.directional_shadow_max_distance = 60.0
		vp.add_child(l)
	var sh := Shader.new()
	sh.code = """shader_type spatial;
varying vec3 w;
void vertex(){ w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){ vec2 g = abs(fract(w.xz + 0.5) - 0.5); vec2 f = fwidth(w.xz) * 1.2;
	float l = max(1.0 - smoothstep(0.0, f.x + 0.004, g.x), 1.0 - smoothstep(0.0, f.y + 0.004, g.y));
	ALBEDO = mix(vec3(0.30), vec3(0.16), l * 0.8); ROUGHNESS = 0.95; }"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	fl.mesh = pm
	fl.material_override = sm
	fl.position.y = -0.002
	vp.add_child(fl)
	wall = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1, 1, 0.1)
	wall.mesh = bm
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.62, 0.61, 0.58)
	wm.roughness = 0.95
	wall.material_override = wm
	vp.add_child(wall)
	figure = _figure()
	vp.add_child(figure)
	holder = Node3D.new()
	vp.add_child(holder)
	cam = Camera3D.new()
	cam.fov = 32.0
	cam.near = 0.03
	cam.far = 900.0
	vp.add_child(cam)
	cam.current = true
	for i in 24:
		RenderingServer.force_draw(false)     # the sky's light settles over some frames


static func _figure() -> Node3D:
	var n := Node3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.80, 0.42, 0.22)
	m.roughness = 0.9
	for p: Array in [[0.105, 0.24, Vector3(0, 1.63, 0)], [0.15, 0.62, Vector3(0, 1.16, 0)], [0.075, 0.90, Vector3(-0.09, 0.45, 0)], [0.075, 0.90, Vector3(0.09, 0.45, 0)],
			[0.05, 0.72, Vector3(-0.23, 1.08, 0)], [0.05, 0.72, Vector3(0.23, 1.08, 0)]]:
		var mi := MeshInstance3D.new()
		var c := CapsuleMesh.new()
		c.radius = p[0]
		c.height = p[1]
		mi.mesh = c
		mi.position = p[2]
		mi.material_override = m
		n.add_child(mi)
	return n


## do a piece's colour maps carry mipmaps? (without them a map sparkles as soon as it is drawn smaller than it is)
func _mips(n: Node3D) -> Array:
	var a := 0
	var b := 0
	var all := n.find_children("*", "MeshInstance3D", true, false)
	all.append(n)                      # a piece's own node may be its mesh
	for c: Node in all:
		var mi := c as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var m := mi.get_active_material(i) as BaseMaterial3D
			if m == null or m.albedo_texture == null:
				continue
			var t := m.albedo_texture
			var k := t.get_instance_id()
			if not tex_seen.has(k):
				var im := t.get_image()
				tex_seen[k] = im != null and im.has_mipmaps()
			a += 1
			if not tex_seen[k]:
				b += 1
	return [a, b]


static func _box(n: Node3D) -> AABB:
	var bb := AABB()
	var any := false
	var all := n.find_children("*", "MeshInstance3D", true, false)
	all.append(n)                      # a piece's own node may be its mesh
	for c: Node in all:
		var mi := c as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.visible or String(mi.name).to_lower().contains("collider"):
			continue
		var b := _to(n, mi) * mi.get_aabb()
		bb = b if not any else bb.merge(b)
		any = true
	return bb


func _shoot(bb: AABB, dir: Vector3, txt: String, tight := 1.0) -> void:
	if count_only:
		return
	var r := maxf(0.08, bb.size.length() * 0.5) * tight
	var c := bb.get_center()
	cam.look_at_from_position(c + dir.normalized() * (r / sin(deg_to_rad(cam.fov * 0.5)) * 0.92), c)
	# everything runs inside one frame, so moved nodes tell the renderer now, not at the frame's end
	for n: Node in vp.find_children("*", "Node3D", true, false):
		(n as Node3D).force_update_transform()
	RenderingServer.force_draw(false)
	RenderingServer.force_draw(false)
	var img := vp.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	if sheet == null:
		sheet = Image.create(cell * cols, cell * rows, false, Image.FORMAT_RGB8)
	(index[-1]["cells"] as Array).append([at % cols, at / cols, txt])
	@warning_ignore("integer_division")
	sheet.blit_rect(img, Rect2i(0, 0, cell, cell), Vector2i((at % cols) * cell, (at / cols) * cell))
	at += 1


func _begin(id: String, group: String, cells: int) -> void:
	if at % cols + cells > cols:
		at += cols - at % cols
	if at >= cols * rows:
		_flush()
	@warning_ignore("integer_division")
	index.append({"id": id, "group": group, "sheet": "%s-%02d.jpg" % [name_, page + 1], "col": at % cols + 1, "row": at / cols + 1, "cells": [], "cell": cell})


func _flush() -> void:
	if sheet == null:
		return
	page += 1
	sheet.save_jpg("%s/%s-%02d.jpg" % [out_dir, name_, page], 0.82)
	print("sheet %d" % page)
	sheet = null
	at = 0


func _record(id: String, group: String, r: Node3D, runs: Array, step: Callable, info: Dictionary) -> void:
	super._record(id, group, r, runs, step, info)     # the poses of what is pictured, so measure.py and the pictures speak of the same run
	_begin(id, group, 6)
	index[-1]["nomip"] = _mips(r)
	wall.visible = false
	var bb := _box(r)
	figure.visible = true
	if info.has("op"):
		figure.position = Vector3(info["op"][0], info["op"][1], info["op"][2])
	else:
		figure.position = Vector3(bb.position.x - 0.5, 0.0, bb.get_center().z)
	var all := bb.merge(AABB(figure.position - Vector3(0.25, 0, 0.25), Vector3(0.5, 1.75, 0.5)))
	_shoot(all, Vector3(0.85, 0.42, 1.0), id)
	_shoot(bb, Vector3(-0.85, 0.42, -1.0), "back")
	figure.visible = false
	_shoot(bb, Vector3(1.0, 0.12, 0.06), "side", 0.95)
	var run: Dictionary = runs[0]
	for q: Dictionary in runs:
		if str(q["name"]) == str(info.get("active_clip", "active")):
			run = q
	var n := int(run["n"])
	var done := -1
	var car := r.find_child("*Car", true, false) as Node3D
	if car == null:
		car = r.find_child("*Basket", true, false) as Node3D
	for u: float in ([0.25, 0.55, 0.9] if group not in ["furniture", "doors"] else [0.3, 0.65, 1.0]):
		var i := mini(n - 1, int(u * (n - 1)))
		if group == "lifts" or group == "boats":
			while done < i:
				done += 1
				step.call(str(run["name"]), done)
		else:
			step.call(str(run["name"]), i)
		var view := bb
		if group == "lifts" and car != null:
			view = AABB(_to(r, car).origin + Vector3(-4, -2, -4), Vector3(8, 8, 8))
		_shoot(view, Vector3(0.7, 0.3, 1.0), "%s %d%%" % [run["name"], int(u * 100)], 0.95)
	if group == "stations":
		Rig.clear_cache()     # 273 stations' maps at once would not fit the card


func _still(ps: Array) -> void:
	wall.visible = false
	for p: Dictionary in ps:
		var n := _piece(p)
		if n == null:
			print("MISSING %s" % p["id"])
			continue
		holder.add_child(n)
		var bb := _box(n)
		var anchor := str(p["anchor"])
		var up := 0.0
		if anchor == "wall":
			up = maxf(0.0, float(p.get("mountY", 0.0)))
		elif anchor == "ceiling":
			up = maxf(0.0, 2.7 - bb.end.y)
		n.position.y = up
		bb.position.y += up
		_begin(str(p["id"]), str(p["group"]), 2)
		index[-1]["nomip"] = _mips(n)
		wall.visible = anchor == "wall"
		if wall.visible:
			wall.scale = Vector3(bb.size.x + 2.4, maxf(2.4, bb.end.y + 0.3), 1.0)
			wall.position = Vector3(bb.get_center().x, wall.scale.y * 0.5, bb.position.z - 0.052)
		if p.get("look") != null:          # a finding close to: [x, y, z, radius] in the piece's frame, from two sides
			var q: Array = p["look"]
			var rr := float(q[3])
			var lb := AABB(Vector3(q[0], q[1] + up, q[2]) - Vector3.ONE * rr, Vector3.ONE * rr * 2.0)
			figure.visible = false
			_shoot(lb, Vector3(0.7, 0.35, 1.0), str(p["id"]), 0.6)
			_shoot(lb, Vector3(-1.0, 0.25, -0.6) if not wall.visible else Vector3(-0.8, 0.3, 1.0), str(p.get("note", "")), 0.6)
			holder.remove_child(n)
			n.free()
			continue
		figure.visible = true
		figure.position = Vector3(bb.position.x - 0.42, 0.0, bb.get_center().z + (0.15 if wall.visible else 0.0))
		_shoot(bb.merge(AABB(figure.position - Vector3(0.2, 0, 0.2), Vector3(0.4, 1.75, 0.4))), Vector3(0.7, 0.35, 1.0), str(p["id"]), 0.86)
		figure.visible = false
		_shoot(bb, Vector3(-0.75, 0.55, 1.0) if wall.visible else Vector3(-0.8, 0.5, -1.0) if int(hash(p["id"])) % 2 == 0 else Vector3(-0.8, 0.5, 1.0), "", 0.95)
		holder.remove_child(n)
		n.free()


func _piece(p: Dictionary) -> Node3D:
	var rel := str(p["glb"])
	if FileAccess.file_exists("res://data/" + rel + ".json") or str(p["group"]) == "catalogue":
		if loader == null:
			loader = KratorVehiclesLoader.new(pack_dir)
		var col := "catalog-props" if str(p["group"]) == "catalogue" else rel.get_file().get_basename()
		if loader.get_collection_info(col).size() > 0 or str(p["group"]) == "catalogue":
			if not loader.loaded_collections.has(col) and loader.loaded_collections.size() > 0:
				loader = KratorVehiclesLoader.new(pack_dir)     # one collection's textures at a time
			var pr := loader.get_proto(col, str(p["id"]), 0)
			if pr.is_empty():
				return null
			var g := Node3D.new()
			for s: Dictionary in pr["surfaces"]:
				var mi := MeshInstance3D.new()
				mi.mesh = s["array_mesh"]
				mi.material_override = s["material"]
				g.add_child(mi)
			return g
	if not glbs.has(rel):
		for k: String in glbs:
			(glbs[k] as Node).free()
		glbs.clear()
		var sc := _load_glb("res://data/" + rel)
		if sc == null:
			return null
		for c: Node in sc.find_children("*", "MeshInstance3D", true, false):
			var low := String(c.name).to_lower()
			if low.contains("convcolonly") or low.contains("collider"):
				(c as MeshInstance3D).visible = false
				(c as MeshInstance3D).mesh = null
		glbs[rel] = sc
	var top: Node3D = glbs[rel]
	if p.get("node") == null:
		return top.duplicate() as Node3D
	var nm := str(p["node"]).validate_node_name()
	var f := top if String(top.name) == nm else top.find_child(nm, true, false) as Node3D
	if f == null:
		return null
	var d := f.duplicate() as Node3D
	d.transform = Transform3D(f.transform.basis, Vector3.ZERO)
	return d
