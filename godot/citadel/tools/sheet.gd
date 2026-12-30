extends SceneTree
## A SHEET OF THE KIT'S PARTS, to be looked at (a tool, not a test): columns, heads, a tiled front with its opening, honeycomb, a dome, a parapet, a net.
##   python3 tools/harness.py lock --priority --lane rtx --stall 10 --desc "kit sheet" -- xvfb-run -a -s "-screen 0 1920x1200x24" godot
##     --rendering-driver vulkan --audio-driver Dummy --path godot --resolution 1400x860 -s res://citadel/tools/sheet.gd -- <out folder> [set ...]
const Kit := preload("res://citadel/cd_kit.gd")
const Mats := preload("res://citadel/cd_mats.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Doors := preload("res://citadel/cd_doors.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Squares := preload("res://citadel/cd_squares.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const Beast := preload("res://citadel/cd_beast.gd")
const Stable := preload("res://citadel/cd_guard_stable.gd")
const Thrones := preload("res://citadel/cd_thrones.gd")
const Joiner := preload("res://citadel/cd_joiner.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Cabinet := preload("res://citadel/cd_cabinet.gd")
const Bara := preload("res://citadel/cd_baradari.gd")
const Quarters := preload("res://citadel/cd_quarters.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const SETS := ["coats", "cols", "front", "honey", "dome", "tiles", "cloth", "lamps", "lampnear", "hoops", "doors1", "doors2", "doors3", "doornear", "makers", "makernear", "cats", "catnear", "shards", "fruit", "plume", "plumeside", "beast", "beastnear", "thrones1", "thrones2", "thrones3", "thrones4", "stools", "desks", "tables", "sleep", "music", "sky", "tools1", "fires", "lie", "cots", "kept", "cases", "flaskwall", "racks2", "pillars", "yardware", "market", "marketnear", "bara", "bara2", "barain", "baraup", "barafront", "basin", "waters", "watersnear", "falls", "fallsnear", "spouts", "jetnear", "song", "songnear", "lanterns", "train", "trainfar"]
var mats: RefCounted
var out := "."
var want: Array = []
var step := 0
var cam: Camera3D
var holder: Node3D
var shots: Array = []
var we: WorldEnvironment
var sun: DirectionalLight3D


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else "."
	want = Array(a.slice(1)) if a.size() > 1 else SETS.duplicate()
	mats = Mats.new()
	we = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.66, 0.78)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.62, 0.70, 0.82)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ssao_enabled = true
	we.environment = e
	root.add_child(we)
	var s := DirectionalLight3D.new()
	sun = s
	s.rotation = Vector3(deg_to_rad(-42), deg_to_rad(-35), 0)
	s.light_energy = 1.6
	s.light_color = Color(1.0, 0.94, 0.84)
	s.shadow_enabled = true
	s.directional_shadow_max_distance = 60.0
	root.add_child(s)
	RenderingServer.global_shader_parameter_set("cd_sun", Vector3(1.0, 0.94, 0.84) * 1.6)
	var sky := StandardMaterial3D.new()
	sky.albedo_color = Color(0.4, 0.4, 0.4)
	var p := ReflectionProbe.new()
	p.size = Vector3(60, 40, 60)
	p.position.y = 6
	root.add_child(p)
	cam = Camera3D.new()
	cam.fov = 45
	root.add_child(cam)


func _process(_d: float) -> bool:
	step += 1
	if step == 1:
		return false
	if holder == null or (step % 12) == 0:
		if holder != null:
			var im := root.get_texture().get_image()
			im.save_png(out.path_join("kit_%s.png" % shots[0]))
			print("shot ", shots[0])
			holder.queue_free()
			holder = null
			shots.pop_front()
			if want.is_empty():
				return true
		var nm: String = want.pop_front()
		shots.append(nm)
		holder = Node3D.new()
		root.add_child(holder)
		var k: Kit = Kit.new()
		k.flat("cu.cm", Kit.rect2(-30, -30, 30, 30), 0.0, true)
		if nm.begins_with("joiner:"):      # (joiner:<how>:<turn>:<how high one looks>:<from how far>[:<which of them>[:<house>]])
			var a := nm.split(":")
			k.put(_made(k, a[1], int(a[5]) if a.size() > 5 else 0, a[6] if a.size() > 6 else "divan"), Transform3D(Basis(Vector3.UP, float(a[2]) if a.size() > 2 else 0.4), Vector3.ZERO))
			_look(Vector3(0, (float(a[3]) if a.size() > 3 else 0.5) + 0.55, float(a[4]) if a.size() > 4 else 2.4), Vector3(0, float(a[3]) if a.size() > 3 else 0.5, 0.0))
			nm = nm.replace(":", "_").replace(".", "")
			shots[-1] = nm
		elif nm.begins_with("wall:"):      # (wall:<stuff>[:<how high one looks>[:<from how far>[:<from how far to one side>]]]: eight metres of wall of it, from the floor up)
			var a := nm.split(":")
			k.wall2(Vector2(-4.0, 0.0), Vector2(4.0, 0.0), Vector2(0, 9), 0.0, 3.0, [], [[0.0, 3.0, a[1]]])
			var hi := float(a[2]) if a.size() > 2 else 1.3
			var off := float(a[3]) if a.size() > 3 else 4.6
			_look(Vector3(float(a[4]) if a.size() > 4 else 0.0, 1.62, off), Vector3(0, hi, 0.0))
			nm = nm.replace(":", "_").replace(".", "")
			shots[-1] = nm
		elif nm.contains(":"):      # (throne:<key>:<turn>:<how high one looks>:<from how far>)
			var a := nm.split(":")
			_one(k, a[1], float(a[2]) if a.size() > 2 else 0.4, float(a[3]) if a.size() > 3 else 0.9, float(a[4]) if a.size() > 4 else 3.0)
			nm = nm.replace(":", "_").replace(".", "")
			shots[-1] = nm
		else:
			call("_" + nm, k)
		mats.load_all(k.bufs.keys())
		for q: String in k.parts:
			mats.load_all((k.parts[q] as Kit).bufs.keys())
		var body := StaticBody3D.new()
		holder.add_child(body)
		k.build(holder, mats, body, 1)
		step = 2
		if not mats.missing.is_empty():
			print("missing ", mats.missing)
		var n := 0
		for q: String in k.bufs:
			n += (k.bufs[q] as Kit.Buf).i.size() / 3
		for q: String in k.parts:
			var m := 0
			for b: String in (k.parts[q] as Kit).bufs:
				m += ((k.parts[q] as Kit).bufs[b] as Kit.Buf).i.size() / 3
			print("  part %s: %d triangles x %d" % [q, m, (k.puts.get(q, []) as Array).size()])
			n += m * (k.puts.get(q, []) as Array).size()
		print(nm, ": ", n, " triangles")
	return false


func _look(from: Vector3, to: Vector3) -> void:
	cam.look_at_from_position(from, to)


## doors, each in a doorway of its own in one wall: [what is behind it (cd_doors.gd FACE), what the room is that one stands in, how wide, how high, its head, how far open]
func _doorway(k: Kit, l: Array, wall: String) -> void:
	var step := 3.0
	var ops: Array = []
	for i in l.size():
		var q: Array = l[i]
		ops.append({"s": step * (i + 0.5), "w": q[2], "h": q[3], "head": q[4], "n": 10, "deep": 1.2, "orders": [[0.20, 0.0, "cal"], [0.05, 0.05, "gilt.2"]], "rev": wall})
	var L := step * l.size()
	k.wall2(Vector2(-L * 0.5, 0.6), Vector2(L * 0.5, 0.6), Vector2(0, 9), 0.0, 5.4, ops, [[0.0, 0.2, "basp", 0.03], [0.2, 5.4, wall]])
	k.wall2(Vector2(L * 0.5, -3.0), Vector2(-L * 0.5, -3.0), Vector2(0, -9), 0.0, 5.4, [], [[0.0, 5.4, "lw.#3c3a44"]])
	k.flat("slab", Kit.rect2(-L * 0.5, -3.0, L * 0.5, 9.0), 0.002, true)
	for i in l.size():
		var q: Array = l[i]
		var a := {"w": q[2], "h": q[3], "head": q[4], "deep": 0.6, "n": 10, "orders": [[0.05, 0.05, ""]]}
		var d := Doors.shape(a, a, Doors._rough(Doors.FACE[q[0]]) and Doors._rough(Doors.FACE[q[1]]))
		var base := Transform3D(Basis.IDENTITY, Vector3(-L * 0.5 + step * (i + 0.5), 0, 0))
		var at: Array = []
		var n := 0
		for p: Array in Doors.drawn(d, Doors.FACE[q[0]], Doors.FACE[q[1]]):
			var nm := "door_%d_%d" % [i, n]
			var kit: Kit = p[0]
			k.parts[nm] = kit
			k.part_far[nm] = 0.0
			var t: Transform3D = (base if int(p[3]) < 0 else at[int(p[3])] as Transform3D) * (p[1] as Transform3D)
			if n > 0:
				t = t * Doors.turned(p[2], q[5], int(p[3]) >= 0)
			at.append(t)
			k.put(nm, t)
			n += 1
		var o := OmniLight3D.new()
		o.position = base.origin + Vector3(0, 3.6, 3.4)
		o.light_color = Color(1.0, 0.86, 0.69)
		o.light_energy = 1.1
		o.omni_range = 7.0
		o.shadow_enabled = true
		holder.add_child(o)
	we.environment.ambient_light_energy = 0.30
	sun.visible = false
	cam.fov = 40


const Relief := preload("res://citadel/cd_relief.gd")
func _makers(k: Kit) -> void:      # a flight's wall, laid level with the eye
	var ids := []
	for i in 18:
		ids.append(i * 2)
	var ids2 := []
	for i in 18:
		ids2.append(i * 2 + 1)
	var tops := []
	for j in 4:
		tops.append([3.0 * j, 3.0 * (j + 1), 1.105 - 1.5 * j - 0.16])
	Relief.climb(k, "makers", Vector3(5.8, 4.6, 0.0), Vector3(-1, 0, 0), Vector3(0, 0, 1), 1.0 / 3.0, 1.0 / 6.0, ids, tops)
	Relief.climb(k, "makers", Vector3(-6.4, 2.2, 0.02), Vector3(1, 0, 0), Vector3(0, 0, 1), 1.0 / 3.0, 1.0 / 6.0, ids2, tops)
	_look(Vector3(0, 2.0, 9.6), Vector3(0, 2.0, 0))


func _makernear(k: Kit) -> void:
	_makers(k)
	_look(Vector3(0.6, 2.3, 2.6), Vector3(-0.2, 2.25, 0))


func _cats(k: Kit) -> void:
	k.bx("cu.gy", -4.0, -0.1, -3.0, 4.0, 0.0, 3.0, 0.0)
	for i in 6:
		for j in 5:
			var q: String = ["round", "half", "long", "paws", "sits"][j]
			k.put(Cats.cat(k, q, i), Transform3D(Basis(Vector3.UP, -0.5 + 0.35 * sin(i * 2.0 + j)), Vector3(-1.65 + 0.66 * i, 0.0, 0.95 - 0.62 * j)))
	_look(Vector3(0, 1.9, 3.6), Vector3(0, 0.05, -0.35))


func _catnear(k: Kit) -> void:
	k.bx("cu.gy", -4.0, -0.1, -3.0, 4.0, 0.0, 3.0, 0.0)
	k.put(Cats.cat(k, "round", 0), Transform3D(Basis(Vector3.UP, 2.4), Vector3(-0.50, 0.0, 0.05)))
	k.put(Cats.cat(k, "sits", 3), Transform3D(Basis(Vector3.UP, 0.35), Vector3(-0.08, 0.0, -0.18)))
	k.put(Cats.cat(k, "half", 4), Transform3D(Basis(Vector3.UP, 1.9), Vector3(0.42, 0.0, 0.06)))
	k.put(Cats.cat(k, "paws", 5), Transform3D(Basis(Vector3.UP, 0.9), Vector3(0.10, 0.0, 0.32)))
	_look(Vector3(0.1, 0.62, 1.45), Vector3(0.0, 0.13, 0.0))


func _shards(k: Kit) -> void:
	k.skin("shards", -9.0, 9.0, 0.0, 4.2, [], 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0)))
	k.flat("flag.w", Kit.rect2(-9, 0, 9, 5), 0.0)
	k.pop()
	_look(Vector3(-1.4, 1.65, 3.4), Vector3(0.4, 1.65, 0))


