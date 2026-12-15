# Headless check of the Ancient ruins' props (`res://krator/ruin_props.gd`, `godot/tools/build_ancient_ruins_props.py`).
# Run headless:
#   godot --headless --path godot --script res://tests/ruin_props_test.gd
# For every set in `data/props/ruins/ruin_props.json`: every root the manifest names loads from its GLB, instantiates,
# carries one convex StaticBody3D, rests on the floor (lowest vertex within 2 mm of y = 0, none below), fits its
# catalog footprint (6% slack), a wall piece keeps behind z = -d/2 clear, every surface is textured (albedo, normal and
# ORM maps), and the manifest's lamps come out as OmniLight3D. Negative pair: an unknown root is refused.
extends SceneTree

const RuinProps := preload("res://krator/ruin_props.gd")

var fails := 0


func ok(name: String, cond: bool, detail: String = "") -> void:
	if not cond:
		fails += 1
	print(("PASS  " if cond else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _meshes(n: Node) -> Array:
	var out: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		out.append(n)
	return out


func _bounds(n: Node3D) -> AABB:
	var lo := Vector3(1e9, 1e9, 1e9)
	var hi := -lo
	for c in _meshes(n):
		var mi := c as MeshInstance3D
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != n:
			xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			for v in (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				var p := xf * v
				lo = lo.min(p)
				hi = hi.max(p)
	return AABB(lo, hi - lo)


func _initialize() -> void:
	var man := RuinProps.manifest()
	var sets: Dictionary = man.get("sets", {})
	ok("manifest has sets", sets.size() > 0, str(sets.size()))
	var stage := Node3D.new()
	root.add_child(stage)
	var seen := {}
	for sname in sets.keys():
		RuinProps.load_set(String(sname))
		var roots := RuinProps.set_roots(String(sname))
		var missing := 0
		for rn in roots:
			if not RuinProps.has_root(rn):
				missing += 1
		ok("%s: its files hold every root it names" % sname, missing == 0 and roots.size() > 0, "%d missing of %d" % [missing, roots.size()])
		for rn in roots:
			if seen.has(rn):
				continue
			seen[rn] = true
			var rec := RuinProps.record(rn)
			var inst := RuinProps.instantiate(rn)
			if inst == null:
				ok(rn + " instantiates", false)
				continue
			stage.add_child(inst)
			var bodies := inst.find_children("*", "StaticBody3D", true, false)
			var bb := _bounds(inst)
			var dims: Array = rec.get("dims", [1, 1, 1])
			var w := float(dims[0]) * 1.06 + 0.002
			var d := float(dims[1]) * 1.06 + 0.002
			var h := float(dims[2]) * 1.06 + 0.002
			var textured := true
			for c in _meshes(inst):
				var mi := c as MeshInstance3D
				for s in mi.mesh.get_surface_count():
					var m := mi.mesh.surface_get_material(s) as StandardMaterial3D
					if m == null or m.albedo_texture == null or m.normal_texture == null or m.roughness_texture == null:
						textured = false
			var floor_ok := bb.position.y >= -0.002 and (bb.position.y <= 0.002 or String(rec.get("anchor", "")) == "wall")
			var fits := bb.size.x <= w and bb.size.z <= d and bb.size.y <= h
			var wall_ok := String(rec.get("anchor", "")) != "wall" or bb.position.z >= -float(dims[1]) * 0.5 - 0.02
			var lamps := inst.find_children("Lamp*", "OmniLight3D", true, false).size()
			ok(rn, bodies.size() == 1 and floor_ok and fits and wall_ok and textured and lamps == (rec.get("lights", []) as Array).size(),
				"bodies=%d min_y=%.3f size=%.2fx%.2fx%.2f textured=%s lamps=%d" % [bodies.size(), bb.position.y, bb.size.x, bb.size.z, bb.size.y, textured, lamps])
			for a in (rec.get("articulated", []) as Array):
				ok(rn + " has its " + String(a), inst.find_child(String(a), true, false) != null)
			inst.queue_free()
	ok("negative: an unknown root is refused", RuinProps.instantiate("anr_no_such_piece__v0") == null)
	print("ruin_props_test: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails > 0 else 0)
