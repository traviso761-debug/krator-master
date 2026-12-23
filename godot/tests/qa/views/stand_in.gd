extends "res://tests/qa/views/esper_town.gd"
## A toy world for the random-view check's own test (random_views_test.gd): 800 m of ground with a hill, a pond, a cliff, a
## street between two rows of houses, a solid rock, and a sealed court. `faults` breaks it on purpose.

const HALF := 400.0
var faults := {}                  # "never_loads": true; "everywhere_wet": true; "sealed": true
var _asked := 0


class World extends Node3D:
	var walker: CharacterBody3D
	var cam: Camera3D
	var yaw := 0.0
	var pitch := 0.0
	var hour := 12.0
	var metrics := {"ground_loaded": true}

	static func h(x: float, z: float) -> float:
		var y := 26.0 * exp(-(Vector2(x - 220.0, z - 180.0).length_squared()) / 6000.0)      # a hill
		y -= 5.0 * exp(-(Vector2(x + 180.0, z + 150.0).length_squared()) / 900.0)             # the pond's bowl
		if x < -300.0:
			y += minf(60.0, (-300.0 - x) * 4.0)                                               # the cliff
		return y

	func box(nm: String, at: Vector3, size: Vector3) -> void:
		var b := StaticBody3D.new()
		b.name = nm
		var s := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = size
		s.shape = bx
		b.add_child(s)
		var m := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		m.mesh = bm
		b.add_child(m)
		add_child(b)
		b.global_position = at

	func _ready() -> void:
		var g := StaticBody3D.new()
		g.name = "Ground"
		var cs := CollisionShape3D.new()
		var hm := HeightMapShape3D.new()
		hm.map_width = 801
		hm.map_depth = 801
		var d := PackedFloat32Array()
		for j in 801:
			for i in 801:
				d.append(h(i - 400.0, j - 400.0))
		hm.map_data = d
		cs.shape = hm
		g.add_child(cs)
		add_child(g)
		for k in 6:
			box("HouseN%d" % k, Vector3(-50 + k * 20, 3, -9), Vector3(16, 8, 8))
			box("HouseS%d" % k, Vector3(-50 + k * 20, 3, 9), Vector3(16, 8, 8))
		box("Rock", Vector3(100, 4, 60), Vector3(14, 10, 14))
		for w: Array in [[Vector3(104, 2, -60), Vector3(1, 6, 9)], [Vector3(96, 2, -60), Vector3(1, 6, 9)], [Vector3(100, 2, -64), Vector3(9, 6, 1)], [Vector3(100, 2, -56), Vector3(9, 6, 1)]]:
			box("Court", w[0], w[1])
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-45, 30, 0)
		add_child(sun)
		walker = CharacterBody3D.new()
		walker.floor_max_angle = deg_to_rad(54.0)
		var c := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.36
		cap.height = 1.74
		c.shape = cap
		c.position = Vector3(0, 0.87, 0)
		walker.add_child(c)
		add_child(walker)
		cam = Camera3D.new()
		add_child(cam)
		cam.current = true

	func _physics_process(dt: float) -> void:
		walker.velocity = Vector3(0, -0.5 if walker.is_on_floor() else maxf(walker.velocity.y - 20.0 * dt, -40.0), 0)
		walker.move_and_slide()
		cam.global_position = walker.global_position + Vector3(0, 1.62, 0)
		cam.rotation = Vector3(pitch, yaw, 0)


func scene_path() -> String:
	return "stand-in"


func needed_files() -> Array[String]:
	return []


func broken() -> String:
	return ""


func height(p: Vector2) -> float:
	return World.h(p.x, p.y)


func half_extent() -> float:
	return HALF


func off_ground(p: Vector2) -> bool:
	return absf(p.x) > HALF - 20.0 or absf(p.y) > HALF - 20.0


func water_depth(p: Vector2) -> float:
	if faults.has("everywhere_wet"):
		return 3.0
	return maxf(-1.0 - height(p), 0.0)


func start_cluster(_rng: RandomNumberGenerator, _index: int) -> void:
	home_name = "the toy town"
	home_r = 70.0


func _open_reach() -> Vector2:
	return Vector2(250.0, 620.0)        # past the edge, onto the cliff, into the pond: refused, with the reason


func propose(group: String, rng: RandomNumberGenerator) -> Dictionary:
	if faults.has("sealed"):
		return {"at": Vector2(100, -60), "yaw": 0.0, "spread": PI, "near": "the court"}
	return super.propose(group, rng)


func bad_spots() -> Array:
	return [{"what": "in the rock", "at": Vector2(100, 60)}, {"what": "in the pool", "at": Vector2(-180, -150)},
		{"what": "in the sealed court", "at": Vector2(100, -60)}, {"what": "past the edge", "at": Vector2(900, 0)}, {"what": "in the open", "at": Vector2(0, 120)}]


func ways() -> Array:
	return [[[[-60.0, 0.0], [60.0, 0.0]], 6.0, "the toy street"]]


func _water_points(_rng: RandomNumberGenerator) -> Array:
	return [[Vector2(-180, -150), 0.0, "the pool"]]


func go(p: Vector2, yaw: float, pitch: float, hour: float) -> void:
	scene.set("hour", hour)
	aim(yaw, pitch)
	walker().global_position = Vector3(p.x, height(p) + 0.6, p.y)
	walker().velocity = Vector3.ZERO
	_asked = 0


func not_loaded() -> String:
	_asked += 1
	if faults.has("never_loads"):
		return "the toy ground is still being built"
	return "" if _asked > 5 else "the toy ground is still being built"