func _doors1(k: Kit) -> void:
	_doorway(k, [["wheel.blue", "spine.mid", 2.8, 4.0, "persian", 0.0], ["sultan.robes", "sultan.ring", 2.4, 3.2, "persian", 0.0], ["waiting.cabinet", "waiting.tile", 2.0, 3.0, "persian", 0.0],
		["spine.west", "waiting.back", 1.6, 2.6, "persian", 0.0], ["cups.given", "cups.court", 1.6, 2.6, "persian", 0.0], ["envoys.voth", "envoys.hall", 1.4, 3.2, "flat", 0.0]], "lw.#8a7a68")
	_look(Vector3(0, 1.75, 11.6), Vector3(0, 2.05, 0))


func _doors2(k: Kit) -> void:
	_doorway(k, [["wheel.gold", "spine.mid", 2.4, 3.4, "persian", 0.0], ["waiting.felt", "waiting.tile", 2.0, 3.0, "persian", 0.0], ["divan.room", "divan.ante", 2.4, 3.4, "persian", 0.0],
		["harem.golden", "harem.lodge", 2.4, 3.2, "persian", 0.0], ["mint.count", "street.count", 2.4, 3.6, "persian", 0.0], ["vizier.study", "vizier.court", 1.4, 2.4, "flat", 0.0]], "lw.#6f7f88")
	_look(Vector3(0, 1.75, 11.6), Vector3(0, 2.05, 0))


func _doors3(k: Kit) -> void:
	_doorway(k, [["waiting.glass", "spine.west", 2.4, 3.0, "persian", 0.55], ["kitchen.larder", "kitchen.wash", 1.4, 2.4, "trap", 0.0], ["under.men", "under.hall", 1.2, 2.4, "trap", 0.7],
		["sultan.bed", "sultan.ring", 2.8, 3.4, "persian", 0.45], ["sultan.bath", "sultan.bed", 2.4, 3.0, "persian", 1.0], ["guard.arms", "guard.yard", 2.0, 3.0, "flat", 0.35]], "lw.#7d6a72")
	_look(Vector3(0, 1.75, 11.6), Vector3(0, 2.05, 0))


func _doornear(k: Kit) -> void:
	_doorway(k, [["seals.maps", "seals.hall", 1.6, 2.6, "persian", 0.0], ["wheel.gold", "spine.mid", 2.0, 3.0, "persian", 0.0], ["vizier.bed", "vizier.study", 1.4, 2.6, "flat", 0.0]], "lw.#8a7a68")
	_look(Vector3(0.0, 1.62, 4.3), Vector3(0.0, 1.5, 0))
	cam.fov = 66


