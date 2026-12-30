extends Node3D
## The destruction yard (krator/destruct/PLAN.md): four real kit buildings of different materials in a row, a timber and
## thatch long shelter (islanders), a canvas ridge tent beside it (tents), a mud house (yuni) and a rendered stone house
## of two storeys (highlands-rustic), each a KDestructible on one KDestructWorld; and an Iziz centurion (vehicles/mechs).
##
##   godot --path godot res://destruct_yard.tscn -- [--scene=before|fire|blast|ram|door|post|rocket] [--t=<s>] [--until=falling]
##                                                  [--view=row|shelter|mud|stone|ram|door|post|launcher|holes] [--shot=<png>]
## rocket: a launch tube on a tripod 24 m off the stone house fires a rocket every 1.4 s at six points across its wall,
## both storeys and the gable (KDestructRockets: a 320 kPa warhead over 2 m where it strikes). The house is cut finer for
## it (1.25 m cells, 1.5 m bands), so each rocket holes the wall where it strikes and the stone over the hole spans it
## (KDestructParams.SPAN_M); one into a hole flies through to what stands behind. Live, a left click fires at the spot
## clicked (any building, or the ground), V switches between the launcher's view and the wall's, R builds the yard again.
## door: a charge at the stone house's front door; the wall chunk it stands in goes, and the kit door falls with it onto
## the steps. post: the shelter's corner frame (posts and rails) thrown out of it, resting on its real points.
## fire: a torch to the shelter's thatch at 0 s; blast: an Ancient charge (400 kPa, 4 m) at the stone house's front and a
## frag (70 kPa, 7.5 m) at the shelter's; ram: the centurion at a run into the mud house's front wall. The world is stepped
## to --t (0.1 s steps), then on until something is falling with --until=falling, then the picture.

const KITS := ["islanders", "tents", "yuni", "highlands-rustic"]
const ROW := [
	["islanders:ie-shelter-long#0", Vector3(-8.0, 0.0, 0.0), "shelter"],
	["tents:tn-ridge-s#0", Vector3(-21.0, 0.0, 0.0), "tent"],
	["yuni:poor_mud_house#0", Vector3(9.0, 0.0, 0.0), "mud"],
	["highlands-rustic:hl_rus_wynd_house_a#0", Vector3(27.0, 0.0, 0.0), "stone"],
]
const MECH := "mechs:iz_centurion#0"

var dw: KDestructWorld = null
var hazards: KHazardSet = null
var fx: KCombatFx = null
var cam: Camera3D = null
var mech: Node3D = null
var mech_mass := 0.0
var mech_size := Vector3.ONE
var mech_speed := 0.0
var mech_goal_z := 0.0
var t := 0.0
var doors: Dictionary = {}       # the buildings' kit doors (KratorKitDoors)
var door_ents: Dictionary = {}   # building id -> its door entries
var _args := {}
var _shot_frames := -1
var _post: Array = []            # the post scene's [building, chunk index, its way out]
var rockets: KDestructRockets = null
var launcher: Node3D = null
var _aims: Array = []            # the rocket scene's marks on the wall (world), fired in turn
var _next_fire := 0.0
var _clicked := false            # a click takes over from the volley
var _rview := "launcher"
const ROCKET_EVERY := 1.4
const ROCKET_CUT := {"cell": 1.25, "band": 1.5}
const ROCKET_MARKS := [Vector2(-2.7, 2.2), Vector2(-0.2, 2.2), Vector2(2.3, 2.2), Vector2(-1.5, 5.2), Vector2(1.0, 5.2), Vector2(-0.2, 8.2)]


