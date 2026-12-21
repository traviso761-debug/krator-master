extends Node3D
## Mycelia (`res://mycelia.tscn`): the Rift as a fungal, glowing forest, a standalone station of the Rift's size on the
## Rift maze station's ground (godot/mycelia/PLAN.md; asset pack 3). Built in code from `mycelia/`: the ground and its
## glow pools, the species (`my_species.gd`) placed by rule (`my_place.gd`) as MultiMeshes in 55 m tiles (small
## species fade out past their range), short lights at the biggest glowers, spore motes, and the night look cloned
## from the Rift's (`rift/rf_station_look.gd` section 4: fog with no emission, the glow from the plants' own surfaces).
##
##   godot --path godot res://mycelia.tscn -- [--hour=1.5] [--view=giant] [--shots=<dir>] [--quit]
##   views: giant, grove, rim, overview  (--shots writes every view, then quits)

const MyMesh := preload("res://mycelia/my_mesh.gd")
const MySpecies := preload("res://mycelia/my_species.gd")
const MyGround := preload("res://mycelia/my_ground.gd")
const MyPlace := preload("res://mycelia/my_place.gd")
const MyGrass := preload("res://mycelia/my_grass.gd")

const TILE := 55.0
## Past this distance a tile of a small species is not drawn (m); trees and vents are always drawn.
const RANGE := {"mushroom_troop": 70.0, "cup_cluster": 60.0, "antler_fungus": 70.0, "candle_cluster": 90.0,
		"coral_fungus": 80.0, "puffball_cluster": 90.0, "glow_moss_mat": 140.0, "shelf_bracket": 120.0,
		"lantern_stalk": 160.0, "inkcap_column": 140.0, "thread_veil": 200.0, "shelf_stump": 160.0,
		"lamp_cap": 160.0, "glow_cluster": 90.0, "gold_pins": 60.0, "trumpet_cluster": 80.0, "teal_cushion": 90.0,
		"tube_shrub": 90.0, "cushion_sponge": 100.0, "hyphal_tuft": 70.0, "feather_fungus": 90.0, "spore_bracken": 110.0}
const MAX_LIGHTS := 64

var hour := 1.5
var ground: RefCounted
var records: Array = []
var forms := {}        # "id|form" -> made species
var views := {}        # name -> [pos, target]
var env: Environment
var sun: DirectionalLight3D
var cam: Camera3D
var _shots_dir := ""
var _view := "giant"
var _quit := false
var _frame := 0
var _shot_queue: Array = []


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--hour="):
			hour = float(a.get_slice("=", 1))
		elif a.begins_with("--view="):
			_view = a.get_slice("=", 1)
		elif a.begins_with("--shots="):
			_shots_dir = a.get_slice("=", 1)
		elif a == "--quit":
			_quit = true
	var t0 := Time.get_ticks_msec()
	_build_ground()
	_build_flora()
	_build_grass()
	_build_lights()
	_build_spores()
	_build_look()
	_build_views()
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.far = 3000.0
	add_child(cam)
	_go(_view)
	print("mycelia: built in %d ms: %d plants of %d species, %d grass tufts, %d lights; hour %.1f" % [
			Time.get_ticks_msec() - t0, records.size(), MyPlace.counts(records).size(), _tufts, _light_count, hour])
	if _shots_dir != "":
		DirAccess.make_dir_recursive_absolute(_shots_dir)
		_shot_queue = ["giant", "grove", "chalice", "coral", "sward", "rim", "overview"]


var _light_count := 0


func _process(_dt: float) -> void:
	_frame += 1
	if _shot_queue.is_empty():
		if _quit and _frame > 30:
			get_tree().quit(0)
		return
	# each view: set on its first frame, shot on its 20th (particles and the glow settle)
	if _frame == 1:
		_go(String(_shot_queue[0]))
	elif _frame == 20:
		var name_v: String = _shot_queue.pop_front()
		var img := get_viewport().get_texture().get_image()
		var path := _shots_dir.path_join("mycelia_%s_h%02d.png" % [name_v, int(hour)])
		img.save_png(path)
		print("mycelia: shot ", path)
		_frame = 0
		if _shot_queue.is_empty():
			get_tree().quit(0)


# ------------------------------------------------------------------------------------------------------------------

