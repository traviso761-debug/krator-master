extends "res://sanctum/sn_zone.gd"
## ONE ZONE OF THE SINYUAS-RILZ MOVING REED SHRINE:
## Reuses sanctum/sn_zone.gd whole (Kit, lamps, VoxelGI bakes, ReflectionProbes, movers, uses),
## bound to sr_plan.gd with SrKit AND unified AnimatableBody3D vessel-body support for
## Zones V, VI, and VII so the entire Moving Reed Shrine glides/rotates across all 4 berths
## as ONE solid walkable moving platform!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const SrKit := preload("res://sinyuas_shrine/sr_kit.gd")

var kit: RefCounted = null
var is_vessel := false


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super.setup(p_id, xform, p_mats, p_host, p_bit)
	spec = (SrPlan.ZONES.get(id, {}) as Dictionary).duplicate()
	is_vessel = bool(spec.get("vessel", false))
	kit = SrKit.new(k)


## Override finish() so moving vessel zones attach ALL their CollisionShape3Ds onto the
## host's unified AnimatableBody3D (`vessel_body`) instead of a static StaticBody3D!
func finish(static_root: Node3D) -> void:
	if not is_vessel:
		super.finish(static_root)
		return
	var vbody: AnimatableBody3D = host.get("vessel_body") as AnimatableBody3D
	if vbody == null:
		super.finish(static_root)
		return
	var folded: Array = []
	for l: Light3D in lamps:
		if l.shadow_enabled and KFxSwitch.on("sn_folds"):
			if l is AreaLight3D:
				folded.append([l.position, (l as AreaLight3D).area_range, -l.basis.z])
			elif l is OmniLight3D and (l as OmniLight3D).omni_shadow_mode == OmniLight3D.SHADOW_DUAL_PARABOLOID:
				folded.append([l.position, (l as OmniLight3D).omni_range, Vector3.ZERO])
	Things.cut(self)
	if Things.keep:
		kept = k
	stats = k.build(self, mats, vbody, layers(), folded)
	# Vessel moves -> disable GI dynamic on vessel meshes (prevents VoxelGI negative-rect errors!)
	for ch: Node in get_children():
		if ch is GeometryInstance3D:
			(ch as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for c: Array in cast_only:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = c[1]
		mi.mesh = bm
		mi.transform = c[0]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.layers = layers()
		add_child(mi)
	k = null


func lamp(p: Vector3, col: Color, e: float, r: float, shadow := false) -> OmniLight3D:
	return super.omni(p, col, e, r, {"shadow": shadow})


func u(uid: String, p: Vector3, prompt: String, act: Callable, kind := "use", extra := {}) -> Dictionary:
	var opts := {"id": uid, "name": prompt, "kind": kind, "reach": 3.6}
	for ek: String in extra:
		opts[ek] = extra[ek]
	return super.use(p, prompt, func(_ctx: Dictionary) -> bool:
		act.call()
		return true,
	opts)


func lights_too(l: Light3D, others: Array) -> Light3D:
	for o: String in others:
		var idx := SrPlan.ORDER.find(o)
		if idx >= 0:
			var b := 1 << (1 + idx)
			l.light_cull_mask |= b
			if l.shadow_enabled:
				l.shadow_caster_mask |= b
	return l