## the lamps of the house in a dark room, each with the light it throws; and again from an arm's length
func _lamps(k: Kit, near := false) -> void:
	we.environment.background_color = Color(0.02, 0.02, 0.025)
	we.environment.ambient_light_energy = 0.05
	we.environment.glow_enabled = true
	we.environment.glow_intensity = 0.4
	sun.visible = false
	k.wall2(Vector2(-7, -1.6), Vector2(7, -1.6), Vector2(0, 5), 0.0, 5.0, [], [[0.0, 1.1, "zell"], [1.1, 5.0, "lw.#7c5a6a"]])
	var L := func(p: Vector3, col: Color, e: float) -> void:
		var o := OmniLight3D.new()
		o.position = p
		o.light_color = col
		o.light_energy = e
		o.omni_range = 5.5
		o.shadow_enabled = true
		holder.add_child(o)
	var W := Color(1.0, 0.86, 0.69)
	k.put(Parts.cord_lamp(k, 0.95, 34, 2.5), Transform3D(Basis.IDENTITY, Vector3(-4.6, 5.0, 0)))
	L.call(Vector3(-4.6, 2.1, 0), W, 1.6)
	k.put(Parts.glass_lamp(k, 2.7, 1.6), Transform3D(Basis.IDENTITY, Vector3(-1.9, 5.0, 0)))
	L.call(Vector3(-1.9, 2.1, 0), W, 1.0)
	k.put(Parts.star_lamp(k, 0.34, 2.7), Transform3D(Basis.IDENTITY, Vector3(-0.2, 5.0, 0)))
	L.call(Vector3(-0.2, 1.8, 0.0), W, 0.8)
	k.put(Parts.bowl_lamp(k, 0.30, 2.4), Transform3D(Basis.IDENTITY, Vector3(1.0, 5.0, 0)))
	L.call(Vector3(1.0, 2.2, 0.0), Color(0.5, 0.75, 1.0), 0.6)
	k.put(Parts.gourd_lamp(k, 1.7, 2.3), Transform3D(Basis.IDENTITY, Vector3(2.1, 5.0, 0)))
	k.put(Parts.stand_lamp(k, 1.5), Transform3D(Basis.IDENTITY, Vector3(3.2, 0.0, 0)))
	L.call(Vector3(3.2, 1.9, 0), W, 0.9)
	k.put(Parts.arm_lamp(k), Transform3D(Basis.IDENTITY, Vector3(4.4, 1.9, -1.6)))
	L.call(Vector3(4.4, 2.2, -1.1), W, 0.6)
	k.put(Parts.stand_lamp(k, 0.34, "g.oil", "bron"), Transform3D(Basis.IDENTITY, Vector3(3.8, 0.0, 1.0)))
	k.put(Parts.cord_lamp(k, 0.9, 17, 2.6, true), Transform3D(Basis.IDENTITY, Vector3(5.7, 5.0, 0)))
	L.call(Vector3(5.7, 2.1, 0), W, 1.0)
	if near:
		_look(Vector3(-0.7, 2.25, 1.75), Vector3(-0.72, 2.25, 0))
		cam.fov = 62
	else:
		_look(Vector3(0.3, 1.9, 6.6), Vector3(0.3, 2.35, 0))
		cam.fov = 72


## the hollow behind the throne and the throne before it, from the foot of the steps, and from the door of the hall
func _train(k: Kit, off := 11.0) -> void:
	we.environment.background_color = Color(0.03, 0.03, 0.05)
	we.environment.ambient_light_energy = 0.10
	we.environment.glow_enabled = true
	we.environment.glow_intensity = 0.4
	sun.visible = false
	var hall: Script = load("res://citadel/cd_z_decree.gd")
	var thr: Script = load("res://citadel/cd_regalia.gd")
	mats.mat("train").set_shader_parameter("size", Vector2(PI * 4.03, 7.5))
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	hall.call("_curved", k, "train", 4.03, PI * 0.5, 0.0, 7.5, 0.36, 3.6)
	hall.call("_curved", k, "train", 4.03, PI * 0.5, 0.0, 7.5, 0.36, 3.6, -1.0)
	hall.call("_curved", k, "train", 4.03, PI * 0.5, 0.0, 7.5, 0.36, 3.6, 1.0)
	k.flat("noir", Kit.rect2(-8, -20, 8, 4.2), 0.0)
	k.put(thr.call("throne", k), Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.62)))
	k.pop()
	for s: float in [-1.0, 0.0, 1.0]:
		var o := OmniLight3D.new()
		o.position = Vector3(s * 2.9, 7.75, -0.4 - (1.6 if s == 0.0 else 0.0))
		o.light_color = Color(1.0, 0.86, 0.69)
		o.light_energy = 1.9
		o.light_specular = 0.2
		o.omni_range = 8.5
		holder.add_child(o)
	var q := SpotLight3D.new()
	q.position = Vector3(0, 11.4, 17.0)
	q.light_color = Color(1.0, 0.90, 0.78)
	q.light_energy = 9.0
	q.spot_range = 30.0
	q.spot_angle = 15.0
	q.light_specular = 0.12
	holder.add_child(q)
	q.look_at_from_position(q.position, Vector3(0, 1.2, 0))
	_look(Vector3(1.6, 0.8, off), Vector3(0.0, 3.5 if off < 20.0 else 3.0, -2.0))
	cam.fov = 52


func _trainfar(k: Kit) -> void:
	_train(k, 34.0)
	cam.fov = 40


## the three lanterns: horn and iron, linen and copper, talc and brass; each twice as large the second time
func _lanterns(k: Kit) -> void:
	we.environment.background_color = Color(0.02, 0.02, 0.025)
	we.environment.ambient_light_energy = 0.06
	we.environment.glow_enabled = true
	we.environment.glow_intensity = 0.4
	sun.visible = false
	k.wall2(Vector2(-4, -0.9), Vector2(4, -0.9), Vector2(0, 5), 0.0, 3.0, [], [[0.0, 3.0, "lw.#8a7a66"]])
	var j := 0
	for s: float in [1.0, 1.7]:
		for nm: String in [Parts.horn_lamp(k, s, 1.1), Parts.linen_lamp(k, s, 1.1), Parts.talc_lamp(k, s, 1.1)]:
			var x := -1.35 + 0.42 * j + 0.22 * maxi(0, j - 2)
			k.put(nm, Transform3D(Basis(Vector3.UP, 0.3), Vector3(x, 2.7, 0.0)))
			var o := OmniLight3D.new()
			o.position = Vector3(x, 1.3, 0.0)
			o.light_color = Color(1.0, 0.86, 0.69)
			o.light_energy = 0.30
			o.omni_range = 3.0
			holder.add_child(o)
			j += 1
	_look(Vector3(0.05, 1.45, 1.75), Vector3(0.05, 1.62, 0.0))
	cam.fov = 50


## the feathers of the Hall of the Two Horns, by lamplight: from before them, and by one who goes along them
func _plume(k: Kit, side := false) -> void:
	_lamps(k, false)
	k.wall2(Vector2(-9, -1.4), Vector2(9, -1.4), Vector2(0, 5), 0.0, 8.0, [], [[0.0, 1.03, "basp"], [1.03, 7.40, "plume"], [7.40, 8.0, "andf"]])
	for x: float in [-7.0, 0.0, 7.0]:
		var o := OmniLight3D.new()
		o.position = Vector3(x, 5.0, 3.4)
		o.light_color = Color(1.0, 0.86, 0.69)
		o.light_energy = 3.0
		o.omni_range = 12.0
		holder.add_child(o)
	cam.fov = 66
	if side:
		_look(Vector3(-7.6, 1.7, 0.4), Vector3(0.0, 3.0, -1.4))
	else:
		_look(Vector3(-3.0, 1.7, 7.6), Vector3(0.0, 3.6, -1.4))


func _plumeside(k: Kit) -> void:
	_plume(k, true)


## the rings of oil glasses as one sees them: from below
func _hoops(k: Kit) -> void:
	_lamps(k)
	for q: Array in [[-0.75, Parts.hoop_lamp(k, 0.42, 7, 1.0, "copp.w")], [0.85, Parts.wheel_lamp(k, 0.70, 14, 1.1, {})]]:
		k.put(q[1], Transform3D(Basis.IDENTITY, Vector3(q[0], 3.9, 2.4)))
		var o := OmniLight3D.new()
		o.position = Vector3(q[0], 2.95, 2.4)
		o.light_color = Color(1.0, 0.86, 0.69)
		o.light_energy = 0.7
		o.omni_range = 5.0
		holder.add_child(o)
	_look(Vector3(0, 1.65, 4.5), Vector3(0, 2.95, 2.0))