func _build_ground() -> void:
	ground = MyGround.new()
	ground.call("load_grid")
	var mi := MeshInstance3D.new()
	mi.name = "Ground"
	mi.mesh = ground.call("build_mesh")
	var sm := ShaderMaterial.new()
	sm.shader = load("res://mycelia/my_ground.gdshader")
	sm.set_shader_parameter("rock_alb", MyMesh.tex("rock.lichen.ledges", "albedo"))
	sm.set_shader_parameter("flat_alb", MyMesh.tex("ground.mycelium.pale", "albedo"))
	sm.set_shader_parameter("gold_alb", MyMesh.tex("ground.mycelium.gold", "albedo"))
	mi.material_override = sm
	add_child(mi)
	var pool: ArrayMesh = ground.call("build_pool_mesh")
	if pool != null:
		var pm := MeshInstance3D.new()
		pm.name = "GlowPools"
		pm.mesh = pool
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("#06171a")
		m.roughness = 0.06
		m.metallic_specular = 0.6
		pm.material_override = m
		add_child(pm)


func _made(id: String, form: int) -> Dictionary:
	var key := "%s|%d" % [id, form]
	if not forms.has(key):
		forms[key] = MySpecies.make(id, form, form)
	return forms[key]


func _build_flora() -> void:
	records = MyPlace.place(ground, MySpecies.SPECIES)
	var groups := {}
	for r: Dictionary in records:
		var p: Vector3 = r["pos"]
		var tx := int(floor((p.x - float(ground.get("x0"))) / TILE))
		var tz := int(floor((p.z - float(ground.get("z0"))) / TILE))
		var key := "%s|%d|%d|%d" % [r["id"], r["form"], tx, tz]
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(r)
	var root := Node3D.new()
	root.name = "Flora"
	add_child(root)
	var keys: Array = groups.keys()
	keys.sort()
	for key: String in keys:
		var parts := key.split("|")
		var made := _made(parts[0], int(parts[1]))
		var list: Array = groups[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = made["mesh"]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, MyPlace.xform(list[i]))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = key.replace("|", "_")
		mmi.multimesh = mm
		if RANGE.has(parts[0]):
			mmi.visibility_range_end = float(RANGE[parts[0]]) + TILE * 0.7
			mmi.visibility_range_end_margin = 12.0
			mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		root.add_child(mmi)


## The sward of mycelial grass (my_grass.gd): one MultiMesh per tuft variant and 20 m tile, drawn within REACH of
## the camera and faded out there; no shadows cast (the sward is too fine to shade the ground it stands on).
var _tufts := 0


func _build_grass() -> void:
	var sw: Dictionary = MyGrass.place(ground, records)
	_tufts = int(sw["count"])
	var made := {}
	var root := Node3D.new()
	root.name = "Sward"
	add_child(root)
	var tiles: Dictionary = sw["tiles"]
	var keys: Array = tiles.keys()
	keys.sort()
	for key: String in keys:
		var v := int(key.get_slice("|", 0))
		if not made.has(v):
			made[v] = MyGrass.tuft(v)["mesh"]
		var list: Array = tiles[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = made[v]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "sward_" + key.replace("|", "_")
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = MyGrass.REACH + MyGrass.TILE * 0.7
		mmi.visibility_range_end_margin = 8.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		root.add_child(mmi)


## Short warm-or-cold lights at the brightest glowers (no shadows, faded with distance): the glow lights the ground and
## the stalks round it (the biomes reference, 10).
func _build_lights() -> void:
	var cands: Array = []
	for r: Dictionary in records:
		var made := _made(r["id"], r["form"])
		var xf := MyPlace.xform(r)
		for g: Dictionary in made["glows"]:
			cands.append({"at": xf * (g["at"] as Vector3), "colour": g["colour"],
					"w": float(g["energy"]) * float(r["s"])})
	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["w"]) > float(b["w"]))
	var kept: Array = []
	var root := Node3D.new()
	root.name = "GlowLights"
	add_child(root)
	for c: Dictionary in cands:
		if kept.size() >= MAX_LIGHTS:
			break
		var at: Vector3 = c["at"]
		var near := false
		for k: Vector3 in kept:
			if k.distance_to(at) < 14.0:
				near = true
				break
		if near:
			continue
		kept.append(at)
		var o := OmniLight3D.new()
		o.position = at
		o.light_color = (c["colour"] as Color).linear_to_srgb()
		o.omni_range = 5.0 + 7.0 * minf(1.5, float(c["w"]))
		o.set_meta("base_energy", 0.6 + 0.9 * minf(1.5, float(c["w"])))
		o.shadow_enabled = false
		o.distance_fade_enabled = true
		o.distance_fade_begin = 90.0
		o.distance_fade_length = 40.0
		root.add_child(o)
	_light_count = kept.size()