func _arg(k: String, d: String = "") -> String:
	return String(_args.get(k, d))


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			_args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	KDestructParams.on = true            # (the yard opts in to destruction)
	_stage()
	hazards = KHazardSet.new()
	add_child(hazards)
	fx = KCombatFx.new()
	add_child(fx)
	dw = KDestructWorld.new()
	dw.name = "Destruct"
	add_child(dw)
	dw.hazards = hazards
	doors = KratorKitDoors.create_rig(self, "Doors")
	var city := KratorMultikitCity.new()
	for r: Array in ROW:
		city.only_protos[String(r[0])] = true
	for k: String in KITS:
		city.ensure_kit(k)
	for r: Array in ROW:
		if not city.protos.has(String(r[0])):
			push_warning("destruct_yard: %s not in the packs (link godot/data/kits)" % r[0])
			continue
		var b := KDestructible.new()
		b.name = String(r[2])
		dw.add_child(b)
		var o := {"id": String(r[2]), "xf": Transform3D(Basis(), r[1]), "collide": true}
		if _arg("scene") == "rocket" and String(r[2]) == "stone":
			# the rockets' target cut finer (1.25 m cells, 1.5 m bands): a hole the size of a window, not a 2.5 m panel
			o["cut"] = ROCKET_CUT
		b.take(String(r[0]), city.protos[String(r[0])], o, hazards)
		dw.buildings.append(b)
		# its kit doors, tied to the wall chunks they stand in (they fall with them)
		var ents := KratorKitDoors.add_building_doors(doors, {"id": b.id, "transform": b.transform, "lighting": (b.cut["meta"] as Dictionary).get("lighting", {}),
			"kit_id": String(r[0]).get_slice(":", 0)}, true)
		b.attach_doors(doors, ents)
		door_ents[b.id] = ents
	var scene := _arg("scene", "before")
	match scene:
		"fire":
			var sh := dw.by_id("shelter")
			for i in sh.chunks.size():
				if String(sh.chunks[i]["burn_cls"]) == "thatch" and String(sh.chunks[i]["phase"]) == "roof":
					sh.ignite(sh.transform * (sh.chunks[i]["aabb"] as AABB).get_center(), 0.6)
					break
		"blast":
			var st := dw.by_id("stone")
			var at := st.position + Vector3(0.0, 0.8, _front_z(st) - 1.2)
			dw.blast(at, 4.0, 400.0)
			fx.blast(at, 4.0, 3.0, "explosive")
			var sh2 := dw.by_id("shelter")
			var at2 := sh2.position + Vector3(2.0, 0.8, _front_z(sh2) - 2.0)
			dw.blast(at2, 7.5, 70.0)
			fx.blast(at2, 3.0, 3.0, "frag")
		"ram":
			_mech()
		"door":
			# a charge (400 kPa, 2.5 m) a metre out from the stone house's front door: the wall it stands in goes, and the
			# door with it
			var sd := dw.by_id("stone")
			var de: Array = door_ents.get("stone", [])
			if not de.is_empty():
				var rec: Dictionary = (de[0] as Dictionary)["rec"]
				var p0: Array = rec["p0"]
				var yaw := float(rec["yaw"])
				var at3 := Vector3(float(p0[0]), 0.6, float(p0[2])) + Vector3(sin(yaw), 0.0, cos(yaw)) * 1.0
				sd.door_fell.connect(func(did: String, cid: String): print("destruct_yard: door %s falls with %s" % [did, cid]))
				dw.blast(at3, 2.5, 400.0)
				fx.blast(at3, 2.5, 3.0, "explosive")
		"post":
			# the shelter's corner frame (its posts and rails, wall:-3:1:0) broken out of the building and thrown clear: it
			# rests on its real points (a post's foot), not on its box laid flat
			var sp := dw.by_id("shelter")
			for i in sp.chunks.size():
				if String(sp.chunks[i]["key"]) == "wall:-3:1:0":
					var c := (sp.chunks[i]["aabb"] as AABB).get_center()
					var out := Vector3(c.x, 0.0, c.z).normalized()
					sp._break(i, "shot", out * 2.6 + Vector3(0.0, 1.5, 0.0))
					_post = [sp, i, out]
		"rocket":
			_rockets()
	var T := float(_arg("t", "0"))
	# (fast-forwarded with no frames: the landing dust would all hang in the picture at once)
	for b: KDestructible in dw.buildings:
		b.dust_on = false
	while t < T - 2.5:
		_tick(0.1)
	for b: KDestructible in dw.buildings:
		b.dust_on = true
	while t < T:
		_tick(0.1)
	if _arg("until") == "falling":
		var guard := 0
		while guard < 1200 and not dw.buildings.any(func(b): return not (b as KDestructible).is_settled()):
			_tick(0.1)
			guard += 1
		# a moment into the fall
		for k in 4:
			_tick(0.1)
	_view(_arg("view", "launcher" if scene == "rocket" else "row"))
	if rockets != null:
		print("destruct_yard: %d rockets fired, %d struck: %s" % [rockets.fired, rockets.strikes.size(), str(rockets.strikes.map(func(s): return "%s %s %d broke" % [s["building"] if s["building"] != "" else "ground", str((s["at"] as Vector3).snappedf(0.1)), (s["broke"] as Array).size()]))])
		if not _args.has("shot"):
			_hud()
	print("destruct_yard: scene %s at %.1f s; %s" % [scene, t, str(dw.buildings.map(func(b): return "%s %d/%d standing, %d burning%s" % [b.id, b.standing_count(), b.chunks.size(), b.burning_count(), " DOWN" if b.down else ""]))])
	for e_v: Variant in door_ents.get("stone", []):
		var dn := (e_v as Dictionary)["node"] as Node3D
		var lf: Array = (e_v as Dictionary)["leaf_nodes"]
		print("destruct_yard: door %s %s, its leaf at %s, under %s, visible %s" % [(e_v as Dictionary)["id"], "fallen" if bool((e_v as Dictionary).get("broken", false)) else "in place",
			str((lf[0] as Node3D).global_position.snappedf(0.01)) if not lf.is_empty() else "-", dn.get_parent().name, str(dn.is_visible_in_tree())])
	if _args.has("shot"):
		_shot_frames = 90


