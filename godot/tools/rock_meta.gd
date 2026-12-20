extends SceneTree
## Writes the measured half of godot/assets/third-party/rocks/rocks.json ("meta"): per rock of every rock set its AABB, plan
## radius, height, triangle count and 26 support points (the vertex furthest along each of 26 directions, in the mesh's own
## frame), so the planner (krator/rocks/krock_scatter.gd) seats a rock under any rotation without loading its mesh.
## The hand-written half (classes, palettes, look rules, recipes) is kept as it is.
##   godot --headless --path godot -s res://tools/rock_meta.gd

const KTP := preload("res://krator/kthirdparty.gd")
const OUT := "res://assets/third-party/rocks/rocks.json"


static func dirs26() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for x in [-1, 0, 1]:
		for y in [-1, 0, 1]:
			for z in [-1, 0, 1]:
				if x == 0 and y == 0 and z == 0:
					continue
				out.append(Vector3(x, y, z).normalized())
	return out


static func measure(mesh: ArrayMesh) -> Dictionary:
	var D := dirs26()
	var best: Array = []
	var bestd: Array = []
	for d in D:
		best.append(Vector3.ZERO)
		bestd.append(-INF)
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var rxz := 0.0
	var tris := 0
	for s in mesh.get_surface_count():
		var a := mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		tris += ((a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if a[Mesh.ARRAY_INDEX] != null else v.size()) / 3
		for p in v:
			lo = lo.min(p)
			hi = hi.max(p)
			for k in D.size():
				var dd := p.dot(D[k])
				if dd > float(bestd[k]):
					bestd[k] = dd
					best[k] = p
	for p in best:
		rxz = maxf(rxz, Vector2(p.x, p.z).length())
	var sup: Array = []
	for p: Vector3 in best:
		sup.append([snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)])
	return {"aabb": [snappedf(lo.x, 0.001), snappedf(lo.y, 0.001), snappedf(lo.z, 0.001), snappedf(hi.x - lo.x, 0.001), snappedf(hi.y - lo.y, 0.001), snappedf(hi.z - lo.z, 0.001)],
		"r": snappedf(rxz, 0.001), "h": snappedf(hi.y - lo.y, 0.001), "tris": tris, "sup": sup}


func _initialize() -> void:
	var doc: Dictionary = {}
	if FileAccess.file_exists(OUT):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(OUT))
		if v is Dictionary:
			doc = v
	var meta := {}
	var C := KTP.cfg()
	for rs: String in C.get("rock_sets", {}):
		for rid: String in KTP.rock_ids(rs):
			var m := KTP.rock_mesh(rs, rid)
			if m == null:
				push_error("rock_meta: no mesh " + rs + "/" + rid)
				continue
			meta[rs + "/" + rid] = measure(m)
	doc["meta"] = meta
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, "  ", false) + "\n")
	f.close()
	print("rock_meta: %d rocks measured" % meta.size())
	for k: String in meta:
		var e: Dictionary = meta[k]
		print("  %-48s r %6.2f h %6.2f tris %6d" % [k, e["r"], e["h"], e["tris"]])
	quit(0)
