extends "res://girder/gi_terrain_trees.gd"
## Savanna-Hyperjungle Ecotone Valley Terrain (`±1,600 m` detailed + `±3,600 m` far rim),
## South Spring Irrigation Stream & Spillway Cascade, 5 Canonical Water Basins (`South Spring`,
## `West Seep Pond`, `Dragonfly Breeding Pond`, `Deep Root Rain Pool` & `Heart Sky-Pool`),
## 3 Walkable Stream Bridges, 40 Margin Hypertrees (`32%` Gate Baobabs), and Strict Flora Keepouts
## for Godot-Native Pinnacle Rock (`Tsé-Íí'áh`).


func build_all(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	terrain_root: Node3D,
	water_root: Node3D,
	trees_root: Node3D,
	flora_root: Node3D
) -> void:
	super.build_all(layout, mat_lib, terrain_root, water_root, trees_root, flora_root)
	_build_pinnacle_ponds(layout, mat_lib, water_root)


func _build_pinnacle_ponds(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	water_root: Node3D
) -> void:
	if not ("water_ponds" in layout):
		return
	var ponds_arr: Array = layout.get("water_ponds")
	var still_mat := ShaderMaterial.new()
	still_mat.shader = WATER_STILL_SHADER

	var pond_st := SurfaceTool.new()
	pond_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rim_st := SurfaceTool.new()
	rim_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for wp_v: Variant in ponds_arr:
		var wp: Dictionary = wp_v
		var wx: float = float(wp["x"])
		var wz: float = float(wp["z"])
		var rx: float = float(wp["rx"])
		var rz: float = float(wp["rz"])
		var wy: float = float(wp.get("y", height_at(layout, wx, wz) + 1.05))
		if str(wp["kind"]) == "ground":
			# Rim sampled outside the carved depression so water sits cleanly inside its basin!
			var edge_y: float = height_at(layout, wx + rx * 1.25, wz) - 0.55
			wy = edge_y
		var n_seg: int = 24
		var c_p := Vector3(wx, wy, wz)
		for si: int in range(n_seg):
			var a0: float = float(si) / float(n_seg) * TAU
			var a1: float = float(si + 1) / float(n_seg) * TAU
			var p0 := Vector3(wx + cos(a0) * rx, wy, wz + sin(a0) * rz)
			var p1 := Vector3(wx + cos(a1) * rx, wy, wz + sin(a1) * rz)
			_emit_tri_outward(pond_st, c_p, Vector3.UP, Vector2(0.5, 0.5), p0, Vector3.UP, Vector2(0.5 + 0.5 * cos(a0), 0.5 + 0.5 * sin(a0)), p1, Vector3.UP, Vector2(0.5 + 0.5 * cos(a1), 0.5 + 0.5 * sin(a1)), Vector3.UP)
			if str(wp["kind"]) != "ground":
				var seg_v: Vector3 = p1 - p0
				_add_oriented_box_mesh(rim_st, (p0 + p1) * 0.5 - Vector3(0.0, 0.12, 0.0), seg_v.normalized(), Vector3.UP, seg_v.length() + 0.12, 0.42, 0.55)

	var pm: ArrayMesh = pond_st.commit()
	if pm.get_surface_count() > 0:
		var pmi := MeshInstance3D.new()
		pmi.name = "PinnacleStillWaterPonds"
		pmi.mesh = pm
		pmi.material_override = river_mat if river_mat != null else still_mat
		pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water_root.add_child(pmi)
		stats["water_meshes"] = int(stats.get("water_meshes", 0)) + 1

	var rm: ArrayMesh = rim_st.commit()
	if rm.get_surface_count() > 0:
		var rmi := MeshInstance3D.new()
		rmi.name = "PinnaclePoolRims"
		rmi.mesh = rm
		rmi.material_override = mat_lib.get_mat("mesa_cut_ashlar")
		water_root.add_child(rmi)
