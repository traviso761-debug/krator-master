@tool
class_name QZExplosionPalette
extends RefCounted
## Recolors an explosion at runtime: QZExplosionPalette.apply(node, "blue")

const PALETTES := {
    "orange": {"core": Color(1.0, 0.96, 0.72), "yellow": Color(1.0, 0.82, 0.25), "orange": Color(1.0, 0.54, 0.12), "red": Color(0.88, 0.23, 0.12), "deep": Color(0.54, 0.11, 0.15),
            "light": Color(1.0, 0.55, 0.2)},
    "blue": {"core": Color(0.9, 0.97, 1.0), "yellow": Color(0.55, 0.85, 1.0), "orange": Color(0.2, 0.55, 1.0), "red": Color(0.15, 0.3, 0.85), "deep": Color(0.1, 0.12, 0.45),
            "light": Color(0.3, 0.55, 1.0)},
    "green": {"core": Color(0.9, 1.0, 0.75), "yellow": Color(0.65, 1.0, 0.3), "orange": Color(0.25, 0.85, 0.2), "red": Color(0.1, 0.55, 0.25), "deep": Color(0.05, 0.25, 0.2),
            "light": Color(0.4, 1.0, 0.35)},
    "purple": {"core": Color(1.0, 0.9, 1.0), "yellow": Color(0.85, 0.55, 1.0), "orange": Color(0.62, 0.28, 0.95), "red": Color(0.4, 0.15, 0.7), "deep": Color(0.2, 0.08, 0.4),
            "light": Color(0.65, 0.35, 1.0)},
    "pink": {"core": Color(1.0, 0.92, 0.95), "yellow": Color(1.0, 0.6, 0.8), "orange": Color(1.0, 0.3, 0.6), "red": Color(0.8, 0.15, 0.45), "deep": Color(0.4, 0.08, 0.3),
            "light": Color(1.0, 0.4, 0.7)},
    "crimson": {"core": Color(1.0, 0.8, 0.7), "yellow": Color(1.0, 0.45, 0.25), "orange": Color(0.9, 0.15, 0.15), "red": Color(0.6, 0.05, 0.12), "deep": Color(0.25, 0.03, 0.1),
            "light": Color(1.0, 0.25, 0.2)},
    "ink": {"core": Color(0.75, 0.72, 0.95), "yellow": Color(0.3, 0.28, 0.5), "orange": Color(0.12, 0.1, 0.25), "red": Color(0.06, 0.05, 0.12), "deep": Color(0.02, 0.02, 0.05),
            "light": Color(0.4, 0.35, 0.8)},
    "yellow": {"core": Color(1.0, 1.0, 0.9), "yellow": Color(1.0, 0.95, 0.4), "orange": Color(1.0, 0.85, 0.15), "red": Color(0.9, 0.65, 0.1), "deep": Color(0.6, 0.4, 0.08),
            "light": Color(1.0, 0.9, 0.4)},
    "ghost": {"core": Color(1.0, 1.0, 1.0), "yellow": Color(0.9, 0.98, 0.98), "orange": Color(0.65, 0.85, 0.9), "red": Color(0.4, 0.55, 0.75), "deep": Color(0.2, 0.25, 0.5),
            "light": Color(0.7, 0.9, 1.0)},
}


static func names() -> Array:
    return PALETTES.keys()


## Recolors `root` and everything under it.
static func apply(root: Node, palette: String) -> void:
    var own: Resource = root.get("custom_palette")
    if own == null and not PALETTES.has(palette):
        push_warning("QZExplosionPalette: there is no palette named \"%s\"." % palette)
        return
    _walk(root, PALETTES[palette] if own == null else own.to_dictionary(), root.get_instance_id())


# Copies carry the owner's id, so a duplicated node makes its own.
static func _walk(n: Node, p: Dictionary, owner: int) -> void:
    if n is Light3D:
        (n as Light3D).light_color = p["light"]
    if n is GeometryInstance3D:
        var gi := n as GeometryInstance3D
        if gi.material_override is ShaderMaterial:
            gi.material_override = _material(gi.material_override, p, owner)
        if gi is MeshInstance3D:
            gi.mesh = _mesh(gi.mesh, p, owner)
    if n is GPUParticles3D:
        var gp := n as GPUParticles3D
        gp.draw_pass_1 = _mesh(gp.draw_pass_1, p, owner)
        _embers(gp, p, owner)
    for c in n.get_children():
        _walk(c, p, owner)


# A primitive mesh carries its material: copy both the first time.
static func _mesh(mesh: Mesh, p: Dictionary, owner: int) -> Mesh:
    if mesh is PrimitiveMesh and (mesh as PrimitiveMesh).material is ShaderMaterial:
        var m := mesh
        if int(m.get_meta("ep_own", 0)) != owner:
            m = mesh.duplicate()
            m.set_meta("ep_src", mesh.get_meta("ep_src", mesh))
            m.set_meta("ep_own", owner)
        (m as PrimitiveMesh).material = _material((m as PrimitiveMesh).material, p, owner)
        return m
    return mesh


