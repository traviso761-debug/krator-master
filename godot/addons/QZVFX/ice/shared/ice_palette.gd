@tool
class_name QZIcePalette
extends RefCounted
## Recolors an ice effect at runtime: QZIcePalette.apply(node, "purple")

const PALETTES := {
    "ice": {"core": Color(0.92, 0.99, 1.0), "yellow": Color(0.62, 0.9, 1.0), "orange": Color(0.3, 0.65, 0.95), "red": Color(0.18, 0.4, 0.75), "deep": Color(0.08, 0.15, 0.4),
            "light": Color(0.5, 0.8, 1.0)},
    "glacier": {"core": Color(0.85, 0.98, 1.0), "yellow": Color(0.4, 0.85, 0.95), "orange": Color(0.1, 0.55, 0.8), "red": Color(0.05, 0.32, 0.6), "deep": Color(0.03, 0.12, 0.3),
            "light": Color(0.3, 0.8, 1.0)},
    "teal": {"core": Color(0.86, 1.0, 0.95), "yellow": Color(0.4, 0.95, 0.8), "orange": Color(0.15, 0.7, 0.65), "red": Color(0.1, 0.45, 0.5), "deep": Color(0.04, 0.2, 0.28),
            "light": Color(0.3, 1.0, 0.85)},
    "purple": {"core": Color(0.95, 0.85, 1.0), "yellow": Color(0.8, 0.5, 1.0), "orange": Color(0.58, 0.25, 0.85), "red": Color(0.38, 0.14, 0.6), "deep": Color(0.17, 0.07, 0.3),
            "light": Color(0.65, 0.35, 1.0)},
    "green": {"core": Color(0.86, 1.0, 0.72), "yellow": Color(0.6, 0.95, 0.3), "orange": Color(0.3, 0.75, 0.2), "red": Color(0.15, 0.5, 0.2), "deep": Color(0.06, 0.22, 0.15),
            "light": Color(0.4, 1.0, 0.3)},
    "orange": {"core": Color(1.0, 0.9, 0.7), "yellow": Color(1.0, 0.7, 0.3), "orange": Color(0.85, 0.45, 0.12), "red": Color(0.6, 0.25, 0.1), "deep": Color(0.28, 0.1, 0.07),
            "light": Color(1.0, 0.55, 0.25)},
    "crimson": {"core": Color(1.0, 0.8, 0.78), "yellow": Color(1.0, 0.4, 0.35), "orange": Color(0.8, 0.12, 0.15), "red": Color(0.5, 0.06, 0.12), "deep": Color(0.22, 0.03, 0.08),
            "light": Color(1.0, 0.25, 0.25)},
    "pink": {"core": Color(1.0, 0.9, 0.95), "yellow": Color(1.0, 0.6, 0.8), "orange": Color(0.9, 0.35, 0.6), "red": Color(0.65, 0.2, 0.45), "deep": Color(0.3, 0.08, 0.25),
            "light": Color(1.0, 0.45, 0.7)},
    "ink": {"core": Color(0.7, 0.7, 0.78), "yellow": Color(0.4, 0.4, 0.46), "orange": Color(0.2, 0.2, 0.26), "red": Color(0.1, 0.1, 0.15), "deep": Color(0.04, 0.04, 0.07),
            "light": Color(0.45, 0.5, 0.8)},
    "white": {"core": Color(1.0, 1.0, 1.0), "yellow": Color(0.92, 0.95, 1.0), "orange": Color(0.78, 0.85, 0.95), "red": Color(0.55, 0.62, 0.78), "deep": Color(0.28, 0.33, 0.5),
            "light": Color(0.9, 0.95, 1.0)},
}


static func names() -> Array:
    return PALETTES.keys()


## Recolors `root` and everything under it.
static func apply(root: Node, palette: String) -> void:
    var own: Resource = root.get("custom_palette")
    if own == null and not PALETTES.has(palette):
        push_warning("QZIcePalette: there is no palette named \"%s\"." % palette)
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
        m.set_meta("ep_keep", mat.get_meta("ep_keep", src.has_meta("qz_keep")))
    if not m.shader:
        return m
    var names := {}
    for u in m.shader.get_shader_uniform_list():
        names[u["name"]] = true
    if m.get_meta("ep_keep", false):  # neutral steam and smoke
        return m
    if names.has("col_yellow"):  # blob, glint, shard and spike shaders
        m.set_shader_parameter("col_core", p["core"])
        m.set_shader_parameter("col_yellow", p["yellow"])
        m.set_shader_parameter("col_orange", p["orange"])
        for k in ["col_red"]:
            if names.has(k):
                m.set_shader_parameter(k, p["red"])
        for k in ["col_deep", "col_dark"]:
            if names.has(k):
                m.set_shader_parameter(k, p["deep"])
    elif names.has("col_hot") and names.has("col_warm"):  # streaks
        m.set_shader_parameter("col_hot", p["core"])
        m.set_shader_parameter("col_warm", (p["yellow"] as Color).lerp(p["orange"], 0.5))
        m.set_shader_parameter("col_cool", p["red"])
    elif names.has("col_rim"):  # gas (particle style)
        m.set_shader_parameter("col_light", p["yellow"])
        m.set_shader_parameter("col_mid", p["orange"])
        m.set_shader_parameter("col_dark", p["red"])
        m.set_shader_parameter("col_rim", p["deep"])
    elif names.has("col_mid") and names.has("col_edge"):  # marks on the ground
        m.set_shader_parameter("col_core", p["core"])
        m.set_shader_parameter("col_mid", p["yellow"])
        m.set_shader_parameter("col_edge", p["orange"])
        m.set_shader_parameter("col_dark", p["deep"])
    elif names.has("col_out") and names.has("col_hi"):  # sprite shader
        m.set_shader_parameter("col_out", p["deep"])
        m.set_shader_parameter("col_main", p["orange"])
        m.set_shader_parameter("col_light", p["yellow"])
        m.set_shader_parameter("col_hi", p["core"])
    elif names.has("col_ice"):  # magic crystals and ribbons
        m.set_shader_parameter("col_core", p["core"])
        m.set_shader_parameter("col_ice", (p["orange"] as Color).lerp(p["yellow"], 0.4))
        if names.has("col_deep"):
            m.set_shader_parameter("col_deep", p["deep"])
    elif names.has("col_light") and names.has("col_mid"):  # magic mist
        m.set_shader_parameter("col_light", (p["core"] as Color).lerp(p["yellow"], 0.3))
        m.set_shader_parameter("col_mid", (p["yellow"] as Color).lerp(p["core"], 0.2))
        m.set_shader_parameter("col_dark", (p["deep"] as Color).lerp(p["orange"], 0.5))
    return m


# Pixel specks marked `qz_ember` are recolored through their gradient.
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
