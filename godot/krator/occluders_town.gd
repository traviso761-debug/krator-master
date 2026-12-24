extends Node3D
## A town's building occluders' holder (krator/occluders.gd, BUILDINGS): the chunks' OccluderInstance3Ds are its
## children, and their record its meta "krator_building_occluders". It steps itself, so no town has to: at 4 Hz, where
## the viewport has occlusion culling on, it hands the eye (in its own frame) to KratorOccluders.update_buildings, which
## leaves out the prism of a building the eye is in or near. `step` is that function (set by KratorOccluders.town, so
## this script names no other).

const TICK_S := 0.25
var step := Callable()
var rebuilds := 0          # the chunks rebuilt for the eye's nearness so far (the perf tests)
var _t := TICK_S           # the first frame in the tree steps at once: the eye may stand in a building as the town opens


func _process(dt: float) -> void:
	_t += dt
	if _t < TICK_S:
		return
	_t = 0.0
	var vp := get_viewport()
	if vp == null or not vp.use_occlusion_culling or not step.is_valid():
		return
	var cam := vp.get_camera_3d()
	if cam == null:
		return
	rebuilds += int(step.call(self, global_transform.affine_inverse() * cam.global_position))