func _lampnear(k: Kit) -> void:
	_lamps(k, true)


func _cols(k: Kit) -> void:
	k.put(k.column("talar", 9.5, 0.30, {"bands": ["lq.cr", "lq.tq", "lq.or"], "cells": ["lq.tq", "lq.go", "lq.cr"], "base": "cal", "abacus": "lq.cr"}), Transform3D(Basis.IDENTITY, Vector3(-9, 0, 0)))
	k.put(k.column("talar", 9.5, 0.30, {"name": "b", "bands": ["lq.nv", "lq.nv", "lq.mg", "lq.sf"], "cells": ["lq.sf", "lq.mg"], "base": "cal", "abacus": "lq.nv"}), Transform3D(Basis.IDENTITY, Vector3(-6, 0, 0)))
	k.put(k.column("twist", 5.0, 0.28, {"key": "mb.tq", "bell": "cal", "base": "cal"}), Transform3D(Basis.IDENTITY, Vector3(-3, 0, 0)))
	k.put(k.column("flute", 5.0, 0.28, {"key": "cal", "base": "blk"}), Transform3D(Basis.IDENTITY, Vector3(-0.8, 0, 0)))
	k.put(k.column("andes", 6.0, 0.42, {"bands": ["pt.or", "pt.mg", "pt.li", "pt.sy"], "base": "pt.nv", "bell": "pt.mg"}), Transform3D(Basis.IDENTITY, Vector3(1.8, 0, 0)))
	k.put(k.column("drum", 5.0, 0.42, {"key": "red", "base": "red", "bell": "cu.cm"}), Transform3D(Basis.IDENTITY, Vector3(4.6, 0, 0)))
	k.put(k.wheel_part("gilt", 8), Transform3D(Basis.from_scale(Vector3(1.2, 1.2, 1.2)), Vector3(7, 2, 0)))
	k.put(k.wheel_part("lq.cr", 16), Transform3D(Basis.from_scale(Vector3(1.2, 1.2, 1.2)), Vector3(7, 4.8, 0)))
	_look(Vector3(-1, 4.2, 15.5), Vector3(-1, 4.4, 0))


func _front(k: Kit) -> void:
	# a tiled front, seen from +z: one big Persian arch between little ones, every head once
	var ops := [
		{"s": 9.0, "w": 5.0, "h": 8.0, "head": "persian", "deep": 1.6, "orders": [[0.45, 0.0, "gz.tq"], [0.12, 0.10, "gilt"], [0.35, 0.16, "haft"], [0.10, 0.10, "gilt"]], "rev": "zell"},
		{"s": 2.2, "w": 1.3, "h": 2.7, "head": "ogee", "deep": 0.5, "orders": [[0.14, 0.05, "gz.nv"]], "rev": "pt.cr"},
		{"s": 4.6, "w": 1.3, "h": 2.7, "head": "cusp", "deep": 0.5, "orders": [[0.14, 0.05, "gz.nv"]], "rev": "pt.cr"},
		{"s": 13.4, "w": 1.3, "h": 2.7, "head": "horse", "deep": 0.5, "orders": [[0.14, 0.05, "gz.nv"]], "rev": "pt.cr"},
		{"s": 15.8, "w": 1.3, "h": 2.7, "head": "trap", "deep": 0.5, "orders": [[0.14, 0.05, "gz.nv"]], "rev": "pt.cr"},
		{"s": 2.2, "y": 4.4, "w": 1.6, "h": 1.6, "head": "circle", "deep": 0.5, "orders": [[0.16, 0.06, "gilt"]], "fill": "gl.warm", "fill_d": 0.3, "n": 12},
		{"s": 4.6, "y": 4.2, "w": 1.2, "h": 2.2, "head": "step", "deep": 0.5, "orders": [[0.12, 0.06, "gz.cr"]], "fill": "gl.river", "fill_d": 0.3},
		{"s": 13.4, "y": 4.2, "w": 1.2, "h": 2.2, "head": "almond", "deep": 0.5, "orders": [[0.12, 0.06, "gz.cr"]], "fill": "gl.tree", "fill_d": 0.3},
		{"s": 15.8, "y": 4.4, "w": 1.6, "h": 1.6, "head": "foil", "deep": 0.5, "orders": [[0.16, 0.06, "gilt"]], "fill": "gl.cool", "fill_d": 0.3},
	]
	k.wall2(Vector2(-9, 0), Vector2(9, 0), Vector2(0, 5), 0.0, 10.0, ops, [[0.0, 1.2, "mbro", 0.05], [1.2, 3.7, "gz.bl"], [3.7, 4.0, "gilt", 0.03], [4.0, 10.0, "zell"]])
	k.on_wall(Vector2(-9, 0), Vector2(9, 0), Vector2(0, 5))
	k.frieze("ink.b", ["decree"] if not k.Song.LINES.is_empty() else [], 0.3, 17.4, 8.95, 0.7, 0.03)
	k.mould("gilt", Kit.line_of(ops[0]), Kit.prof_rope(0.12, 0.08), false)
	k.pop()
	k.crest("gz.tq", PackedVector2Array([Vector2(-9, -0.3), Vector2(9, -0.3)]), 10.0, 0.9, 1.1)
	k.parapet("cal", "ja.w", PackedVector3Array([Vector3(-9, 0, 4), Vector3(-3, 0, 4), Vector3(-1, 0.0, 6)]), 1.05, {"gold": "gilt"})
	_look(Vector3(0, 4.6, 17.5), Vector3(0, 4.9, 0))


func _honey(k: Kit) -> void:
	# a cornice round a square room seen from inside it, and two niches with their hoods
	var r := Kit.rect2(-5, -5, 5, 5)
	for q: Array in [[r[1], r[2]], [r[3], r[0]]]:
		k.wall2(q[0], q[1], Vector2.ZERO, 0.0, 4.4, [], [[0.0, 4.4, "pt.wh"]])
	var ops := [{"s": 3.0, "w": 2.6, "h": 3.4, "head": "persian", "shut": true, "orders": [[0.16, 0.05, "gz.nv"], [0.05, 0.03, "gilt"]], "rev": "gz.tq"},
		{"s": 7.2, "y": 0.9, "w": 1.5, "h": 2.3, "head": "cusp", "shut": true, "orders": [[0.12, 0.05, "gz.nv"]], "rev": "gz.cr"}]
	k.on_wall(r[0], r[1], Vector2.ZERO)
	k.skin("pt.wh", 0, 10, 0, 4.4, [Kit.hole(ops[0]), Kit.hole(ops[1])])
	k.niche(ops[0], {"back": "zell", "hood": ["gz.tq", "gz.wh", "gz.nv"], "span": "pt.wh"})
	k.niche(ops[1], {"back": "haft", "hood": ["pt.cr", "pt.sf"], "span": "gilt"})
	k.pop()
	var e: PackedVector2Array = k.honey(["pt.bl", "pt.cr", "pt.tq"], "gilt", r, 4.4, 5, 0.62, 0.42, 0.31, {"span": "pt.wh"})
	k.flat("gceil", e, 6.5, false)
	_look(Vector3(0.8, 1.7, 4.6), Vector3(-0.4, 3.1, -5))


func _dome(k: Kit) -> void:
	k.dome(["gz.bk", "gz.wh"], Vector3(-8, 3, 0), Kit.dome_prof("onion", 4.0, 6.4), 16, {"lobe": 0.10, "rib": "gilt", "rw": 0.14})
	k.lathe_at("gz.tq", Vector2(-8, 0), PackedVector2Array([Vector2(3.6, 0), Vector2(3.6, 3)]), 48)
	k.dome(["rf.tq"], Vector3(2, 2, 0), Kit.dome_prof("persian", 3.4, 4.6), 32, {"lobe": 0.16, "per": 5})
	k.lathe_at("bann", Vector2(2, 0), PackedVector2Array([Vector2(3.4, 0), Vector2(3.4, 2)]), 48)
	k.dome(["gilt"], Vector3(9, 1, 0), Kit.dome_prof("hemi", 2.4, 2.4), 24, {"lobe": 0.0})
	_look(Vector3(0, 6.0, 19), Vector3(0, 4.2, 0))


