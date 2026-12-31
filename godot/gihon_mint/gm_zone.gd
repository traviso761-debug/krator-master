extends "res://sanctum/sn_zone.gd"
## ONE ZONE OF THE GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE:
## Reuses sanctum/sn_zone.gd whole (Kit, lamps, VoxelGI bakes, ReflectionProbes, shafts,
## movers, doors, uses), bound to gm_plan.gd with GmKit geometry helpers.

const GmPlan := preload("res://gihon_mint/gm_plan.gd")
const GmKit := preload("res://gihon_mint/gm_kit.gd")

var kit: RefCounted = null


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super.setup(p_id, xform, p_mats, p_host, p_bit)
	spec = (GmPlan.ZONES.get(id, {}) as Dictionary).duplicate()
	kit = GmKit.new(k)


func lamp(p: Vector3, col: Color, e: float, r: float, shadow := false) -> OmniLight3D:
	return super.omni(p, col, e, r, {"shadow": shadow})


func u(uid: String, p: Vector3, prompt: String, act: Callable, kind := "use", shapes: Array = []) -> Dictionary:
	var opts := {"id": uid, "name": prompt, "kind": kind, "reach": 3.5}
	if not shapes.is_empty():
		opts["shapes"] = shapes
	return super.use(p, prompt, func(_ctx: Dictionary) -> bool:
		act.call()
		return true,
	opts)


func lights_too(l: Light3D, others: Array) -> Light3D:
	for o: String in others:
		var idx := GmPlan.ORDER.find(o)
		if idx >= 0:
			var b := 1 << (1 + idx)
			l.light_cull_mask |= b
			if l.shadow_enabled:
				l.shadow_caster_mask |= b
	return l