func _front_z(b: KDestructible) -> float:
	var z := INF
	for ch: Dictionary in b.chunks:
		if String(ch["phase"]) == "wall" and float(ch["area"]) > 0.5 and (ch["aabb"] as AABB).position.y < b.lo_y + 1.0:
			z = minf(z, (ch["aabb"] as AABB).position.z)
	return z


func _mech() -> void:
	var vl := KratorVehiclesLoader.new()
	vl.only_protos[MECH] = true
	if not vl.ensure_collection("mechs") or not vl.protos.has(MECH):
		push_warning("destruct_yard: no %s (link godot/data/vehicles/mechs.glb)" % MECH)
		return
	var P: Dictionary = vl.protos[MECH]
	mech = Node3D.new()
	mech.name = "Centurion"
	for s_v: Variant in P["surfaces"]:
		var mi := MeshInstance3D.new()
		mi.mesh = (s_v as Dictionary)["array_mesh"]
		mech.add_child(mi)
	var meta: Dictionary = P["meta"]
	mech_size = Vector3(float(meta.get("w", 4.0)), float(meta.get("h", 7.0)), float(meta.get("d", 4.0)))
	mech_mass = KDestructParams.body_mass(mech_size)
	var mud := dw.by_id("mud")
	mech.position = mud.position + Vector3(0.0, 0.0, _front_z(mud) - 9.0)
	mech_goal_z = mud.position.z + 1.0
	mech_speed = KMechBody.RUN
	add_child(mech)
	print("destruct_yard: the centurion, %.1f x %.1f x %.1f m, %.0f kg (by its box), at %.1f m/s" % [mech_size.x, mech_size.y, mech_size.z, mech_mass, mech_speed])


## the rocket scene: the launcher 24 m off the stone house's -z wall, a little to one side, and the marks across the
## wall's two storeys (aimed through the wall, so a rocket into a hole goes on in)
func _rockets() -> void:
	var sb := dw.by_id("stone")
	if sb == null:
		return
	rockets = KDestructRockets.new()
	rockets.name = "Rockets"
	add_child(rockets)
	rockets.dw = dw
	rockets.fx = fx
	rockets.struck.connect(func(at: Vector3, bid: String, broke: Array) -> void:
		print("destruct_yard: %.1f s a rocket strikes %s at %s, %d pieces broken" % [t, bid if bid != "" else ("the ground" if at.y < 0.3 else "nothing (an air burst at its range)"), str(at.snappedf(0.1)), broke.size()]))
	var fz := _front_z(sb)
	# three low, two high between them, one in the gable, each in the middle of a cell of the cut with a cell standing
	# between it and the next, so each makes a hole of its own
	var centre := sb.to_global(Vector3(0.0, 2.6, fz))
	launcher = KDestructRockets.make_launcher(centre + Vector3(6.0, -centre.y, -24.0), centre)
	add_child(launcher)
	var pivot := launcher.position + Vector3(0.0, 1.15, 0.0)
	var cs := float(sb.cut.get("cell", KDestructCut.CELL))
	for a: Vector2 in ROCKET_MARKS:
		# a mark the launcher's line meets the wall at (not a window's opening): the cell, else one beside it
		for k: int in [0, -1, 1, -2, 2]:
			var m := _cell_middle(sb, a + Vector2(k * cs, 0.0))
			var mark := sb.to_global(Vector3(m.x, m.y, fz + 0.5))
			var h := sb.ray(pivot, mark + (mark - pivot).normalized() * 0.5)
			if bool(h["hit"]) and absf(sb.to_local(h["at"]).z - fz) < 0.6:
				_aims.append(mark)
				break
	_next_fire = 0.5