static func _material(mat: ShaderMaterial, p: Dictionary, owner: int) -> ShaderMaterial:
    var m := mat
    if int(m.get_meta("ep_own", 0)) != owner:
        var src: ShaderMaterial = mat.get_meta("ep_src", mat)
        m = mat.duplicate() as ShaderMaterial
        m.set_meta("ep_src", src)
        m.set_meta("ep_own", owner)
        m.set_meta("ep_warm", mat.get_meta("ep_warm", _is_warm(src)))
    if not m.shader:
        return m
    var names := {}
    for u in m.shader.get_shader_uniform_list():
        names[u["name"]] = true
    if names.has("under_col"):  # a gray cloud is lit from below by the fire
        m.set_shader_parameter("under_col", p["orange"])
    _glow(m, names, p)
    if not m.get_meta("ep_warm", true):
        return m
    if names.has("col_yellow"):  # fireball, blob, flame, mushroom (its smoke colors stay) and ball shaders
        m.set_shader_parameter("col_core", p["core"])
        m.set_shader_parameter("col_yellow", p["yellow"])
        m.set_shader_parameter("col_orange", p["orange"])
        m.set_shader_parameter("col_red", p["red"])
        for k in ["col_deep", "col_dark"]:
            if names.has(k):
                m.set_shader_parameter(k, p["deep"])
        if names.has("col_outline") and names.has("col_dark"):
            m.set_shader_parameter("col_outline", (p["deep"] as Color).darkened(0.35))
    elif names.has("col_hot") and names.has("col_warm"):  # sparks and streaks
        m.set_shader_parameter("col_hot", p["core"])
        m.set_shader_parameter("col_warm", (p["yellow"] as Color).lerp(p["orange"], 0.5))
        m.set_shader_parameter("col_cool", p["red"])
        if names.has("col_glow"):
            m.set_shader_parameter("col_glow", p["orange"])
    elif names.has("col_core") and names.has("col_edge"):  # shockwave
        m.set_shader_parameter("col_core", p["core"])
        m.set_shader_parameter("col_edge", p["orange"])
    elif names.has("col_out") and names.has("col_hi"):  # sprite shader
        m.set_shader_parameter("col_out", p["deep"])
        m.set_shader_parameter("col_main", p["orange"])
        m.set_shader_parameter("col_light", p["yellow"])
        m.set_shader_parameter("col_hi", p["core"])
    elif names.has("col_line") and names.has("col_fill"):  # ground sheets
        m.set_shader_parameter("col_line", p["orange"])
        m.set_shader_parameter("col_fill", p["red"])
        m.set_shader_parameter("col_hot", p["core"])
        m.set_shader_parameter("col_dark", p["deep"])
    elif names.has("col_core") and names.has("col_main") and names.has("col_dark"):  # fire columns
        m.set_shader_parameter("col_core", p["core"])
        m.set_shader_parameter("col_main", p["orange"])
        m.set_shader_parameter("col_dark", p["deep"])
    return m


# Scorch marks keep their dark color, but their glowing cracks and rims are fire.
static func _glow(m: ShaderMaterial, names: Dictionary, p: Dictionary) -> void:
    if not (names.has("col_line") or names.has("col_scorch")):
        return
    for k in ["col_hot", "col_edge"]:
        if names.has(k):
            var v: Variant = m.get_shader_parameter(k)
            if v is Color and (v as Color).s > 0.5 and (v as Color).v > 0.5:
                m.set_shader_parameter(k, (p["orange"] as Color).darkened(0.35) if k == "col_hot" else p["orange"])


# Pixel sparks marked `qz_ember` are recolored through their gradient.
static func _embers(gp: GPUParticles3D, p: Dictionary, owner: int) -> void:
    var pm := gp.process_material as ParticleProcessMaterial
    if pm == null or not pm.has_meta("qz_ember") or not (pm.color_ramp is GradientTexture1D):
        return
    if int(pm.get_meta("ep_own", 0)) != owner:
        var src_pm: Variant = pm.get_meta("ep_src", pm)
        var gt0 := pm.color_ramp as GradientTexture1D
        pm = pm.duplicate() as ParticleProcessMaterial
        pm.set_meta("ep_src", src_pm)
        pm.set_meta("ep_own", owner)
        pm.set_meta("qz_ember", true)
        var gt := gt0.duplicate() as GradientTexture1D
        gt.gradient = gt0.gradient.duplicate()
        pm.color_ramp = gt
        gp.process_material = pm
    var g := (pm.color_ramp as GradientTexture1D).gradient
    g.set_color(0, (p["core"] as Color).lerp(p["yellow"], 0.3))
    g.set_color(1, p["orange"])
    g.set_color(2, Color((p["deep"] as Color), 0.0))


# Only warm, saturated materials are fire; gray ones (smoke columns, debris, scorch) stay.
static func _is_warm(m: ShaderMaterial) -> bool:
    for k in ["col_main", "col_fill", "col_orange"]:
        var v: Variant = m.get_shader_parameter(k)
        if v is Color:
            return (v as Color).s > 0.3
    return true
