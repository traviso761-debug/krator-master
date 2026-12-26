extends MultiMeshInstance3D
## DREAMLIKE FLOATING BLOSSOM PETALS & SUNLIT POLLEN MOTES (godot/xanadu/xa_dream_air.gd).
## Single 1-draw-call MultiMeshInstance3D with 220 curved 4-triangle quads wrapped around CAMERA_POSITION_WORLD inside
## shaders/xa_dream_motes.gdshader (zero CPU _process tick, shadows off, <0.06 ms GPU cost).

const SHADER := preload("res://shaders/xa_dream_motes.gdshader")
const COUNT := 160


func _init() -> void:
	name = "XanaduDreamMotes"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Tight local box around Camera3D parent (-Z forward) so Forward+ octree culling never puts this node in the 32 km root bucket
	custom_aabb = AABB(Vector3(-24.0, -14.0, -30.0), Vector3(48.0, 28.0, 38.0))
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	material_override = mat
	# (2026-12-26) a mote is a grain that catches the sun and a petal the size of a petal. Two hands' breadths across, against the open sky they read as
	# snowballs and as pale discs hung in the air; with the land's new light (xa_look.gd DAY), --old-light keeps the old sizes
	var a := OS.get_cmdline_user_args()
	if a.has("--soils") and not a.has("--old-light"):
		mat.set_shader_parameter("mote_r", Vector2(0.006, 0.013))
		mat.set_shader_parameter("petal_r", Vector2(0.018, 0.034))

	# Tiny 5-vertex, 4-triangle cupped diamond/petal mesh (VERTEX in [-1..1]^2, gently bowed in +Z)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(0.0, 0.0, 0.35),
		Vector3(-1.0, -1.0, -0.15),
		Vector3(1.0, -1.0, -0.15),
		Vector3(1.0, 1.0, -0.15),
		Vector3(-1.0, 1.0, -0.15),
	])
	arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([
		Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK,
	])
	arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([
		Vector2(0.5, 0.5),
		Vector2(0.0, 0.0),
		Vector2(1.0, 0.0),
		Vector2(1.0, 1.0),
		Vector2(0.0, 1.0),
	])
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([
		0, 2, 1,
		0, 3, 2,
		0, 4, 3,
		0, 1, 4,
	])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = false
	mm.mesh = mesh
	mm.instance_count = COUNT
	var buf := PackedFloat32Array()
	buf.resize(COUNT * 12)
	for i in COUNT:
		var b := i * 12
		buf[b] = 1.0
		buf[b + 5] = 1.0
		buf[b + 10] = 1.0
	mm.buffer = buf
	multimesh = mm
