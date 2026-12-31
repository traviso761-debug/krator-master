extends "res://sanctum/sn_zone.gd"
## ONE ZONE OF THE GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE:
## Reuses sanctum/sn_zone.gd whole (Kit, lamps, VoxelGI bakes, ReflectionProbes, shafts,
## movers, doors, uses), bound to gb_plan.gd with the GbKit geometry adapter.

const GbPlan := preload("res://gardans_brait/gb_plan.gd")
const GbKit := preload("res://gardans_brait/gb_kit.gd")

var kit: RefCounted = null


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super.setup(p_id, xform, p_mats, p_host, p_bit)
	spec = (GbPlan.ZONES.get(id, {}) as Dictionary).duplicate()
	kit = GbKit.new(k)


## Convenience wrapper around sn_zone.omni accepting a bool shadow flag cleanly.
func lamp(p: Vector3, col: Color, e: float, r: float, shadow := false) -> OmniLight3D:
	return super.omni(p, col, e, r, {"shadow": shadow})


## Convenience wrapper around sn_zone.use accepting an explicit stable prompt id, 0-arg callback & optional extra (e.g. shapes).
func u(uid: String, p: Vector3, prompt: String, act: Callable, kind := "use", extra := {}) -> Dictionary:
	var opts := {"id": uid, "name": prompt, "kind": kind, "reach": 3.5}
	for ek: String in extra:
		opts[ek] = extra[ek]
	return super.use(p, prompt, func(_ctx: Dictionary) -> bool:
		act.call()
		return true,
	opts)


## Allow a lamp in one zone to light adjacent zone boundary surfaces cleanly.
func lights_too(l: Light3D, others: Array) -> Light3D:
	for o: String in others:
		var idx := GbPlan.ORDER.find(o)
		if idx >= 0:
			var b := 1 << (1 + idx)
			l.light_cull_mask |= b
			if l.shadow_enabled:
				l.shadow_caster_mask |= b
	return l
