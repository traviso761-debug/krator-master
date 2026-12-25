extends SceneTree
## height_at is the ground that is drawn, in the towns on Mav's Refuge's terrain (Mav's Refuge, Girder, Pinnacle Rock) and in
## Skywatch, which has its own. The near ground is a mesh of square cells (12.5 m; Skywatch's 4 m), each split into two
## triangles; height_at must split them along the same diagonal. Until 2026-12-25 it took the other one, and on sloping
## cells was off by metres. Each town's terrain is built alone, rays are cast down on it (its collider is the drawn mesh),
## and the height hit is compared with height_at. (Skywatch leaves the cells over its basement portals out of the mesh: no rays there.)
##   godot --headless --path godot --script res://tests/drawn_ground_test.gd

const TOWNS := {
	"mavs_refuge": ["res://mavs_refuge/mr_layout.gd", "res://mavs_refuge/mr_terrain_trees.gd"],
	"girder": ["res://girder/gi_layout.gd", "res://girder/gi_terrain_trees.gd"],
	"pinnacle_rock": ["res://pinnacle_rock/pr_layout.gd", "res://pinnacle_rock/pr_terrain_trees.gd"],
	"skywatch": ["res://skywatch/sw_celestial.gd", "res://skywatch/sw_terrain_flora.gd"],
}
const OFF_M := 0.02
const RAYS := 20000

var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail: String) -> void:
	print("  %s  %s  (%s)" % ["PASS" if cond else "FAIL", label, detail])
	if cond:
		passes += 1
	else:
		fails += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== drawn_ground_test ===")
	for town: String in TOWNS:
		var layout: RefCounted = load(TOWNS[town][0]).new()
		var terrain: RefCounted = load(TOWNS[town][1]).new()
		var mats := MavsRefugeMaterials.new()                 # (one stand-in: none of the town's own are needed)
		mats.mats["timber"] = StandardMaterial3D.new()
		var ground := Node3D.new()
		root.add_child(ground)
		var sky := town == "skywatch"
		var height := Callable(terrain, "height_at") if sky else func(x: float, z: float) -> float: return terrain.call("height_at", layout, x, z)
		var corner := Callable(terrain, "raw_height_at") if sky else Callable(layout, "terrain_h")     # (the height a cell's corner is drawn at)
		if sky:
			layout.call("setup", null)                       # (its sky, by which the minarets' pinnacles stand)
			terrain.call("configure_spurs", layout.call("get_minaret_blueprint_specs"))
			terrain.call("_build_near_and_far_terrain", ground, mats)
		else:
			layout.call("build_all")
			terrain.call("_build_terrain_and_far_skirt", layout, mats, ground)
		await physics_frame
		await physics_frame
		var space := ground.get_world_3d().direct_space_state
		var half: float = terrain.get("_near_half" if sky else "NEAR_HALF") - 1.0
		var step: float = terrain.get("_near_step" if sky else "NEAR_STEP")
		var rng := RandomNumberGenerator.new()
		rng.seed = 41
		var rays := 0
		var hits := 0
		var off := 0
		var worst := 0.0
		var worst_at := Vector2.ZERO
		var other := 0.0                      # how far the other diagonal would be off, at most: the check has slopes to see
		for i: int in range(RAYS):
			var p := Vector2(rng.randf_range(-half, half), rng.randf_range(-half, half))
			var mid := ((p / step).floor() + Vector2(0.5, 0.5)) * step
			if sky and terrain.call("is_mesa_basement_portal_quad", mid.x, mid.y):
				continue
			rays += 1
			var ray := PhysicsRayQueryParameters3D.create(Vector3(p.x, 2000.0, p.y), Vector3(p.x, -2000.0, p.y))
			var hit := space.intersect_ray(ray)
			if hit.is_empty() or not (hit["collider"] as Node).has_meta("krator_ground"):
				continue
			hits += 1
			var y: float = (hit["position"] as Vector3).y
			var d := absf(float(height.call(p.x, p.y)) - y)
			off += 1 if d > OFF_M else 0
			if d > worst:
				worst = d
				worst_at = p
			other = maxf(other, absf(_other_diagonal(corner, p, step) - y))
		ok("%s: height_at is the drawn ground" % town, rays > RAYS * 0.9 and hits == rays and off == 0, "%d of %d rays hit, %d more than %.0f cm off, %.3f m at most, at (%.0f, %.0f)" % [hits, rays, off, OFF_M * 100.0, worst, worst_at.x, worst_at.y])
		ok("NEG %s: the cells split along the other diagonal are found" % town, other > 0.5, "%.2f m off at most" % other)
		ground.free()
	print("=== drawn_ground_test: %d passed, %d failed ===" % [passes, fails])
	quit(0 if fails == 0 else 1)


## the ground if each cell were split from its north-west to its south-east corner, as the old height_at had it
func _other_diagonal(corner: Callable, p: Vector2, step: float) -> float:
	var c := (p / step).floor() * step          # (the grid runs through the origin)
	var f := (p - c) / step
	var a: float = corner.call(c.x, c.y)
	var e: float = corner.call(c.x + step, c.y + step)
	if f.x <= f.y:
		var s: float = corner.call(c.x, c.y + step)
		return a + f.y * (s - a) + f.x * (e - s)
	var t: float = corner.call(c.x + step, c.y)
	return a + f.x * (t - a) + f.y * (e - t)
