extends "res://tests/skywatch_stairs_test.gd"
## Where Skywatch's people stand (sw_sim_layer.gd, each place's "spots"), headless:
##   <godot> --headless --path godot --script res://tests/skywatch_spots_test.gd
## Nobody is to stand in a table, a bench, a wall or a basin's edge. Those of OPEN still do (read 29 December 2026): the list may only get shorter.
## A place that is mended is taken off it, and the test says so when one is on it for nothing. Each fault is printed with what it lies in.
## The stand-in stalls (sw_stall_*) are left out: they are drawn only where a building pack is missing.
const OPEN := {
	"sw_summit_observatory": [0, 1, 2], "sw_ceremonial_sanctuary": [3], "sw_chief_astronomer_office": [1, 2],
	"sw_hillside_porter_lodge": [0, 1], "sw_hillside_artisan_ateliers": [1], "sw_east_scribe_terrace": [0, 1],
	"sw_historian_telegraph_atelier": [0, 1], "sw_mesa_provisions_cellar": [0, 1], "sw_stepwell_kund": [0, 1], "sw_optics_smithy": [1],
}
const TABLE := Vector3(-6.2, 77.16, 1.6)     # the middle of a table in the observatory, on its floor: for the negative
var body := PhysicsShapeQueryParameters3D.new()


func _run() -> void:
	sim.call("jump_to_clock", 45.0, 9.8)
	sim.call("step_minutes", 1.0)
	body.shape = CapsuleShape3D.new()
	body.shape.radius = 0.2
	body.shape.height = 1.1
	var n := 0
	var fresh: Array = []
	var mended: Array = []
	var known := 0
	for pid: String in sim.get("places"):
		var p: Dictionary = sim.get("places")[pid]
		if pid.begins_with("sw_stall_") or (bool(p.get("indoor", false)) and not bool(p.get("walkable_interior", false))):
			continue
		for i in (p["spots"] as Array).size():
			n += 1
			var what := _stands_in(p["spots"][i])
			var listed: bool = (OPEN.get(pid, []) as Array).has(i)
			if what == "":
				if listed:
					mended.append("%s %d" % [pid, i])
				continue
			print("  %s, spot %d at %s: %s" % [pid, i, p["spots"][i], what])
			if listed:
				known += 1
			else:
				fresh.append("%s %d" % [pid, i])
	ok("somebody's places are there to look at (%d)" % n, n > 400)
	ok("nobody stands in something solid but at the %d places that are known" % known, fresh.is_empty(), str(fresh))
	ok("every place on the list is still at fault (take the mended ones off OPEN)", mended.is_empty(), str(mended))
	ok("NEG one put into the observatory's table is found", _stands_in(TABLE) != "")


## what somebody who stands there stands in, between the knee and the chin (0.45 to 1.55 m over the floor); "" for nothing
func _stands_in(at: Vector3) -> String:
	body.transform.origin = at + Vector3(0.0, 1.0, 0.0)
	var out: Array = []
	for h: Dictionary in root.get_world_3d().direct_space_state.intersect_shape(body, 6):
		var b := h["collider"] as CollisionObject3D
		if b == null or b.name == "TalkHitbox":
			continue
		# (a building is one body of many shapes: the one that was met)
		var cs := b.shape_owner_get_owner(b.shape_find_owner(int(h["shape"]))) as CollisionShape3D
		var s := "its shape %d" % int(h["shape"])
		if cs != null:
			var box := cs.shape as BoxShape3D
			s = "%s, middle at %s" % ["a box %s" % box.size.snapped(Vector3.ONE * 0.01) if box != null else cs.shape.get_class(), cs.global_position.snapped(Vector3.ONE * 0.01)]
		out.append("%s: %s" % [b.get_parent().name, s])
	return "; ".join(out.slice(0, 3)).left(300)
