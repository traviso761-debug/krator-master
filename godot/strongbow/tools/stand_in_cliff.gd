extends "res://xanadu/xa_scene_base.gd"
## STRONGBOW ON A STAND-IN CLIFF (2026-12-30): what the open world stands up at the town's pin (xanadu/xa_strongbow_mount.gd: the design at one scale,
## the town's houses, the arcology's rooms, lifts and halls), before a sheer face and a plain in place of the drawn land. For building its inside, walking it
## and taking pictures of it in a quarter of a minute, where that land (data/xanadu-drawn/, baked on the owner's machine) is not to be had.
## Not here: the land, the lake and the fall, the town's neighbours, the open world's haze and frame budget, its origin that moves. What is judged good here is looked at once more there.
##   godot --path godot res://strongbow/tools/stand_in_cliff.tscn                                              # walk: W A S D, Shift, Space; F flies; drag to turn
##   ... -- --views=res://strongbow/tools/views_today.json --out=<absolute folder> [--only=01,17_T3]     # a PNG a view, and what each costs; then it quits
##   godot --headless --path godot res://strongbow/tools/stand_in_cliff.tscn [-- --sun]                        # builds it, says what stands, quits; --sun: the sun before the face, hour by hour
##   ... stand_in_cliff.tscn -- --map=<x0>,<z0>,<x1>,<z1>,<y>[,<step>][;<another>]     # how much room the shell leaves over and under a height: read it before you plan a room into it
##   ... stand_in_cliff.tscn -- --section=<name>:<x0>,<z0>,<x1>,<z1>,<y0>,<y1>[,<step>][;<another>] --out=<absolute folder> [--with=T3,5.0.1]     # the building cut through as it stands, a drawing a cut; --with: today's storeys too
##   ... stand_in_cliff.tscn -- --beam=<x>,<y>,<z>[;<another>]     # from where on the brink a mirror's light gets there past all that stands (settlements/strongbow/light_lines.js reckons the same on the plan's records)
## The town's houses stand whole where their pack is there (python3 tools/kit_pack.py --export-glb xanadu-scrap --variants 3 --out godot/data/kits: 70 s, 465 MB, git-ignored); without it, or
## with --far-houses, as their far copies, which is quicker and enough for whoever looks at the inside.
## A view is {"name", "eye": [x, y, z], "at": [x, y, z], "hour"} in the design's page metres: x along the face (north is -x), y over the foot, z out of the face.
## One's eyes are 1.62 of our metres over a floor, which is 2.34 of the page's.

const Mount := preload("res://xanadu/xa_strongbow_mount.gd")
const SbFurnish := preload("res://strongbow/sb_furnish.gd")
const SbHomes := preload("res://strongbow/sb_homes.gd")
const OUT := Vector2(-0.980276, 0.197632)      # out of the face, as it was found on the drawn land (xanadu/xa_oidong_sites.gd WALL_OUT)
const LIP := 1982.0                            # the lip's and the foot's heights there
const FOOT := 1359.25
const PX := Vector2(1001.47, 1597.91)          # and its place on the model's map
const START := [Vector3(-20.0, 1.6, 262.0), Vector3(0.0, 30.0, 128.0)]      # on the plaza, before the lobby
const FAR := 200.0
const BRINK := [-34.6, -35.1, -32.2, -31.6, -27.2, -26.4, -34.9, -29.1]      # the plateau's edge east of the crown, z at x 100, 200 ... 800 (the plan's F.faceZ at y 900)
const WAIT := 14                               # frames from a view's furniture to its picture


## all that the mount asks of its region
class Land extends RefCounted:
	func height_at(x: float, z: float) -> float:
		return lerpf(LIP, FOOT, clampf(Vector2(x, z).dot(OUT) / 25.0, 0.0, 1.0))

	func add_shape(d: Dictionary) -> Dictionary:
		return d

	func set_house_mask(_m: Dictionary) -> void:
		pass

	func house_sd(_x: float, _z: float) -> float:
		return 1.0


var sb: Node3D = null
var rooms: Node3D = null
var furniture: Node3D = null
var land := Land.new()