func _tiles(k: Kit) -> void:
	var ks := ["haft", "zell", "mbro", "opart", "moon", "bath", "bann", "kash", "mtur", "tabi", "amaz", "laz", "ammo", "pdur", "st.cr", "gn.wh", "cv.go", "poly", "red", "ablaq", "gz.tq", "gz.cr", "lq.cr", "pt.ma", "pt.gr", "ta.mg", "gceil", "coff", "nstar", "cedar", "br.wheel", "br.horn", "br.eight", "br.pea", "br.pang", "sk.mg", "vt.em", "da.cr", "gilt", "copp", "ja.w", "ja.r", "ja.c", "mi", "mi.h", "mi.g", "kale", "sfret"]
	for j in ks.size():
		var x := -9.6 + (j % 12) * 1.75
		var y := 0.2 + (3 - j / 12) * 1.75
		k.quad(ks[j], Vector3(x, y, 0), Vector3(x + 1.65, y, 0), Vector3(x + 1.65, y + 1.65, 0), Vector3(x, y + 1.65, 0), Vector3.BACK)
	_look(Vector3(0.8, 4.0, 13.5), Vector3(0.8, 3.7, 0))


func _cloth(k: Kit) -> void:
	var xs := -9.0
	for q: Array in [["hg.ice", 2.0, 3.0], ["hg.dome", 2.0, 3.0], ["po.poet", 1.6, 2.4], ["tp.rills", 3.0, 2.0], ["pi.vase", 1.2, 2.4], ["pi.dawn", 3.0, 3.0], ["pi.ink", 3.0, 3.0]]:
		k.panel(mats.pic(q[0], q[1], q[2]), Vector3(xs, 1.5, 0), Vector3(xs + q[1], 1.5, 0), Vector3(xs + q[1], 1.5 + q[2], 0), Vector3(xs, 1.5 + q[2], 0), Vector3.BACK)
		xs += q[1] + 0.3
	k.panel(mats.pic("pi.giant", 4.0, 4.0), Vector3(-9, 5, -0.2), Vector3(-5, 5, -0.2), Vector3(-5, 9.0, -0.2), Vector3(-9, 9.0, -0.2), Vector3.BACK)
	k.panel(mats.pic("pi.peak", 6.0, 3.0), Vector3(-4.6, 5, -0.2), Vector3(1.4, 5, -0.2), Vector3(1.4, 8, -0.2), Vector3(-4.6, 8, -0.2), Vector3.BACK)
	var z := 2.0
	for q: Array in [["rg.river", 4.0, 6.0, -8.0], ["rg.eye", 3.0, 4.5, -3.0], ["rg.andes", 2.0, 3.0, 0.8], ["fi.rose", 4.0, 4.0, 3.6]]:
		k.panel(mats.pic(q[0], q[1], q[2]), Vector3(q[3], 0.02, z + q[2]), Vector3(q[3] + q[1], 0.02, z + q[2]), Vector3(q[3] + q[1], 0.02, z), Vector3(q[3], 0.02, z), Vector3.UP)
	_look(Vector3(0, 7.0, 16), Vector3(0, 3.6, 0))


func _things(k: Kit) -> void:
	var at := func(nm: String, x: float, y: float, z: float, yaw := 0.0) -> void:
		k.put(nm, Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z)))
	k.bx("pt.cm", -9.0, 0.0, -1.2, 9.0, 5.0, -1.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -1.0)))
	at.call(Parts.hanging(k, mats.pic("hg.dome", 1.6, 2.4), 1.6, 2.4), -7.6, 1.3, 0.0)
	at.call(Parts.drapes(k, "da.cr", 2.2, 3.4, {"line": "sk.go"}), -4.9, 0.0, 0.12)
	at.call(Parts.arm_lamp(k), -6.4, 2.2, 0.0)
	at.call(Parts.arm_lamp(k), -3.4, 2.2, 0.0)
	at.call(Parts.oriel(k, 2.4, 2.6), 6.6, 2.2, 0.0)
	Parts.banquette(k, -2.9, 1.6)
	k.pop()
	at.call(Parts.glass_lamp(k, 1.2, 1.4), -2.2, 4.2, 0.4)
	at.call(Parts.wheel_lamp(k, 1.2, 16, 1.6), 0.6, 5.2, 0.6)
	at.call(Parts.star_lamp(k, 0.34, 1.2), 3.0, 4.2, 0.4)
	at.call(Parts.stand_lamp(k, 1.5), 2.2, 0.0, 0.2)
	at.call(Parts.butter_lamps(k), 3.6, 0.0, -0.4)
	at.call(Parts.chorten(k, 2.4), 5.4, 0.0, 0.6)
	at.call(Parts.drum(k, 0.30, 0.7), 7.2, 0.5, 0.8)
	at.call(Parts.jar(k, 1.0), 8.3, 0.0, 0.4)
	at.call(Parts.glyptodont(k, 2.6), 6.2, 0.0, 3.0, -0.7)
	at.call(Parts.screen(k), -7.6, 0.0, 1.0, 0.2)
	at.call(Parts.rug(k, mats.pic("rg.eye", 2.6, 3.9), 2.6, 3.9), -4.6, 0.0, 2.2, PI * 0.5)
	at.call(Parts.cushion(k, "da.bl", 0.7, 0.7, 0.2), -5.8, 0.02, 1.8, 0.3)
	at.call(Parts.cushion(k, "sk.sf", 0.7, 0.7, 0.2), -5.0, 0.02, 2.4, 0.9)
	at.call(Parts.bolster(k, "vt.gr", 0.14, 0.9), -3.8, 0.02, 1.7, 0.2)
	at.call(Parts.tray_table(k), -0.6, 0.0, 1.6)
	at.call(Parts.ewer(k), -0.75, 0.42, 1.6)
	at.call(Parts.cup(k), -0.45, 0.42, 1.75)
	Parts.garland(k, Vector3(-3.0, 4.4, -0.6), Vector3(1.6, 4.4, -0.6), 0.5, ["food.orange", "food.orange", "food.white"])
	var x := 0.4
	for w: String in ["pilaf", "birds", "fruit", "sweets", "bread", "melon", "soup", "nuts"]:
		at.call(Parts.dish(k, w, 0.26), x, 0.02, 2.6)
		x += 0.62
	_look(Vector3(-0.4, 2.9, 10.6), Vector3(-0.3, 2.1, 0))


func _near(k: Kit) -> void:
	_things(k)
	_look(Vector3(2.3, 1.5, 5.0), Vector3(2.9, 0.35, 2.4))


func _kiosk(k: Kit) -> void:
	k.put(Parts.kiosk(k, 1.8, 2.7, 8, {"dome": ["gz.tq", "gz.bl"], "twist": true}), Transform3D(Basis.IDENTITY, Vector3(-4, 0, 0)))
	k.put(Parts.kiosk(k, 1.4, 2.5, 4, {"name": "b", "dome": ["pt.wh", "gz.bk"], "col": "cal", "head": "cusp", "eave": "rf.go"}), Transform3D(Basis.IDENTITY, Vector3(1.0, 0, 0)))
	k.put(Parts.finial(k, 2.4), Transform3D(Basis.IDENTITY, Vector3(4.4, 0, 0)))
	k.put(Parts.glyptodont(k, 3.0, "gz.tq", "cu.gy"), Transform3D(Basis(Vector3.UP, 0.8), Vector3(7.0, 0, 0)))
	_look(Vector3(1.4, 2.6, 13.5), Vector3(1.4, 2.8, 0))