## the middle of the cut's cell (x across the wall, y up) that holds `a` (local)
static func _cell_middle(b: KDestructible, a: Vector2) -> Vector2:
	var org: Vector2 = b.cut.get("org", Vector2.ZERO)
	var cs := float(b.cut.get("cell", KDestructCut.CELL))
	var bd := float(ROCKET_CUT["band"])
	return Vector2(org.x + (floor((a.x - org.x) / cs) + 0.5) * cs, (floor(a.y / bd) + 0.5) * bd)


## the tube turned to `mark`; returns its mouth
func _aim(mark: Vector3) -> Vector3:
	var a := launcher.get_node("Aim") as Node3D
	var pivot := launcher.position + a.position
	var dir := (mark - pivot).normalized()
	a.basis = Basis.looking_at(dir, Vector3.UP)
	return pivot + a.basis * (a.get_node("Muzzle") as Node3D).position   # (the tube's mouth)


func _fire_at(mark: Vector3) -> void:
	var mouth := _aim(mark)
	rockets.fire(mouth, mark)
	fx.muzzle(mouth, mark - mouth, "launcher")
	fx.spark(mouth, Color(1.0, 0.7, 0.35))


func _tick(dt: float) -> void:
	t += dt
	if rockets != null:
		if not _clicked and not _aims.is_empty() and rockets.fired < _aims.size() and t >= _next_fire:
			_fire_at(_aims[rockets.fired % _aims.size()])
			_next_fire += ROCKET_EVERY
		rockets.step(dt)
	if mech != null and mech_speed > 0.0 and mech.position.z < mech_goal_z:
		var r := dw.ram(mech.position, Vector3(0.0, 0.0, 1.0), mech_mass, mech_speed, mech_size.x * 0.5, mech_size.y, mech_speed * dt + 0.3)
		if bool(r["hit"]) and not (r["broke"] as Array).is_empty():
			print("destruct_yard: %.1f s the centurion breaks %d chunks, %.2f -> %.2f m/s" % [t, (r["broke"] as Array).size(), mech_speed, float(r["speed"])])
		mech_speed = float(r["speed"])
		if bool(r["stopped"]):
			print("destruct_yard: %.1f s the centurion stops at the wall" % t)
			mech_speed = 0.0
		else:
			# its drive takes it back up to a run
			mech_speed = minf(KMechBody.RUN, mech_speed + 1.0 * dt)
			mech.position.z += mech_speed * dt
	dw.step(dt)
	hazards.step(dt)
	fx.step(dt)


func _stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.32, 0.5, 0.78)
	sm.sky_horizon_color = Color(0.72, 0.76, 0.8)
	sm.ground_bottom_color = Color(0.3, 0.27, 0.22)
	sm.ground_horizon_color = Color(0.62, 0.6, 0.55)
	sky.sky_material = sm
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.8
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.75, -0.55, 0.0)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(240.0, 240.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.32, 0.25)
	gm.roughness = 0.95
	ground.material_override = gm
	ground.position.y = -0.02
	add_child(ground)
	cam = Camera3D.new()
	cam.far = 1000.0
	cam.fov = 55.0
	add_child(cam)
	cam.make_current()