func _ready() -> void:
	_parse_base_cli()
	var opt := {}
	for a: String in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	_setup_sky_and_roots(PX, 1.2, _cli_hour if _cli_hour >= 0.0 else 16.0, 400.0)
	sb = Mount.new()
	sb.name = "Strongbow"
	add_child(sb)
	if not bool(sb.call("site", land, -OUT * 400.0, OUT)):
		push_error("stand_in_cliff: the mount found no face to stand before")
		get_tree().quit(1)
		return
	if opt.has("--sun"):
		_sun_before_the_face()
		get_tree().quit()
		return
	SbHomes.off = opt.has("--far-houses")
	sb.call("build_now")
	rooms = sb.get("rooms")
	if not bool(sb.get("built")) or rooms == null:
		push_error("stand_in_cliff: it did not stand up. Is data/world-oidong-highrift/places/sfgtxw10kr-arcology/ more than LFS pointers?")
		get_tree().quit(1)
		return
	_furnish()
	print("STAND-IN stands: %d ms, scale %.4f, %d room lots and halls, %d storeys, %s" % [int((sb.get("report") as Dictionary)["build_ms"]), float(sb.get("design_k")),
		(rooms.get("lots") as Array).size(), (rooms.get("flats") as Array).size(), "the houses whole" if sb.get("homes") != null else "the houses as far copies"])
	if opt.has("--map"):
		for i in 3:
			await get_tree().physics_frame
		for q: String in str(opt["--map"]).split(";"):
			_map(q.split_floats(","))
	if opt.has("--beam"):
		for i in 3:
			await get_tree().physics_frame
		for q: String in str(opt["--beam"]).split(";"):
			var c := q.split_floats(",")
			_beam(Vector3(c[0], c[1], c[2]))
	if opt.has("--section"):
		for F: Dictionary in rooms.get("flats"):
			if str(F["id"]) in str(opt.get("--with", "")).split(","):
				rooms.call("stand", F)
		for i in 3:
			await get_tree().physics_frame
		for q: String in str(opt["--section"]).split(";"):
			_section(q.get_slice(":", 1).split_floats(","), "%s/%s.svg" % [opt.get("--out", "user://"), q.get_slice(":", 0)])
	if DisplayServer.get_name() == "headless" or opt.has("--map") or opt.has("--section") or opt.has("--beam"):
		get_tree().quit()
		return
	_setup_player_and_camera()
	cam.fov = 70.0
	cam.near = 0.05
	_setup_standard_hud([])
	_floor_outside()
	var a := page(START[0])
	_look_from(a + Vector3(0.0, 1.62, 0.0), page(START[1]))
	_place_walker(a.x, a.z, a.y + 0.2)
	if opt.has("--views"):
		_views(str(opt["--views"]), str(opt.get("--out", "user://strongbow")), str(opt["--only"]).split(",") if opt.has("--only") else PackedStringArray())


## a place in the design's page metres, in this scene
func page(p: Vector3) -> Vector3:
	return sb.transform * (rooms.call("at", p.x, p.y, p.z) as Vector3)


## with the kit's pack the houses' furnisher has the arcology's rooms too, as in the open world; without it they get one of their own
func _furnish() -> void:
	if sb.get("homes") != null:
		furniture = (sb.get("homes") as Node3D).get("rooms")
		return
	furniture = SbFurnish.new()
	furniture.name = "RoomsFurniture"
	furniture.call("setup", [])
	rooms.add_child(furniture)
	furniture.call("add_lots", rooms.get("lots"))


func height_at(x: float, z: float) -> float:
	var q := sb.transform.affine_inverse() * Vector3(x, 0.0, z)
	return float(sb.call("height_at", q.x, q.z)) + sb.position.y


## what the shell leaves free: from each point of a grid at one height the way down to the next thing and up to the next, in our decimetres ("." nothing within 200 m).
## `q`: x0, z0, x1, z1, y, step, in page metres. The present rooms are not in it (their colliders stand only near an eye): it is the design, the lifts and the houses
func _map(q: PackedFloat64Array) -> void:
	var space := get_world_3d().direct_space_state
	var step := q[5] if q.size() > 5 else 4.0
	var tables: Array[PackedStringArray] = [PackedStringArray(), PackedStringArray()]
	var head := "z\\x  "
	var x := q[0]
	while x <= q[2] + 0.01:
		head += "%5d" % roundi(x)
		x += step
	var z := q[3]
	while z >= q[1] - 0.01:
		var rows := ["%5d" % roundi(z), "%5d" % roundi(z)]
		x = q[0]
		while x <= q[2] + 0.01:
			var a := page(Vector3(x, q[4], z))
			for i in 2:
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + Vector3(0.0, -FAR if i == 0 else FAR, 0.0)))
				rows[i] += "    ." if hit.is_empty() else "%5d" % roundi(absf((hit["position"] as Vector3).y - a.y) * 10.0)
			x += step
		tables[0].append(rows[0])
		tables[1].append(rows[1])
		z -= step
	print("MAP at y %.1f, looking out over the plain from above (south is right), decimetres of ours DOWN to the next thing\n%s\n%s" % [q[4], head, "\n".join(tables[0])])
	print("MAP the same, UP\n%s\n%s" % [head, "\n".join(tables[1])])