const Regalia := preload("res://citadel/cd_regalia.gd")
func _throne(k: Kit) -> void:
	k.put(Regalia.throne(k), Transform3D(Basis(Vector3.UP, 0.42), Vector3(-2.2, 0, 0)))
	k.put(Regalia.umbrella(k), Transform3D(Basis.IDENTITY, Vector3(-2.2, 5.6, -0.4)))
	k.put(Regalia.litter(k), Transform3D(Basis(Vector3.UP, 0.9), Vector3(3.2, 0, -0.6)))
	k.put(Regalia.standard(k, "cr"), Transform3D(Basis.IDENTITY, Vector3(6.4, 0, 0.6)))
	k.put(Regalia.standard(k, "tq"), Transform3D(Basis.IDENTITY, Vector3(7.4, 0, 0.6)))
	_look(Vector3(1.6, 2.6, 9.6), Vector3(1.4, 2.0, 0))


func _bird(k: Kit) -> void:
	k.put(Regalia.peacock(k), Transform3D(Basis(Vector3.UP, 1.0), Vector3(-0.8, 0.0, 0)))
	k.put(Regalia.throne(k), Transform3D(Basis(Vector3.UP, -0.25), Vector3(2.2, 0.0, -1.6)))
	_look(Vector3(0.7, 1.9, 4.0), Vector3(0.55, 0.95, 0))


func _fruit(k: Kit) -> void:
	k.bx("cu.gy", -4.0, -0.1, -3.0, 4.0, 0.0, 3.0, 0.0)
	var l := ["pome", "plum", "onion", "root", "pear", "saff", "green", "orange", "nut", "bread", "crust"]
	for i in l.size():
		k.put(Shed.basket(k, l[i], 0.20), Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(-1.10 + 0.50 * (i % 5) + (0.25 if i >= 10 else 0.0), 0.0, -0.55 + 0.55 * (i / 5))))
	k.put(Parts.dish(k, "fruit", 0.24), Transform3D(Basis.IDENTITY, Vector3(0.55, 0.0, 0.62)))
	k.put(Parts.dish(k, "fruit", 0.25), Transform3D(Basis.IDENTITY, Vector3(1.10, 0.0, 0.62)))
	_look(Vector3(0.0, 1.15, 2.05), Vector3(0.0, 0.10, 0.0))


## what is carried and stood about in the yards
## what stands and lies on the two squares by the town's road (cd_squares.gd)
func _market(k: Kit, near := false) -> void:
	k.bx("cu.gy", -5.0, -0.1, -3.0, 5.0, 0.0, 3.0, 0.0)
	k.put(Squares._bed(k, "kl.hen"), Transform3D(Basis(Vector3.UP, 0.35), Vector3(-1.9, 0, -0.5)))
	k.put(Squares._counter(k), Transform3D(Basis(Vector3.UP, -0.15), Vector3(1.0, 0, -0.7)))
	k.put(Shed.gourds(k, "food.squash", 7, 0.86), Transform3D(Basis.IDENTITY, Vector3(-0.45, 0, 0.75)))
	k.put(Squares._pile(k, "root", 26, 0.52), Transform3D(Basis.IDENTITY, Vector3(0.40, 0, 0.85)))
	k.put(Squares._pile(k, "orange", 34, 0.60), Transform3D(Basis.IDENTITY, Vector3(1.10, 0, 0.85)))
	k.put(Shed.basket(k, "green", 0.24), Transform3D(Basis.IDENTITY, Vector3(1.75, 0, 0.75)))
	k.tube("oak", PackedVector3Array([Vector3(1.9, 1.7, -0.9), Vector3(3.4, 1.7, -0.9)]), 0.026, 8, true)
	for i in 6:
		k.put(Squares._hank(k, ["5e332b", "5e332b", "b9b1a0", "1d2740", "8f7c46", "34585a"][i], i % 2), Transform3D(Basis.IDENTITY, Vector3(2.05 + 0.24 * i, 1.7, -0.9)))
	if near:
		_look(Vector3(-0.1, 1.15, 2.35), Vector3(0.2, 0.12, 0.7))
	else:
		_look(Vector3(0.4, 1.65, 3.7), Vector3(0.3, 0.62, -0.4))


func _marketnear(k: Kit) -> void:
	_market(k, true)


## the houses of twelve doors at the ends of the two great gardens (cd_baradari.gd): brought here from where they stand
func _baradari(k: Kit, which: int, from: Vector3, to: Vector3) -> void:
	var s := 1.0 if which == 1 else -1.0
	var at := Vector2(133.0 * s, -320.25)
	var y0 := Bara.g(at, s, 0.0, 0.0)
	k.bx("cu.gy", -14.0, -0.6, -12.0, 12.0, -0.5, 12.0, 0.0)
	k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO) * Transform3D(Basis.IDENTITY, Vector3(-at.x, -y0, -at.y)))
	Bara.build(null, k, null, null, at, s, y0 + 0.0, which)
	k.pop()
	_look(from, to)


## the basin in the middle of a garden (cd_quarters.gd), the big one behind a small one
func _basin(k: Kit) -> void:
	Quarters._basin(null, k, Vector2(0.0, 0.0), 2.1, 0.40, -0.1, 12, [0.0, PI], 0.5)
	Quarters._basin(null, k, Vector2(1.6, -7.6), 4.3, 0.58, -0.1, 16, [0.0, PI * 0.5, PI], 0.9)
	_look(Vector3(-1.6, 1.35, 4.4), Vector3(0.4, 0.15, 0.2))


## the waters in stone, each in a kerb of its own, before a wall that they can mirror
const WATERS := ["wa.whitep", "wa.lotus", "wa.canal", "wa.run", "wa.pool", "wa.basin", "wa.tank", "wa.trough", "wa.brook", "wa.sea", "wa.foe", "wa.strand"]
func _panes(k: Kit) -> void:
	for j in WATERS.size():
		var x := (j % 4 - 1.5) * 2.7
		var z := (j / 4 - 1) * 2.1
		k.band("cal", Kit.rect2(x - 1.32, z - 1.02, x + 1.32, z + 1.02), Kit.rect2(x - 1.15, z - 0.85, x + 1.15, z + 0.85), 0.30, true)
		k.prism("cal", Kit.rect2(x - 1.32, z - 1.02, x + 1.32, z + 1.02), 0.0, 0.30, {"top": false})
		k.prism("cal", Kit.rect2(x - 1.15, z - 0.85, x + 1.15, z + 0.85), 0.10, 0.30, {"top": false, "in": true})
		k.flat(WATERS[j], Kit.rect2(x - 1.15, z - 0.85, x + 1.15, z + 0.85), 0.16, true)
	k.wall2(Vector2(-7, -4.2), Vector2(7, -4.2), Vector2(0, 9), 0.0, 5.0, [], [[0.0, 2.0, "tl.tq"], [2.0, 5.0, "pt.#a4573a"]])


func _waters(k: Kit) -> void:
	_panes(k)
	_look(Vector3(0.0, 4.6, 6.6), Vector3(0.0, 0.0, -0.7))


func _watersnear(k: Kit) -> void:
	_panes(k)
	_look(Vector3(-4.2, 1.65, 3.6), Vector3(-2.2, 0.1, -0.6))


## lines of the Song in every ink there is, one over the other
func _song(k: Kit) -> void:
	k.wall2(Vector2(-6, 0), Vector2(6, 0), Vector2(0, 9), 0.0, 5.6, [], [[0.0, 5.6, "lime"]])
	var j := 0
	for q: Array in [["ink.b", ["xanadu", "decree"]], ["ink.r", ["alph"]], ["ink.t", ["caverns"]], ["ink.k", ["sunny", "shadow"]], ["ink.n", ["incense"]], ["ink.w", ["rills"]], ["ink.s", ["forests"]], ["ink.e", ["air"]], ["ink.o", ["circle"]]]:
		k.frieze(q[0], q[1], -5.6, 11.2, 0.25 + 0.58 * j, 0.46, 0.01, {"mark": "star" if j % 2 else "wheel"})
		j += 1
	_look(Vector3(0.0, 2.6, 6.4), Vector3(0.0, 2.7, 0.0))


func _songnear(k: Kit) -> void:
	_song(k)
	_look(Vector3(-3.9, 1.65, 1.35), Vector3(-1.4, 1.75, 0.0))


