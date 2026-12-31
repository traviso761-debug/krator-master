extends "res://sanctum/sn_zone.gd"
## ONE ZONE OF THE QIBLAI CONCESSION (`LC-06` Geomancers & Independent Yuni Trade Mission).

const QcPlan := preload("res://qiblai_concession/qc_plan.gd")
const LandmarkKit := preload("res://krator/landmark_kit.gd")

var kit: RefCounted = null


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super.setup(p_id, xform, p_mats, p_host, p_bit)
	spec = (QcPlan.ZONES.get(id, {}) as Dictionary).duplicate()
	kit = LandmarkKit.KitAdapter.new(k)


func lamp(p: Vector3, col: Color, e: float, r: float, shadow := false) -> OmniLight3D:
	return super.omni(p, col, e, r, {"shadow": shadow})


func u(uid: String, p: Vector3, prompt: String, act: Callable, kind := "use") -> Dictionary:
	return super.use(p, prompt, func(_ctx: Dictionary) -> bool:
		act.call()
		return true,
	{"id": uid, "name": prompt, "kind": kind, "reach": 3.6})
