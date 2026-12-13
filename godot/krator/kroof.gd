class_name KratorRoof
extends RefCounted
## Production Godot 4.7.2 Weighted Straight-Skeleton Roof & Dihedral Curvature Module (`godot/krator/kroof.gd`).
## Twin of `core/roof/10-core-roof.js` (`KROOF.straightSkeleton`):
##   - `build_straight_skeleton_roof`: Event-driven LAV 2D Weighted Straight-Skeleton roof generator (handling both
##     Edge-Collapse and Reflex-Split events on convex, angled trapezoid, L-, T-, and U-footprints) with hollow eave
##     soffits, world-metre slope-aligned tile UVs, and 3D ridge/hip caps in strict Vulkan CW winding.
##   - `bake_mesh_cavity_curvature`: Welds shared vertex positions to compute dihedral convex arris wear (`COLOR.r`),
##     ground/cavity ambient occlusion (`COLOR.g`), and concave valley mortar grime (`COLOR.b`).

static func build_straight_skeleton_roof(
	poly_xz: PackedVector2Array,
	edge_weights: PackedFloat32Array,
	eave_y: float,
	slope_tan: float,
	overhang_m: float,
	mat_tile: Material,
	mat_soffit: Material,
	mat_ridge: Material
) -> Dictionary:
	return KProtoArch.build_straight_skeleton_roof(
		poly_xz, edge_weights, eave_y, slope_tan, overhang_m, mat_tile, mat_soffit, mat_ridge
	)


static func bake_mesh_cavity_curvature(src_mesh: ArrayMesh, ground_y := 0.0, ao_height := 2.6) -> ArrayMesh:
	return KProtoArch.bake_mesh_cavity_curvature(src_mesh, ground_y, ao_height)


static func l_footprint(main_w: float, main_d: float, wing_w: float, wing_d: float, side := 1) -> PackedVector2Array:
	var hw := main_w * 0.5
	var hd := main_d * 0.5
	if side >= 0:
		return PackedVector2Array([
			Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd + wing_d),
			Vector2(hw - wing_w, hd + wing_d), Vector2(hw - wing_w, hd), Vector2(-hw, hd)
		])
	return PackedVector2Array([
		Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(hw, hd),
		Vector2(-hw + wing_w, hd), Vector2(-hw + wing_w, hd + wing_d), Vector2(-hw, hd + wing_d)
	])


static func gable_weights(n: int, gable_edges: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(maxi(n, 0))
	for i in out.size():
		out[i] = 1.0
	for ge in gable_edges:
		var idx := int(ge)
		if idx >= 0 and idx < out.size():
			out[idx] = 25.0
	return out