## water that falls: two walls of the terraces with their tongues, a spout over a bucket, a jet
class Stage extends Node3D:
	var spec := {}
	func layers() -> int:
		return 1


func _falls(k: Kit) -> void:
	var z := Stage.new()
	holder.add_child(z)
	var f := Flow.new()
	for i in 2:
		var x := -1.6 + 3.4 * i
		var high := [1.35, 2.75][i] as float
		k.wall2(Vector2(x - 1.6, 0.0), Vector2(x + 1.6, 0.0), Vector2(0, 9), 0.0, high + 0.45, [], [[0.0, high + 0.45, "andf"]])
		k.quad("wetr", Vector3(x - 0.64, 0.0, 0.03), Vector3(x + 0.64, 0.0, 0.03), Vector3(x + 0.64, high, 0.02), Vector3(x - 0.64, high, 0.02), Vector3(0, 0, 1))
		k.bx("andf", x - 1.3, 0.0, 0.0, x + 1.3, 0.24, 1.7, 0.02, "b")
		k.flat("wa.foe", Kit.rect2(x - 1.1, 0.05, x + 1.1, 1.5), 0.245)
		for t: Array in [[-0.60, 0.02, 0.78, 0.62], [-0.16, 0.60, 0.70, 0.62], [-0.44, 0.30, 0.92, 0.46], [-0.58, -0.30, 1.02, 0.36], [0.22, 0.59, 0.98, 0.36]]:
			var e := PackedVector3Array()
			for j in 5:
				e.append(Vector3(x + lerpf(t[0], t[1], j / 4.0), high + 0.010 * sin(j * 1.9 + i), 0.05 + 0.012 * sin(j * 2.7 + i * 1.3)))
			f.sheet(e, Vector3(0, 0, t[2]), 0.25, {"dense": t[3], "air": 0.10, "seg": 10, "grain": 2.4})
		Flow.foam(z, Vector3(x, 0.262, 0.42), 0.60)
	f.pour(Vector3(3.9, 1.1, 0.6), Vector3(0, 0, 0.42), 0.30, 0.026, 7)
	k.put(Shed.bucket(k, "oak"), Transform3D(Basis.IDENTITY, Vector3(3.9, 0.0, 0.78)))
	for i in 2:      # (a spout out of a wall into a trough; a jet in a basin of its own)
		var x := [-4.6, 5.0][i] as float
		var h := [0.42, 0.24][i] as float
		k.bx("andf", x - 0.85, 0.0, 0.10, x + 0.85, h, 1.8, 0.02, "b")
		k.flat("wa.whitep" if i == 0 else "wa.basin", Kit.rect2(x - 0.72, 0.22, x + 0.72, 1.68), h + 0.004)
	f.pour(Vector3(-4.85, 1.45, 0.3), Vector3(0, 0, 0.75), 0.424, 0.032, 9)
	f.arc(Vector3(-4.35, 1.10, 0.3), Vector3(0, 0, 0.9), 0.424, 0.016, 0.026)
	f.jet(Vector3(5.0, 0.244, 0.95), 1.4, 0.244, {"r": 0.07, "n": 16, "wide": 0.55})
	f.patch(Vector3(5.0, 0.256, 0.95), 0.55)
	f.build(z, "Falls", {"rate": 1.15})
	_look(Vector3(0.4, 1.65, 6.2), Vector3(0.0, 1.05, 0.0))


## ... and from near, where they come down
func _fallsnear(k: Kit) -> void:
	_falls(k)
	_look(Vector3(-0.35, 1.30, 2.75), Vector3(-1.55, 0.45, 0.25))


func _spouts(k: Kit) -> void:
	_falls(k)
	_look(Vector3(-3.55, 1.30, 2.55), Vector3(-4.60, 0.78, 0.80))


func _jetnear(k: Kit) -> void:
	_falls(k)
	_look(Vector3(3.70, 1.45, 3.10), Vector3(4.80, 0.80, 0.95))


func _bara(k: Kit) -> void:
	_baradari(k, 0, Vector3(-10.5, 2.2, 8.5), Vector3(4.4, 2.5, 0.2))


func _bara2(k: Kit) -> void:
	_baradari(k, 1, Vector3(-9.0, 3.4, -7.5), Vector3(4.6, 2.6, 0.0))


func _barain(k: Kit) -> void:
	_baradari(k, 0, Vector3(1.9, 2.75, 1.3), Vector3(8.8, 2.0, -2.2))


func _baraup(k: Kit) -> void:
	_baradari(k, 1, Vector3(3.2, 2.6, 0.6), Vector3(6.6, 4.9, -1.6))


func _barafront(k: Kit) -> void:
	_baradari(k, 0, Vector3(-4.2, 1.5, 0.7), Vector3(1.2, 1.35, 0.0))


func _yardware(k: Kit) -> void:
	k.bx("cu.gy", -4.0, -0.1, -3.0, 4.0, 0.0, 3.0, 0.0)
	for i in 4:
		k.put(Shed.sack(k, i), Transform3D(Basis(Vector3.UP, 0.4 + 0.5 * i), Vector3(-1.35 + 0.85 * i, 0.0, -0.2 - 0.25 * (i % 2))))
	k.put(Shed.pail(k), Transform3D(Basis.IDENTITY, Vector3(-0.95, 0.0, 0.62)))
	k.put(Shed.bucket(k, "stave"), Transform3D(Basis.IDENTITY, Vector3(-0.45, 0.0, 0.70)))
	k.put(Shed.basket(k, "bread", 0.22), Transform3D(Basis.IDENTITY, Vector3(0.10, 0.0, 0.66)))
	k.put(Shed.basket(k, "linen", 0.24), Transform3D(Basis.IDENTITY, Vector3(0.72, 0.0, 0.66)))
	_look(Vector3(0.0, 1.25, 2.55), Vector3(0.0, 0.26, 0.0))


## the stable's beasts, as cd_guard_stable.gd puts them together
func _beast(k: Kit) -> void:
	_one_beast(k, false, "pach.#8a7360", Transform3D(Basis(Vector3.UP, 0.75), Vector3(-1.9, 0, 0)), false)
	_one_beast(k, false, "pach.#7d6a58", Transform3D(Basis(Vector3.UP, 2.0), Vector3(2.4, 0, -0.6)), true)
	var s := 0.5
	k.push(Transform3D(Basis(Vector3.UP, 0.3).scaled(Vector3.ONE * s), Vector3(0.6, 0, 2.3)))
	Stable._natural(k, 41, 0.0)
	Stable._body(k, "glyp", "pach.#a98a6c", false, "")
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * 1.12), Vector3(0, Stable.RIM + 0.14, Stable.R.z - 0.04)))
	Beast.head(k, "pach.#a98a6c", "rope", false, true)
	k.pop()
	k.pop()
	_look(Vector3(0.2, 1.7, 7.0), Vector3(0.2, 0.9, 0.0))


func _one_beast(k: Kit, asleep: bool, skin: String, fr: Transform3D, wash: bool) -> void:
	k.push(fr)
	if wash:
		Stable._washing(null, Kit.new(), k)
	else:
		Stable._natural(k, 903, 0.35)
	Stable._body(k, "glyp", skin, asleep, "", "pach.w" if wash else "")
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, Stable.RIM + 0.10, Stable.R.z - 0.02)))
	Beast.head(k, skin, "le.#5f381c", asleep)
	k.pop()
	k.pop()


## what kings have given, four at a time; `throne:<which>[:turn]` one of them from near
func _thrones(k: Kit, l: Array) -> void:
	for i in l.size():
		k.put(Thrones.throne(k, l[i]), Transform3D(Basis(Vector3.UP, 0.35 if i % 2 == 0 else -0.35), Vector3((i - (l.size() - 1) * 0.5) * 2.35, 0, 0)))
	_look(Vector3(0, 1.65, 7.6), Vector3(0, 1.28, 0.0))