## A soft round puff (alpha falls off from the middle), so no mote draws as a square (the biomes reference, 13).
static func _puff() -> ImageTexture:
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for j in n:
		for i in n:
			var dx := (float(i) + 0.5) / float(n) * 2.0 - 1.0
			var dy := (float(j) + 0.5) / float(n) * 2.0 - 1.0
			var a := clampf(pow(maxf(0.0, 1.0 - (dx * dx + dy * dy)), 2.35), 0.0, 1.0)
			img.set_pixel(i, j, Color(1, 1, 1, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _spore_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.albedo_texture = _puff()
	return m


func _spore_process(colours: Array, speed: float, box: Vector3) -> ParticleProcessMaterial:
	var p := ParticleProcessMaterial.new()
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	p.emission_box_extents = box
	p.direction = Vector3(0, 1, 0)
	p.spread = 35.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, 0.02, 0)
	p.turbulence_enabled = true
	p.turbulence_noise_strength = 0.6
	p.turbulence_noise_scale = 6.0
	p.scale_min = 0.6
	p.scale_max = 1.4
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.15, 0.8, 1.0])
	var c0: Color = colours[0]
	var c1: Color = colours[colours.size() - 1]
	grad.colors = PackedColorArray([Color(c0, 0.0), Color(c0, 0.9), Color(c1, 0.7), Color(c1, 0.0)])
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	p.color_ramp = gt
	return p


func _build_spores() -> void:
	var mat := _spore_material()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.07, 0.07)
	quad.material = mat
	# a drifting field of motes through the canyons
	var field := GPUParticles3D.new()
	field.name = "SporeField"
	field.amount = 5000
	field.lifetime = 14.0
	field.preprocess = 14.0
	field.draw_pass_1 = quad
	field.process_material = _spore_process([Color("#7ff7ff"), Color("#c9ff7a")], 0.25, Vector3(210, 14, 210))
	field.position = Vector3(0, -20, 0)
	field.visibility_aabb = AABB(Vector3(-230, -30, -230), Vector3(460, 70, 460))
	add_child(field)
	# a plume from every vent's mouth
	var vquad := QuadMesh.new()
	vquad.size = Vector2(0.12, 0.12)
	vquad.material = mat
	for r: Dictionary in records:
		if r["id"] != "spore_vent":
			continue
		var made := _made(r["id"], r["form"])
		var vp := GPUParticles3D.new()
		vp.amount = 160
		vp.lifetime = 9.0
		vp.preprocess = 9.0
		vp.draw_pass_1 = vquad
		vp.process_material = _spore_process([Color("#e2c4ff"), Color("#9b6bff")], 0.9, Vector3(0.25, 0.1, 0.25))
		vp.position = MyPlace.xform(r) * (made["vent"] as Vector3)
		vp.visibility_aabb = AABB(Vector3(-8, -2, -8), Vector3(16, 30, 16))
		add_child(vp)


## How deep into the night the hour is: 1 from 22:00 to 04:00, 0 from 08:00 to 17:00, ramped between.
static func night_k(hr: float) -> float:
	var h := fposmod(hr, 24.0)
	if h >= 22.0 or h <= 4.0:
		return 1.0
	if h > 4.0 and h < 8.0:
		return 1.0 - (h - 4.0) / 4.0
	if h > 17.0 and h < 22.0:
		return (h - 17.0) / 5.0
	return 0.0


