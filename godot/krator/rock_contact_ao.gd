## THE ROCKS' CONTACT SHADE (2026-12-22; ADDON-EVAL-SIERRA-WATER.md T2, shortlist 8): a box round each instanced rock or
## boulder, drawn with shaders/rock_contact_ao.gdshader, darkens the ground beside it by the rock's occlusion of the sky. The
## report's plan was a horizon-AO bake per terrain chunk; Krator's rocks are instances (the rapids' 18,205 river rocks,
## xa_flora's boulders and stones, streamed by tile), so the shade travels with each instance instead: nothing to bake, nothing
## to stream, and it falls on the grass and the bed under a river as well as the ground.
## A user: one more MultiMeshInstance3D beside a rock's, its MultiMesh holding the same transforms and box_mesh(frame) for its
## mesh, material(frame) on it. `frame` is the rock mesh's own box (its AABB in the mesh's frame): the ellipsoid inside it is
## the occluder. --no-rock-ao: none. (No class_name: preload it, so no editor scan is needed to find it.)
extends RefCounted

const SHADER := preload("res://shaders/rock_contact_ao.gdshader")
const REACH := 3.0          # the box reaches this many radii out (the shader fades the shade out by 3)
const BELOW := 1.4          # and this many under the centre, 2.6 over (a slope's uphill ground stands higher)
const ABOVE := 2.6
static var _mats := {}
static var _meshes := {}


static func on() -> bool:
	return not OS.get_cmdline_user_args().has("--no-rock-ao")


static func _key(frame: AABB) -> String:
	return "%.3f,%.3f,%.3f|%.3f,%.3f,%.3f" % [frame.position.x, frame.position.y, frame.position.z, frame.size.x, frame.size.y, frame.size.z]


## the shade's material for a rock mesh whose box is `frame` (shared per frame)
static func material(frame: AABB) -> ShaderMaterial:
	var k := _key(frame)
	if _mats.has(k):
		return _mats[k]
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.render_priority = -2   # before the water and the rest that blends
	m.set_shader_parameter("ell_c", frame.get_center())
	m.set_shader_parameter("ell_r", (frame.size * 0.5).max(Vector3(1e-3, 1e-3, 1e-3)))
	m.set_shader_parameter("ao_k", 1.0)
	_mats[k] = m
	return m


## the box the shade is drawn in, in the rock mesh's own frame
static func box_mesh(frame: AABB) -> Mesh:
	var k := _key(frame)
	if _meshes.has(k):
		return _meshes[k]
	var r := frame.size * 0.5
	var c := frame.get_center()
	var b := BoxMesh.new()
	b.size = Vector3(2.0 * REACH * r.x, (BELOW + ABOVE) * r.y, 2.0 * REACH * r.z)
	var mesh := ArrayMesh.new()
	var arr := b.get_mesh_arrays()
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var off := c + Vector3(0.0, 0.5 * (ABOVE - BELOW) * r.y, 0.0)
	for i in V.size():
		V[i] += off
	arr[Mesh.ARRAY_VERTEX] = V
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_meshes[k] = mesh
	return mesh


## one node of shade boxes for `count` rocks whose transforms follow (MultiMesh.TRANSFORM_3D's 12 floats each), or null when
## the shade is off
static func instance_for(frame: AABB, buffer: PackedFloat32Array, node_name := "RockAO") -> MultiMeshInstance3D:
	if not on():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = box_mesh(frame)
	mm.instance_count = int(buffer.size() / 12)
	if mm.instance_count > 0:
		mm.buffer = buffer
	var mi := MultiMeshInstance3D.new()
	mi.name = node_name
	mi.multimesh = mm
	mi.material_override = material(frame)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