func _thrones1(k: Kit) -> void:
	_thrones(k, ["voth", "iziz", "riders", "kimr"])


func _thrones2(k: Kit) -> void:
	_thrones(k, ["korona", "tabisti", "ria", "giants"])


func _thrones3(k: Kit) -> void:
	_thrones(k, ["mepe", "coyote", "guari", "hykkousoi"])


func _thrones4(k: Kit) -> void:
	_thrones(k, ["yuni", "yonni", "islander", "sheet"])


func _one(k: Kit, key: String, turn: float, high: float, far: float) -> void:
	k.put(Thrones.throne(k, key), Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO))
	_look(Vector3(0, 1.6, far), Vector3(0, high, 0.0))


## what the joiner makes (cd_joiner.gd), n: which of its kinds, house: whose dyes and wood
func _made(k: Kit, how: String, n := 0, house := "divan") -> String:
	var two: Array = Joiner.DYE.get(house, ["5e2a22", "2c3d59"])
	var c := {"w": str(Joiner.WOOD.get(house, "wal")), "t": "brass", "a": Joiner.soft(str(two[0])), "b": Joiner.soft(str(two[1])), "n": n, "z": house, "court": n % 2 == 0}
	match how:
		"rush", "tiana", "three", "fold", "cane":
			return Joiner.stool(k, how, c)
	for q: Array in Cabinet.MAKE.values():      # (or the cabinet-maker, cd_cabinet.gd)
		if q[0] == how:
			return str(Cabinet.new().call(how, k, c))
	return str(Joiner.new().call(how, k, c))


func _row(k: Kit, l: Array, step: float, from: Vector3, to: Vector3) -> void:
	for i in l.size():
		var q: Array = l[i]
		k.put(_made(k, q[0], q[1], q[2]), Transform3D(Basis(Vector3.UP, 0.32 if i % 2 == 0 else -0.28), Vector3((i - (l.size() - 1) * 0.5) * step, 0, 0)))
	_look(from, to)


func _stools(k: Kit) -> void:
	_row(k, [["rush", 0, "divan"], ["tiana", 0, "decree"], ["three", 0, "yard"], ["fold", 0, "guard"], ["cane", 0, "harem"], ["cane", 0, "waiting"]], 0.62, Vector3(0, 1.25, 2.7), Vector3(0, 0.22, 0.0))


func _desks(k: Kit) -> void:
	_row(k, [["desk", 0, "decree"], ["desk", 1, "divan"], ["desk", 2, "divan"]], 1.9, Vector3(0, 1.65, 4.3), Vector3(0, 0.62, 0.0))


func _tables(k: Kit) -> void:
	_row(k, [["low_table", 0, "decree"], ["table", 0, "yard"], ["great_table", 0, "seals"], ["workbench", 0, "yard"], ["bench", 0, "sultan"]], 2.15, Vector3(0, 2.1, 7.2), Vector3(0, 0.45, 0.0))


func _sleep(k: Kit) -> void:
	_row(k, [["bed", 0, "seals"], ["robe_rack", 1, "waiting"], ["shelves", 0, "sea"]], 2.0, Vector3(0, 1.75, 5.2), Vector3(0, 0.85, 0.0))


func _music(k: Kit) -> void:
	_row(k, [["music_rack", 0, "feast"], ["dulcimer", 0, "dome"], ["drum", 0, "court"]], 1.9, Vector3(0, 1.7, 4.9), Vector3(0, 0.90, 0.0))


func _sky(k: Kit) -> void:
	_row(k, [["cage", 0, "cups"], ["astrolabe", 0, "divan"], ["clepsydra", 0, "decree"], ["scale", 0, "mint"], ["lectern", 0, "bowl"]], 1.45, Vector3(0, 1.7, 6.4), Vector3(0, 0.95, 0.0))


func _tools1(k: Kit) -> void:
	_row(k, [["tools", 0, "mint"], ["tools", 1, "yard"], ["tools", 2, "street"]], 1.9, Vector3(0, 1.6, 4.9), Vector3(0, 1.00, 0.0))


func _fires(k: Kit) -> void:
	_row(k, [["samovar", 0, "waiting"], ["hearth", 0, "yard"]], 1.9, Vector3(0, 1.6, 4.0), Vector3(0, 0.85, 0.0))


## the cabinet-maker's (cd_cabinet.gd)
func _lie(k: Kit) -> void:
	_row(k, [["divan", 0, "sultan"], ["takht", 0, "sultan"]], 3.6, Vector3(0, 2.3, 6.6), Vector3(0, 0.42, 0.0))


func _cots(k: Kit) -> void:
	_row(k, [["cot", 0, "waiting"], ["cot", 1, "waiting"], ["cot", 2, "waiting"], ["cot", 0, "street"]], 1.35, Vector3(0, 2.3, 4.6), Vector3(0, 0.22, 0.0))


## coats on their pegs (cd_craft.gd robe), as they hang in eighteen rooms
func _coats(k: Kit) -> void:
	k.wall2(Vector2(-3.0, 0.0), Vector2(3.0, 0.0), Vector2(0, 9), 0.0, 3.0, [], [[0.0, 3.0, "lw.#b99a4c"]])
	k.bx("wal", -2.2, 1.86, 0.0, 2.2, 1.94, 0.024, 0.004, "n")
	var L := [["wo.#5e4430", "wo.#c9bb9d", 1.05], ["wo.#2a4068", "wo.#7e6a4a", 1.08], ["da.#17393b", "da.#7d6a43", 1.42], ["wo.#302b27", "wo.#443d36", 1.42], ["mu.#6d6555", "mu.#6d6555", 1.0], ["wo.#3f4850", "wo.#2a3037", 1.0]]
	for i in L.size():
		var x := (i - 2.5) * 0.66
		k.lathe_z("wal", Vector3(x, 1.90, 0.02), 0.013, 0.085, 10)
		k.put(Craft.robe(k, L[i][0], L[i][1], L[i][2]), Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.0)), Vector3(x, 1.86, 0.10)))
	_look(Vector3(0.3, 1.62, 3.3), Vector3(0, 1.28, 0.0))


func _kept(k: Kit) -> void:
	_row(k, [["reader", 0, "divan"], ["kept_seat", 0, "divan"], ["altar", 0, "sultan"]], 2.35, Vector3(0, 1.9, 7.4), Vector3(0, 1.45, 0.0))


func _cases(k: Kit) -> void:
	_row(k, [["case", 0, "divan"], ["nard", 0, "cups"], ["creel", 0, "sultan"], ["case", 0, "waiting"], ["privy", 0, "sultan"]], 1.45, Vector3(0, 1.8, 5.6), Vector3(0, 0.62, 0.0))


func _flaskwall(k: Kit) -> void:
	k.put(_made(k, "flasks", 0, "sultan"), Transform3D(Basis(Vector3.UP, 0.22), Vector3.ZERO))
	_look(Vector3(0, 1.75, 4.1), Vector3(0, 1.25, 0.0))


func _racks2(k: Kit) -> void:
	_row(k, [["arms", 0, "gate"], ["bows", 0, "wheel"], ["herbs", 0, "wheel"]], 2.15, Vector3(0, 1.8, 5.6), Vector3(0, 1.05, 0.0))


func _pillars(k: Kit) -> void:
	_row(k, [["pillar", 0, "divan"], ["sorting", 0, "mint"], ["charts", 0, "divan"]], 2.6, Vector3(0.2, 2.6, 7.0), Vector3(0.2, 1.35, 0.0))


func _beastnear(k: Kit) -> void:
	for q: Array in [[-0.95, 0.60, false], [0.10, 1.45, false], [1.10, 0.35, true]]:
		k.push(Transform3D(Basis(Vector3.UP, q[1]), Vector3(q[0], 0.62, 0.0)))
		Beast.head(k, "pach.#8a7360", "le.#5f381c", q[2])
		k.pop()
	_look(Vector3(0.1, 0.80, 2.5), Vector3(0.1, 0.60, 0.0))
