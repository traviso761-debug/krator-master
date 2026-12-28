extends RefCounted
## Eidolon's Citadel and garrison (settlements/eidolon/PLAN.md sections 2, 4.1 and 8), records in, nodes out:
##   THE CITADEL   the refurbished Arckibuz (kits/ancients targets/arckibuz, d=3), the region's own export
##                 (godot/data/catch-bowl/arcologies/arckibuz.glb), seated with its rim (28 m in the kit's frame) on the
##                 town's datum (ground.json citadel.origin_y) and on the frame's axes (the frame is the Citadel's: no yaw here).
##                 The ground bake dug its pit and moat to the kit's levels 0.15 m under the kit's own ground. Where the kit's
##                 export carries its desert mesa (a mesh over 600 m square and under 35 m tall: the rim's paving is 410 x 490 m), that mesh is hidden:
##                 the town's pad is the ground there
##   ITS COLLIDERS the pit's four cliff faces and the rim's parapet edge as boxes (the walker does not fall into the pit)
##   THE GARRISON  the parked walkers and vehicles (eidolon-laid.json garrison: '<collection>:<key>#<v>' prototypes of the
##                 vehicles packs, godot/data/vehicles/), each on the ground under it; no patrols (that is the sim's)
var stats := {"citadel": 0, "citadel_meshes": 0, "mesa_hidden": 0, "citadel_colliders": 0, "garrison": 0, "garrison_missing": 0}
var citadel: Node3D = null


func build(town: RefCounted, ground: RefCounted, root: Node3D) -> void:
	var meta: Dictionary = ground.get("meta")
	var c: Dictionary = meta.get("citadel", {})
	var glb := str(c.get("glb", "res://data/catch-bowl/arcologies/arckibuz.glb"))
	if FileAccess.file_exists(glb):
		citadel = Node3D.new()
		citadel.name = "Citadel"
		citadel.position = Vector3(0.0, float(c.get("origin_y", 0.0)), 0.0)
		var built := KratorGltf.build(glb)
		built.name = "Arckibuz"
		citadel.add_child(built)
		root.add_child(citadel)
		stats["citadel"] = 1
		_hide_mesa(citadel, float(c.get("pit_half", 114.0)))
	_colliders(root, c)
	_garrison(town, ground, root)


func _hide_mesa(n: Node, pit_half: float) -> void:
	if n is MeshInstance3D:
		stats["citadel_meshes"] += 1
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			var bb: AABB = mi.mesh.get_aabb()
			# the mesa is 720 m square; the rim's paving (about 410 x 490 m) is not the mesa
			if bb.size.x > 600.0 and bb.size.z > 600.0 and bb.size.y < 35.0:
				mi.visible = false
				stats["mesa_hidden"] += 1
	for ch in n.get_children():
		_hide_mesa(ch, pit_half)


## the pit's cliff faces (from the moat floor to the rim) and a waist-high parapet box along the rim's edge, both volumetric
func _colliders(root: Node3D, c: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = "CitadelCollision"
	root.add_child(body)
	var rim := float(c.get("rim_y", 0.0))
	var pit := float(c.get("pit_y", rim - 27.8))
	var h := float(c.get("pit_half", 114.0))
	for k in range(4):
		var ry := PI * 0.5 * k
		var out := Vector3(sin(ry), 0.0, cos(ry))
		for part: Array in [[pit, rim + 1.1, 1.2]]:
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(h * 2.0 + 2.4, float(part[1]) - float(part[0]), float(part[2]))
			cs.shape = bs
			cs.transform = Transform3D(Basis(Vector3.UP, ry), out * (h + 0.6) + Vector3(0.0, (float(part[0]) + float(part[1])) * 0.5, 0.0))
			body.add_child(cs)
			stats["citadel_colliders"] += 1


func _garrison(town: RefCounted, ground: RefCounted, root: Node3D) -> void:
	var laid: Dictionary = town.get("laid")
	var recs: Array = laid.get("garrison", [])
	if recs.is_empty():
		return
	var vl := KratorVehiclesLoader.new()
	var cols := {}
	for r_v: Variant in recs:
		var pid := str((r_v as Dictionary)["proto"])
		vl.only_protos[pid] = true
		cols[pid.get_slice(":", 0)] = true
	for col: String in cols.keys():
		vl.ensure_collection(col)
	var g := Node3D.new()
	g.name = "Garrison"
	root.add_child(g)
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		var pid := str(r["proto"])
		if not vl.protos.has(pid):
			stats["garrison_missing"] += 1
			continue
		var P: Dictionary = vl.protos[pid]
		var n := Node3D.new()
		n.name = str(r["id"]).replace(".", "_")
		for s_v: Variant in P["surfaces"]:
			var mi := MeshInstance3D.new()
			mi.mesh = (s_v as Dictionary)["array_mesh"]
			n.add_child(mi)
		var x := float(r["x"])
		var z := float(r["z"])
		n.position = Vector3(x, float(ground.call("height_at", x, z)), z)
		n.rotation.y = float(r.get("ry", 0.0))
		g.add_child(n)
		stats["garrison"] += 1
