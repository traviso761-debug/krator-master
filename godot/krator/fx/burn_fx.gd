class_name KBurnFx
extends RefCounted
## A mesh burning away: a char front creeps up it, glowing cracks and embers in the char, grey ash behind
## (burn.gdshader, gennai's, MIT). Krator had flames on things (KRayFire, the fire picks) but nothing that burnt the
## thing itself: a cart, a door, a hut's thatch, a body after the wildfire passes.
##
##   KBurnFx.burn(node, 6.0)                    every mesh under `node` burns to ash over 6 s; returns the Tween
##   KBurnFx.burn(node, 6.0, {"to": 0.55})      stops half-charred, cracks still glowing
##   KBurnFx.restore(node)                      the meshes' own materials back
##
## Options: "from" and "to" (where it starts and stops, 0..1; 1 = ash), "seed", "edge_width", "crumble" (how far the char falls in, metres),
## "embers" (ember_density), "energy" (emission_energy), "free" (free the node when the burn ends).
## Each mesh keeps its own surface under the burn: the first surface's albedo colour and texture (StandardMaterial3D),
## so a textured mesh browns and chars from its own look. Cost: one opaque material a mesh, value noise (README).

const SHADER := preload("res://krator/fx/burn.gdshader")
const META := "k_burn_old"


static func burn(root: Node, seconds: float = 6.0, opts: Dictionary = {}) -> Tween:
	var mats: Array[ShaderMaterial] = []
	for mi in meshes(root):
		var m := ShaderMaterial.new()
		m.shader = SHADER
		var look := surface_look(mi)
		m.set_shader_parameter("base_color", look["color"])
		if look["tex"] != null:
			m.set_shader_parameter("use_base_tex", true)
			m.set_shader_parameter("base_tex", look["tex"])
			m.set_shader_parameter("base_uv_scale", look["uv_scale"])
		var bb := mi.get_aabb()
		m.set_shader_parameter("object_height", maxf(bb.size.y, 0.05))
		m.set_shader_parameter("origin_y", bb.get_center().y)
		m.set_shader_parameter("progress", 0.0)
		m.set_shader_parameter("seed", float(opts.get("seed", 1.7)))
		for k: String in ["edge_width", "crumble"]:
			if opts.has(k):
				m.set_shader_parameter(k, float(opts[k]))
		if opts.has("embers"):
			m.set_shader_parameter("ember_density", float(opts["embers"]))
		if opts.has("energy"):
			m.set_shader_parameter("emission_energy", float(opts["energy"]))
		if not mi.has_meta(META):
			mi.set_meta(META, mi.material_override)
		mi.material_override = m
		mats.append(m)
	if mats.is_empty() or not root.is_inside_tree():
		return null
	var tw := root.create_tween()
	var from := float(opts.get("from", 0.0))
	for m in mats:
		m.set_shader_parameter("progress", from)
	tw.tween_method(func(v: float) -> void:
		for m in mats:
			m.set_shader_parameter("progress", v), from, float(opts.get("to", 1.0)), maxf(seconds, 0.01))
	if bool(opts.get("free", false)):
		tw.tween_callback(root.queue_free)
	return tw


## the meshes' own materials back (after a burn or a dissolve)
static func restore(root: Node) -> void:
	for mi in meshes(root):
		if mi.has_meta(META):
			mi.material_override = mi.get_meta(META)
			mi.remove_meta(META)


## every MeshInstance3D under `root`, `root` included
static func meshes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D and (root as MeshInstance3D).mesh != null:
		out.append(root)
	for n in root.find_children("*", "MeshInstance3D", true, false):
		if (n as MeshInstance3D).mesh != null:
			out.append(n)
	return out


## a mesh's own look, for an effect that replaces its material: {color, tex, uv_scale} from the override or the first
## surface's StandardMaterial3D; a grey-brown when it has none
static func surface_look(mi: MeshInstance3D) -> Dictionary:
	var mat: Material = mi.get_meta(META) if mi.has_meta(META) else mi.material_override
	if mat == null and mi.mesh.get_surface_count() > 0:
		mat = mi.get_active_material(0)
	if mat is BaseMaterial3D:
		var bm := mat as BaseMaterial3D
		return {"color": bm.albedo_color, "tex": bm.albedo_texture, "uv_scale": bm.uv1_scale}
	# a figure's own shaders (krator/character: kchar_skin, kchar_pattern, kchar_fur): `albedo` and `tex`
	if mat is ShaderMaterial:
		var sm := mat as ShaderMaterial
		var c: Variant = sm.get_shader_parameter("albedo")
		var tx: Variant = sm.get_shader_parameter("tex")
		if c != null or tx != null:
			return {"color": c if c is Color else Color.WHITE, "tex": tx if tx is Texture2D else null, "uv_scale": Vector3.ONE}
	return {"color": Color(0.45, 0.4, 0.34), "tex": null, "uv_scale": Vector3.ONE}