func _build_look() -> void:
	var nk := night_k(hour)
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color("#3b6ea8").lerp(Color("#040812"), nk)
	psm.sky_horizon_color = Color("#a9c2d8").lerp(Color("#132233"), nk)
	psm.ground_horizon_color = Color("#6a6458").lerp(Color("#0c1014"), nk)
	psm.ground_bottom_color = Color("#2a2620").lerp(Color("#030405"), nk)
	psm.sun_angle_max = 8.0
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	# the giant's skylight: a navigable night (the biomes reference, 10)
	env.ambient_light_color = Color("#9fb4d8").lerp(Color("#3a4a6e"), nk)
	env.ambient_light_energy = lerpf(0.55, 0.32, nk)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.glow_enabled = true
	env.glow_intensity = lerpf(0.35, 0.9, nk)
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 0.9
	env.set_glow_level(2, 1.0)
	env.set_glow_level(3, 0.8)
	env.set_glow_level(4, 0.5)
	env.fog_enabled = true
	env.fog_light_color = Color("#8aa0b4").lerp(Color("#0b1a20"), nk)
	env.fog_density = lerpf(0.0012, 0.0055, nk)
	env.fog_aerial_perspective = 0.3
	env.volumetric_fog_enabled = false
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.name = "Skylight"
	sun.rotation_degrees = Vector3(-52.0, 28.0, 0.0)
	sun.light_color = Color("#fff1dc").lerp(Color("#9fb0d6"), nk)
	sun.light_energy = lerpf(1.1, 0.22, nk)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 260.0
	add_child(sun)
	# the glow grows with the night: every glow material and light at its share
	var share := 0.3 + 0.7 * nk
	for m: Variant in MyMesh._mat_cache.values():
		var sm := m as StandardMaterial3D
		if sm != null and sm.emission_enabled:
			if not sm.has_meta("base_energy"):
				sm.set_meta("base_energy", sm.emission_energy_multiplier)
			sm.emission_energy_multiplier = float(sm.get_meta("base_energy")) * share
	for o: Node in get_node("GlowLights").get_children():
		(o as OmniLight3D).light_energy = float(o.get_meta("base_energy")) * share


# ------------------------------------------------------------------------------------------------------------------
# Views: each set on the drawn ground, 1.6 m or more above it and clear of every plant's footprint
# ------------------------------------------------------------------------------------------------------------------

func _clear_spot(p: Vector3, need := 1.5) -> bool:
	for r: Dictionary in records:
		var q: Vector3 = r["pos"]
		var rad: float = float(MySpecies.SPECIES[r["id"]]["radius"]) * float(r["s"])
		# a rim veil hangs below its anchor: keep 4 m from it whatever the height
		if r["id"] == "thread_veil":
			if Vector2(q.x - p.x, q.z - p.z).length() < 4.0:
				return false
			continue
		# a tree's whole crown (its threads hang from the rims), half of anything else
		var keep := rad if int(MySpecies.SPECIES[r["id"]]["forms"]) == 5 else rad * 0.5
		if Vector2(q.x - p.x, q.z - p.z).length() < keep + need and q.y < p.y + 3.0:
			return false
	return true


func _eye(x: float, z: float, up := 1.7) -> Vector3:
	return Vector3(x, float(ground.call("height_at", x, z)) + up, z)


func _first(id: String, best_form := true) -> Dictionary:
	var pick: Dictionary = {}
	for r: Dictionary in records:
		if r["id"] != id:
			continue
		var p: Vector3 = r["pos"]
		if pick.is_empty() or (best_form and int(r["form"]) > int(pick["form"])) \
				or (int(r["form"]) == int(pick["form"]) and p.length() < (pick["pos"] as Vector3).length()):
			pick = r
	return pick


## A spot `dist` from `target` at eye height, turned about it until clear and above the ground on the way.
func _stand(target: Vector3, dist: float, up := 1.7, look_up := 5.0) -> Vector3:
	for dk: float in [1.0, 1.3, 0.75, 1.6]:
		for k in 24:
			var a := TAU * float(k) / 24.0
			var p := _eye(target.x + cos(a) * dist * dk, target.z + sin(a) * dist * dk, up)
			if not ground.call("inside", p.x, p.z, 4.0):
				continue
			if absf(p.y - up - target.y) > 6.0:
				continue
			if _clear_spot(p) and _sees(p, target + Vector3(0, look_up, 0), target):
				return p
	return Vector3.INF