func _view(v: String) -> void:
	match v:
		"shelter":
			cam.position = Vector3(-8.0, 7.0, -22.0)
			cam.look_at(Vector3(-10.0, 2.5, 0.0))
		"mud":
			cam.position = Vector3(15.0, 6.0, -19.0)
			cam.look_at(Vector3(9.0, 2.0, -1.0))
		"stone":
			cam.position = Vector3(33.0, 7.0, -21.0)
			cam.look_at(Vector3(27.0, 4.0, 0.0))
		"ram":
			cam.position = Vector3(20.0, 7.5, -20.0)
			cam.look_at(Vector3(9.0, 3.0, -2.0))
		"door":
			# the stone house's front (its +z side), from the south east
			cam.position = Vector3(31.0, 3.2, 13.5)
			cam.look_at(Vector3(25.6, 1.2, 4.0))
		"post":
			# the fallen frame where it lies, from further out and a little above
			if not _post.is_empty():
				var b := _post[0] as KDestructible
				var pv := ((b.st[int(_post[1])]["node"] as Node3D).get_parent() as Node3D)
				var at := b.transform * pv.position
				var out: Vector3 = _post[2]
				cam.position = at + out * 4.2 + Vector3(out.z, 0.0, -out.x) * 2.4 + Vector3(0.0, 2.6, 0.0)
				cam.look_at(at + Vector3(0.0, 0.3, 0.0))
				print("destruct_yard: the frame lies at %s, its pivot turned %s" % [str(at.snappedf(0.01)), str(pv.basis.get_euler().snappedf(0.01))])
		"launcher":
			# over the launcher's shoulder, the wall it is aimed at down the line of fire
			if launcher != null:
				var lp := launcher.position
				var to_wall := (dw.by_id("stone").position + Vector3(0.0, 0.0, _front_z(dw.by_id("stone")))) - lp
				to_wall.y = 0.0
				to_wall = to_wall.normalized()
				var right := Vector3(-to_wall.z, 0.0, to_wall.x)
				cam.position = lp - to_wall * 7.0 + right * 4.5 + Vector3(0.0, 4.2, 0.0)
				cam.look_at(lp + to_wall * 15.0 + Vector3(0.0, 1.6, 0.0))
				_rview = "launcher"
		"holes":
			# the struck wall from 13 m off and to one side
			if not _aims.is_empty():
				var sb := dw.by_id("stone")
				var wc := sb.to_global(Vector3(0.0, 2.6, _front_z(sb)))
				cam.position = wc + Vector3(-7.0, 2.2, -11.0)
				cam.look_at(wc + Vector3(0.0, 0.2, 0.0))
				_rview = "holes"
		_:
			cam.position = Vector3(2.0, 22.0, -46.0)
			cam.look_at(Vector3(3.0, 2.0, 0.0))


func _hud() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	var lb := Label.new()
	lb.text = "Left click: fire a rocket at that spot    V: switch view    R: build the yard again"
	lb.position = Vector2(16, 12)
	lb.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	lb.add_theme_constant_override("shadow_offset_x", 1)
	lb.add_theme_constant_override("shadow_offset_y", 1)
	cl.add_child(lb)


func _unhandled_input(e: InputEvent) -> void:
	if rockets == null or _shot_frames >= 0:
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mp := (e as InputEventMouseButton).position
		var a := cam.project_ray_origin(mp)
		var b := a + cam.project_ray_normal(mp) * 300.0
		var best := {"hit": false, "t": INF}
		for bd: KDestructible in dw.buildings:
			var h := bd.ray(a, b)
			if bool(h["hit"]) and float(h["t"]) < float(best["t"]):
				best = h
		var mark: Vector3
		if bool(best["hit"]):
			mark = best["at"]
		else:
			var g: Variant = Plane(Vector3.UP, 0.0).intersects_segment(a, b)
			if g == null:
				return
			mark = g
		_clicked = true
		# aimed a little past the spot, so it strikes the face there and not short of it
		_fire_at(mark + (mark - launcher.position).normalized() * 0.3)
	elif e is InputEventKey and (e as InputEventKey).pressed and not (e as InputEventKey).echo:
		match (e as InputEventKey).keycode:
			KEY_V:
				_view("holes" if _rview == "launcher" else "launcher")
			KEY_R:
				get_tree().reload_current_scene()


func _process(dt: float) -> void:
	if _shot_frames < 0:
		_tick(minf(dt, 0.05))
		return
	# the particles and the light settle over a second and a half of frames; the world itself holds
	fx.step(1.0 / 60.0)
	_shot_frames -= 1
	if _shot_frames == 0:
		var img := get_viewport().get_texture().get_image()
		img.save_png(_arg("shot"))
		print("destruct_yard: wrote %s" % _arg("shot"))
		get_tree().quit()