## a cut through what stands, from its colliders: rays down, up, there and back over the cut; each hit is a dash along the face it met. In our metres, the zero at (`q`'s first point, height q[4]);
## `q`: x0, z0, x1, z1, y0, y1, step, in page metres
func _section(q: PackedFloat64Array, out: String) -> void:
	var space := get_world_3d().direct_space_state
	var o := page(Vector3(q[0], q[4], q[1]))
	var along := page(Vector3(q[2], q[4], q[3])) - o
	var w := along.length()
	var h := (q[5] - q[4]) * float(sb.get("design_k"))
	var u := along / w
	var step := q[6] if q.size() > 6 else 0.5
	var d := PackedStringArray()
	for pass_i in 2:
		var over := w if pass_i == 0 else h
		var far := h if pass_i == 0 else w
		var run := Vector3.UP if pass_i == 0 else u
		for i in int(over / step) + 1:
			var foot := o + (u if pass_i == 0 else Vector3.UP) * (float(i) * step)
			for back: bool in [false, true]:
				var a := foot + (run * far if back else Vector3.ZERO)
				var b := foot + (Vector3.ZERO if back else run * far)
				for n in 64:
					var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(a, b))
					if hit.is_empty():
						break
					var p: Vector3 = hit["position"]
					var t := Vector2(-(hit["normal"] as Vector3).y, (hit["normal"] as Vector3).dot(u)).normalized() * step * 0.6
					var m := Vector2((p - o).dot(u), h - (p.y - o.y))
					d.append("M%.2f %.2fL%.2f %.2f" % [m.x - t.x, m.y + t.y, m.x + t.x, m.y - t.y])
					a = p + (b - a).normalized() * 0.02
	var grid := ""
	for i in int(maxf(w, h) / 10.0) + 1:
		if i * 10.0 <= w:
			grid += "M%d 0V%.1f" % [i * 10, h]
		if i * 10.0 <= h:
			grid += "M0 %.1fH%.1f" % [h - i * 10.0, w]
	var f := FileAccess.open(out, FileAccess.WRITE)
	if f == null:
		push_error("stand_in_cliff: cannot write %s" % out)
		return
	f.store_string("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 %.1f %.1f\" width=\"%d\"><rect width=\"100%%\" height=\"100%%\" fill=\"#fff\"/><path d=\"%s\" stroke=\"#9bd\" stroke-width=\".05\" fill=\"none\"/><path d=\"%s\" stroke=\"#111\" stroke-width=\".14\" fill=\"none\"/></svg>\n" % [w, h, 1400, grid, "".join(d)])
	f.close()
	print("SECTION %.1f m long, %.1f m high, a line every ten metres: %d dashes in %s" % [w, h, d.size(), out])


## from every ten metres of the brink, x 100 to 800, a mirror three metres out and six over it: does its light reach `p` (page metres)? And if not, what it ends on.
## (The place has to lie open: give the top of a roof you mean to open, not the floor under it. Neither the cliff nor the present rooms are in the way here)
func _beam(p: Vector3) -> void:
	var space := get_world_3d().direct_space_state
	var clear: Array[int] = []
	var ends := {}
	for x in range(100, 801, 10):
		var f := (float(x) - 100.0) / 100.0
		var z := lerpf(BRINK[int(f)], BRINK[mini(int(f) + 1, BRINK.size() - 1)], f - floorf(f)) + 3.0
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(page(p), page(Vector3(x, 906.0, z))))
		if hit.is_empty():
			clear.append(x)
			continue
		var n := hit["collider"] as Node
		var name := "%s/%s" % [n.get_parent().name, n.name]
		ends[name] = int(ends.get(name, 0)) + 1
	print("BEAM to %s: %d of 71 places%s%s" % [p, clear.size(), "" if clear.is_empty() else ", x %s" % _runs(clear), "" if ends.is_empty() else "; the others end on %s" % ends])


static func _runs(xs: Array[int]) -> String:
	var out := PackedStringArray()
	var a := xs[0]
	for i in xs.size():
		if i == xs.size() - 1 or xs[i + 1] != xs[i] + 10:
			out.append("%d to %d" % [a, xs[i]])
			if i < xs.size() - 1:
				a = xs[i + 1]
	return ", ".join(out)