## A view of a grown specimen of `id` (stage 3 or more, the oldest first) from `dist` away that passes _stand.
func _view_of(id: String, dist: float, look_up: float, min_form := 3) -> Array:
	var cands: Array = records.filter(func(r: Dictionary) -> bool: return r["id"] == id and int(r["form"]) >= min_form)
	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["form"]) > int(b["form"]) or (int(a["form"]) == int(b["form"])
				and (a["pos"] as Vector3).length() < (b["pos"] as Vector3).length()))
	for c: Dictionary in cands.slice(0, 40):
		var at: Vector3 = c["pos"]
		var p := _stand(at, dist, 1.7 if min_form >= 3 else 1.1, look_up)
		if p != Vector3.INF:
			return [p, at + Vector3(0, look_up, 0)]
	return []


## The camera's ray to what it looks at is clear: the drawn ground stays below it (a canyon wall or a mesa edge
## between them is a dark frame), the ground round the camera is at least 0.8 m below the lens, and no tree's trunk
## stands across the ray (any tree but the one looked at).
func _sees(p: Vector3, look: Vector3, subject: Vector3) -> bool:
	for k in 8:
		var a := TAU * float(k) / 8.0
		if float(ground.call("height_at", p.x + cos(a) * 2.5, p.z + sin(a) * 2.5)) > p.y - 0.8:
			return false
	var steps := 32
	for i in range(1, steps):
		var q := p.lerp(look, float(i) / float(steps))
		if float(ground.call("height_at", q.x, q.z)) > q.y - 0.3:
			return false
	for r: Dictionary in records:
		if int(MySpecies.SPECIES[r["id"]]["forms"]) != 5:
			continue
		var b: Vector3 = r["pos"]
		if Vector2(b.x - subject.x, b.z - subject.z).length() < 0.5:
			continue
		if Vector2(b.x - p.x, b.z - p.z).length() > p.distance_to(look) + 10.0:
			continue
		var made := _made(r["id"], r["form"])
		var top := b.y + float(made["height"]) * float(r["s"])
		var trunk := MySpecies.foot(r["id"], r["form"], r["s"]) * 0.5 + 0.4
		for i in range(0, steps + 1):
			var q := p.lerp(look, float(i) / float(steps))
			if q.y > b.y and q.y < top and Vector2(q.x - b.x, q.z - b.z).length() < trunk:
				return false
	return true


func _build_views() -> void:
	for vw: Array in [["giant", "pagoda_cap_tree", 36.0, 12.0], ["grove", "parasol_cap_tree", 15.0, 5.0],
			["chalice", "chalice_parasol", 30.0, 13.0], ["coral", "gill_coral_tree", 13.0, 5.0]]:
		var v := _view_of(String(vw[1]), float(vw[2]), float(vw[3]))
		if not v.is_empty():
			views[vw[0]] = v
		else:
			push_warning("mycelia: no clear view for %s" % vw[0])
	# the undergrowth and the sward, from knee height: a feather fungus near the camera, the floor behind it
	var sv := _view_of("feather_fungus", 3.2, 0.6, 1)
	if not sv.is_empty():
		views["sward"] = sv
	for r: Dictionary in records:
		if r["id"] == "thread_veil" and float(r.get("sy", 0.0)) >= 0.6:
			var e: Vector3 = r["pos"]
			var d := Vector3(sin(float(r["ry"])), 0, cos(float(r["ry"])))
			# stand on the far side of the canyon the veil hangs into, on the opposite rim, and look back at the wall
			for k in range(8, 60):
				var q := e + d * float(k)
				if not ground.call("inside", q.x, q.z, 4.0):
					break
				var qy: float = ground.call("height_at", q.x, q.z)
				if qy > e.y - 1.5 and k > 8:
					var p3 := _eye(q.x + d.x * 2.0, q.z + d.z * 2.0, 2.2)
					var tgt := e + d * 1.2 + Vector3(0, -5.0, 0)
					if _clear_spot(p3) and _sees(p3, tgt, e):
						views["rim"] = [p3, tgt]
						break
			if views.has("rim"):
				break
	views["overview"] = [Vector3(-190.0, 120.0, 190.0), Vector3(0, -15.0, 0)]


func _go(name_v: String) -> void:
	if not views.has(name_v):
		name_v = "overview"
	var v: Array = views[name_v]
	var p: Vector3 = v[0]
	var t: Vector3 = v[1]
	cam.transform = Transform3D(Basis.looking_at(t - p, Vector3.UP), p)
	cam.current = true
