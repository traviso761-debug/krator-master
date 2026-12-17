class_name KDissolve
extends RefCounted
## A mesh dissolving away along a direction behind a glowing edge, or forming back (dissolve.gdshader, gennai's, MIT).
## For a figure or a thing that leaves the world by other than walking: a summoning ending, a spell unmaking it, a
## planar visitor going home, a body taken by the Ancients' machines; and in reverse, one arriving.
##
##   KDissolve.out(node, 1.5)                          every mesh under `node` dissolves from the bottom up; returns the Tween
##   KDissolve.out(node, 1.5, {"free": true})          and the node is freed at the end
##   KDissolve.into(node, 1.5)                         forms from nothing (the reverse), then its own materials back
##
## Options: "dir" (Vector3, the way the front travels, in each mesh's own space; up by default), "color" (the edge),
## "energy" (edge_energy), "edge_width", "noise" (noise_amount), "noise_scale", "seed", "free", "to" (where it stops, 0..1).
## Each mesh keeps its own surface (KBurnFx.surface_look); KBurnFx.restore puts its own materials back. Cost: one
## opaque material a mesh with a discard (README).

const SHADER := preload("res://krator/fx/dissolve.gdshader")


static func out(root: Node, seconds: float = 1.5, opts: Dictionary = {}) -> Tween:
	return _run(root, seconds, opts, 0.0, 1.0)


static func into(root: Node, seconds: float = 1.5, opts: Dictionary = {}) -> Tween:
	var tw := _run(root, seconds, opts, 1.0, 0.0)
	if tw != null:
		tw.tween_callback(KBurnFx.restore.bind(root))
	return tw


static func _run(root: Node, seconds: float, opts: Dictionary, from: float, to: float) -> Tween:
	to = float(opts.get("to", to))
	var mats: Array[ShaderMaterial] = []
	var dir: Vector3 = opts.get("dir", Vector3.UP)
	for mi in KBurnFx.meshes(root):
		var m := ShaderMaterial.new()
		m.shader = SHADER
		var look := KBurnFx.surface_look(mi)
		m.set_shader_parameter("albedo_color", look["color"])
		if look["tex"] != null:
			m.set_shader_parameter("use_albedo_tex", true)
			m.set_shader_parameter("albedo_tex", look["tex"])
			m.set_shader_parameter("uv_scale", look["uv_scale"])
		var bb := mi.get_aabb()
		var d := dir.normalized()
		var half := 0.5 * (absf(d.x) * bb.size.x + absf(d.y) * bb.size.y + absf(d.z) * bb.size.z)
		m.set_shader_parameter("direction", d)
		m.set_shader_parameter("front_extent", maxf(half, 0.05))
		m.set_shader_parameter("origin", bb.get_center())
		m.set_shader_parameter("dissolve_amount", from)
		m.set_shader_parameter("seed", float(opts.get("seed", 0.0)))
		if opts.has("color"):
			m.set_shader_parameter("edge_color", opts["color"])
		if opts.has("energy"):
			m.set_shader_parameter("edge_energy", float(opts["energy"]))
		if opts.has("edge_width"):
			m.set_shader_parameter("edge_width", float(opts["edge_width"]))
		if opts.has("noise"):
			m.set_shader_parameter("noise_amount", float(opts["noise"]))
		if opts.has("noise_scale"):
			m.set_shader_parameter("noise_scale", float(opts["noise_scale"]))
		if not mi.has_meta(KBurnFx.META):
			mi.set_meta(KBurnFx.META, mi.material_override)
		mi.material_override = m
		mats.append(m)
	if mats.is_empty() or not root.is_inside_tree():
		return null
	var tw := root.create_tween()
	tw.tween_method(func(v: float) -> void:
		for m in mats:
			m.set_shader_parameter("dissolve_amount", v), from, to, maxf(seconds, 0.01))
	if bool(opts.get("free", false)):
		tw.tween_callback(root.queue_free)
	return tw