## the ground before the face, to walk in from: as the mount has laid it, a corner every eight metres. (No hill is taken out of the town's houses here)
func _floor_outside() -> void:
	const C := 8.0
	const NX := 161
	const NZ := 53
	var o := Vector2(-640.0, 24.0)
	var f := PackedFloat32Array()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in NZ:
		for i in NX:
			var h := float(sb.call("height_at", o.x + i * C, o.y + j * C)) - 0.15      # (under the plaza's own paving)
			f.append(h / C)
			st.add_vertex(Vector3(o.x + i * C, h, o.y + j * C))
	for j in NZ - 1:
		for i in NX - 1:
			var q := j * NX + i
			for n: int in [q, q + 1, q + NX, q + 1, q + NX + 1, q + NX]:
				st.add_index(n)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "Ground"
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.42, 0.36, 0.28)
	m.roughness = 0.95
	mi.material_override = m
	sb.add_child(mi)
	var sh := HeightMapShape3D.new()
	sh.map_width = NX
	sh.map_depth = NZ
	sh.map_data = f
	var cs := CollisionShape3D.new()
	cs.shape = sh
	cs.transform = Transform3D(Basis.from_scale(Vector3.ONE * C), Vector3(o.x + (NX - 1) * C * 0.5, 0.0, o.y + (NZ - 1) * C * 0.5))
	var body := StaticBody3D.new()
	body.name = "GroundBody"
	body.add_child(cs)
	sb.add_child(body)


func _views(path: String, dir: String, only: PackedStringArray) -> void:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not doc is Array:
		push_error("stand_in_cliff: no list of views in %s" % path)
		get_tree().quit(1)
		return
	for v: Dictionary in doc:
		if not only.is_empty() and not Array(only).any(func(o: String) -> bool: return str(v["name"]).begins_with(o)):
			continue
		var p := {}
		for k: String in ["eye", "at"]:
			var q := page(Vector3(float(v[k][0]), float(v[k][1]), float(v[k][2])))
			p[k] = [q.x, q.y, q.z]
		_batch_jobs.append({"out": "%s/%s.png" % [dir, v["name"]], "eye": p["eye"], "at": p["at"], "hour": float(v.get("hour", 16.0)), "wait": int(v.get("wait", WAIT))})
	if _batch_jobs.is_empty():
		push_error("stand_in_cliff: none of the views is called %s" % ", ".join(only))
		get_tree().quit(1)
		return
	ui.visible = false
	_next_batch_job()


func _process(dt: float) -> void:
	if cam == null or furniture == null:
		return
	if _batch_i >= 0:      # (the eye jumps from room to room: all that is within its reach at once, not a room a frame)
		rooms.call("_process", 0.5)
		furniture.call("update", furniture.to_local(cam.global_position), 0)
	_tick_shots_and_cam(dt, "Strongbow on a stand-in cliff", "")


func _physics_process(dt: float) -> void:
	if walker != null:
		_physics_step_walker(dt)


func _capture(out: String) -> void:
	super(out)
	var lit := 0
	for l: Node in find_children("*", "Light3D", true, false):
		if (l as Light3D).is_visible_in_tree() and (l as Light3D).light_energy > 0.001:
			lit += 1
	print("VIEW %s: %d draws, %.2f M triangles, %d lamps lit, %d rooms furnished" % [out.get_file().get_basename(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1.0e6, lit, (furniture.get("stood") as Dictionary).size()])


## how high the sun stands, and how far to the side of the face's outward way: 0 straight before it, minus to the right hand of who looks out (north), past 90 behind the rock
func _sun_before_the_face() -> void:
	var X := sb.transform.basis
	print("SUN the face looks to compass %d; height / side, by the hour" % roundi(fposmod(rad_to_deg(atan2(X.z.x, -X.z.z)), 360.0)))
	for d: Array in [[0, "equinox"], [90, "the high sun"], [182, "equinox"], [273, "the low sun"]]:
		sky.day = float(d[0])
		var row := ""
		for h in range(6, 20):
			sky.hour = float(h)
			sky._constants()
			sky._update()
			var s: Vector3 = sky.state["sunDir"]
			var q := X.inverse() * s
			row += "  %02d %d/%d" % [h, roundi(rad_to_deg(asin(clampf(s.y, -1.0, 1.0)))), roundi(rad_to_deg(atan2(q.x, q.z)))]
		print("SUN day %3d, %s:%s" % [d[0], d[1], row])
	var g: Vector3 = sky.state["giantDir"]
	print("SUN the giant hangs %d degrees up, compass %d" % [roundi(rad_to_deg(asin(g.y))), roundi(fposmod(rad_to_deg(atan2(g.x, -g.z)), 360.0))])
