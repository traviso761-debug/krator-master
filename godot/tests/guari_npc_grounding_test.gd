extends SceneTree
## Regression test for Guari & XaPlacedCitySim upward-teleporting NPCs (`godot/tests/guari_npc_grounding_test.gd`).
## Verifies across real physics frames (matching per-frame `tick_frame`) that:
##   1. Negative: an unguarded plinth raycast (`gy + 14.0 -> gy - 1.5`) hits the NPC's own `TalkHitbox`
##      `StaticBody3D` capsule (+1.84 m/frame) and rapidly teleports the NPC upward through the air;
##   2. Positive: `XaPlacedCitySim._stand_y` excludes and caches `TalkHitbox` & `CharacterBody3D` walker colliders,
##      keeping `actor.position.y == 3503.40` across 20 physics frames;
##   3. Full `GuariSim` + `KratorSimCrowd` on `guari-laid.json`: every walking/standing outdoor citizen stays
##      grounded on the plaza (`max_walk_agl < 0.05 m`).

const XaPlacedCitySim := preload("res://xanadu/xa_placed_city_sim.gd")
const GuariSim := preload("res://guari/gu_sim.gd")

var passed := 0
var failed := 0
var stage := 0
var step_k := 0
var neg_y := 3503.4
var max_dev := 0.0

var world_root: Node3D = null
var sim_node: Node3D = null
var crowd_root: Node3D = null
var actor_node: Node3D = null
var talk_sb: StaticBody3D = null
var gu_sim: Node3D = null
var gu_crowd: KratorSimCrowd = null

func _check(ok: bool, msg: String, detail: String = "") -> void:
	if ok:
		passed += 1
		print("PASS  ", msg, ("  (" + detail + ")") if detail != "" else "")
	else:
		failed += 1
		push_error("FAIL  " + msg + (("  (" + detail + ")") if detail != "" else ""))

func _initialize() -> void:
	world_root = Node3D.new()
	root.add_child(world_root)

	var ground_sb := StaticBody3D.new()
	ground_sb.name = "GroundBody"
	var ground_cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400.0, 2.0, 400.0)
	ground_cs.shape = box
	ground_sb.position = Vector3(0.0, 3502.4, 0.0)
	ground_sb.add_child(ground_cs)
	world_root.add_child(ground_sb)

	crowd_root = Node3D.new()
	crowd_root.name = "SimCrowdMock"
	world_root.add_child(crowd_root)

	sim_node = XaPlacedCitySim.new()
	sim_node.set("crowd", crowd_root)
	world_root.add_child(sim_node)

	actor_node = Node3D.new()
	actor_node.name = "GuariCit_00"
	actor_node.position = Vector3(12.0, 3503.4, -8.0)
	crowd_root.add_child(actor_node)

	talk_sb = StaticBody3D.new()
	talk_sb.name = "TalkHitbox"
	talk_sb.set_meta("krator_talk_npc", "GuariCit_00")
	var talk_cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.84
	talk_cs.shape = cap
	talk_cs.position = Vector3(0.0, 0.92, 0.0)
	talk_sb.add_child(talk_cs)
	actor_node.add_child(talk_sb)

func _process(_dt: float) -> bool:
	step_k += 1
	if stage == 0:
		if step_k < 4:
			return false
		# Negative: unguarded raycast across 7 real frames climbs +1.84 m every frame
		var space := world_root.get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(Vector3(12.0, 3503.4 + 14.0, -8.0), Vector3(12.0, 3503.4 - 1.5, -8.0))
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			neg_y = (hit["position"] as Vector3).y
			actor_node.position.y = neg_y
		if step_k >= 10:
			_check(neg_y > 3512.0, "negative: unguarded plinth raycast hits TalkHitbox and rapidly teleports NPC upward", "climbed_to=%.2f" % neg_y)
			actor_node.position.y = 3503.4
			stage = 1
			step_k = 0
		return false

	if stage == 1:
		if step_k < 2:
			return false
		var sy := float(sim_node.call("_stand_y", Vector2(12.0, -8.0), 3503.4))
		actor_node.position.y = sy
		max_dev = maxf(max_dev, absf(sy - 3503.4))
		if step_k >= 18:
			_check(max_dev < 0.02, "XaPlacedCitySim._stand_y ignores lazily-spawned TalkHitbox capsules across frames", "max_dev=%.4f" % max_dev)
			_check((sim_node.get("not_floor") as Dictionary).has(talk_sb.get_rid()), "TalkHitbox RID is cached into not_floor after first ray encounter")
			var walker := CharacterBody3D.new()
			var wcs := CollisionShape3D.new()
			var wcap := CapsuleShape3D.new()
			wcap.radius = 0.36
			wcap.height = 1.74
			wcs.shape = wcap
			wcs.position = Vector3(0.0, 0.87, 0.0)
			walker.add_child(wcs)
			walker.position = Vector3(12.0, 3503.4, -8.0)
			world_root.add_child(walker)
			stage = 2
			step_k = 0
		return false

	if stage == 2:
		if step_k < 3:
			return false
		var sy_w := float(sim_node.call("_stand_y", Vector2(12.0, -8.0), 3503.4))
		_check(absf(sy_w - 3503.4) < 0.02, "XaPlacedCitySim._stand_y ignores CharacterBody3D walker collider", "sy=%.3f" % sy_w)
		var laid_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/guari/guari-laid.json"))
		gu_crowd = KratorSimCrowd.new()
		gu_crowd.external_sim_driven = true
		gu_crowd.ground_fn = func(_x: float, _z: float) -> float: return 3503.4
		world_root.add_child(gu_crowd)
		var adapted: Array = GuariSim.adapt(laid_doc, func(_x: float, _z: float) -> float: return 3503.4)
		gu_sim = GuariSim.new()
		world_root.add_child(gu_sim)
		gu_sim.call("setup_simulation", adapted[0], adapted[1], 30.0, 9.5, gu_crowd)
		stage = 3
		step_k = 0
		return false

	if stage == 3:
		gu_sim.call("tick_frame", 1.0 / 30.0, 30.0, 9.5 + float(step_k) * 0.001, Vector3(0.0, 3505.0, 0.0))
		if step_k < 35:
			return false
		var vis_n := 0
		var max_walk_agl := 0.0
		for e_v: Variant in gu_crowd.npcs:
			var e: Dictionary = e_v
			var act := e.get("actor") as Node3D
			if act != null and act.visible:
				vis_n += 1
				if not e.has("seat_k"):
					max_walk_agl = maxf(max_walk_agl, absf(act.position.y - 3503.4))
		_check(vis_n >= 10, "GuariSim embodies outdoor citizens around Great Plaza", "vis_n=%d" % vis_n)
		_check(max_walk_agl < 0.02, "Every standing/walking Guari citizen stays strictly at ground height (0 upward drift)", "max_walk_agl=%.4f" % max_walk_agl)
		print("guari_npc_grounding_test: %d passed, %d failed" % [passed, failed])
		quit(0 if failed == 0 else 1)
		return true

	return false
