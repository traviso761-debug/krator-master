@tool
class_name QZCharacterFXPalette
extends RefCounted
## Recolors a character effect at runtime: QZCharacterFXPalette.apply(node, "purple")

const PALETTES := {
    "ice": {"core": Color(0.92, 0.99, 1), "yellow": Color(0.66, 0.9, 1), "orange": Color(0.3, 0.68, 0.98), "red": Color(0.14, 0.4, 0.78), "deep": Color(0.05, 0.14, 0.36), "light": Color(0.45, 0.75, 1)},
    "fire": {"core": Color(1, 0.94, 0.7), "yellow": Color(1, 0.74, 0.2), "orange": Color(1, 0.4, 0.04), "red": Color(0.75, 0.12, 0.02), "deep": Color(0.12, 0.025, 0.012), "light": Color(1, 0.48, 0.12)},
    "toxic": {"core": Color(0.92, 1, 0.7), "yellow": Color(0.62, 1, 0.18), "orange": Color(0.25, 0.82, 0.06), "red": Color(0.08, 0.45, 0.04), "deep": Color(0.02, 0.14, 0.02), "light": Color(0.4, 1, 0.15)},
    "electric": {"core": Color(0.85, 0.93, 1), "yellow": Color(0.55, 0.78, 1), "orange": Color(0.3, 0.55, 1), "red": Color(0.14, 0.24, 0.85), "deep": Color(0.03, 0.05, 0.25), "light": Color(0.4, 0.62, 1)},
    "shadow": {"core": Color(0.95, 0.75, 1), "yellow": Color(0.74, 0.3, 1), "orange": Color(0.48, 0.1, 0.82), "red": Color(0.24, 0.03, 0.42), "deep": Color(0.05, 0.005, 0.1), "light": Color(0.6, 0.2, 0.95)},
    "stone": {"core": Color(0.86, 0.83, 0.78), "yellow": Color(0.62, 0.59, 0.54), "orange": Color(0.4, 0.38, 0.35), "red": Color(0.24, 0.23, 0.22), "deep": Color(0.07, 0.065, 0.065), "light": Color(0.8, 0.76, 0.68)},
    "gold": {"core": Color(1, 0.96, 0.74), "yellow": Color(1, 0.8, 0.28), "orange": Color(0.96, 0.62, 0.08), "red": Color(0.66, 0.33, 0.02), "deep": Color(0.24, 0.1, 0.0), "light": Color(1, 0.76, 0.25)},
    "life": {"core": Color(0.92, 1, 0.86), "yellow": Color(0.6, 1, 0.55), "orange": Color(0.2, 0.92, 0.4), "red": Color(0.04, 0.6, 0.3), "deep": Color(0.0, 0.2, 0.12), "light": Color(0.35, 1, 0.5)},
    "white": {"core": Color(1, 1, 1), "yellow": Color(0.96, 0.97, 1), "orange": Color(0.82, 0.86, 0.95), "red": Color(0.55, 0.6, 0.72), "deep": Color(0.2, 0.23, 0.32), "light": Color(0.92, 0.95, 1)},
    "red": {"core": Color(1, 0.82, 0.78), "yellow": Color(1, 0.32, 0.28), "orange": Color(0.95, 0.06, 0.08), "red": Color(0.6, 0.0, 0.04), "deep": Color(0.24, 0.0, 0.02), "light": Color(1, 0.18, 0.15)},
    "cyan": {"core": Color(0.8, 1, 1), "yellow": Color(0.3, 0.96, 0.96), "orange": Color(0.02, 0.76, 0.86), "red": Color(0.0, 0.4, 0.6), "deep": Color(0.0, 0.14, 0.26), "light": Color(0.15, 0.9, 1)},
    "blue": {"core": Color(0.75, 0.88, 1), "yellow": Color(0.35, 0.65, 1), "orange": Color(0.04, 0.36, 0.95), "red": Color(0.02, 0.16, 0.62), "deep": Color(0.0, 0.05, 0.28), "light": Color(0.15, 0.45, 1)},
    "green": {"core": Color(0.85, 1, 0.8), "yellow": Color(0.5, 1, 0.35), "orange": Color(0.12, 1, 0.0), "red": Color(0.04, 0.6, 0.0), "deep": Color(0.0, 0.25, 0.0), "light": Color(0.2, 1, 0.1)},
    "purple": {"core": Color(0.93, 0.82, 1), "yellow": Color(0.8, 0.52, 1), "orange": Color(0.62, 0.22, 0.95), "red": Color(0.38, 0.08, 0.66), "deep": Color(0.15, 0.02, 0.3), "light": Color(0.65, 0.28, 0.95)},
    "pink": {"core": Color(1, 0.86, 0.95), "yellow": Color(1, 0.48, 0.8), "orange": Color(0.95, 0.14, 0.58), "red": Color(0.64, 0.04, 0.4), "deep": Color(0.28, 0.02, 0.18), "light": Color(1, 0.36, 0.72)},
}


static func names() -> Array:
    return PALETTES.keys()


## Recolors `root` and everything under it.
static func apply(root: Node, palette: String) -> void:
    if root is QZCharacterFXBase:
        (root as QZCharacterFXBase).palette = palette
    elif PALETTES.has(palette):
        walk(root, PALETTES[palette], root.get_instance_id())
    else:
        push_warning("QZCharacterFXPalette: there is no palette named \"%s\"." % palette)


## Recolors the children of `root`; `owner` marks the copies it makes.
static func walk(n: Node, p: Dictionary, owner: int) -> void:
    if n is Light3D:
        (n as Light3D).light_color = p["light"]
    if n is GeometryInstance3D and (n as GeometryInstance3D).material_override is ShaderMaterial:
        var m := copy((n as GeometryInstance3D).material_override, owner) as ShaderMaterial
        (n as GeometryInstance3D).material_override = m
        paint(m, p)
    if n is GPUParticles3D:
        var gp := n as GPUParticles3D
        var mesh := gp.draw_pass_1
        if mesh is PrimitiveMesh and (mesh as PrimitiveMesh).material is ShaderMaterial:
            var q := copy(mesh, owner) as PrimitiveMesh
            q.material = copy(q.material, owner)
            gp.draw_pass_1 = q
            paint(q.material as ShaderMaterial, p)
        _embers(gp, p, owner)
    for c in n.get_children():
        walk(c, p, owner)


## `r` itself if it already is the copy of `owner`, else a new copy that remembers its original.
static func copy(r: Resource, owner: int) -> Resource:
    if int(r.get_meta("ep_own", 0)) == owner:
        return r
    var out := r.duplicate()
    out.set_meta("ep_src", r.get_meta("ep_src", r))
    out.set_meta("ep_own", owner)
    return out


## Sets the colors of one shader material.
static func paint(m: ShaderMaterial, p: Dictionary) -> void:
    var src: Resource = m.get_meta("ep_src", m)
    if m.shader == null or m.has_meta("qz_keep") or src.has_meta("qz_keep"):  # neutral smoke, stone chips
        return
    var names := {}
    for u in m.shader.get_shader_uniform_list():
        names[u["name"]] = true
    if names.has("core_color"):  # electric arcs
        m.set_shader_parameter("color", p["orange"])
        m.set_shader_parameter("core_color", p["core"])
        return
    if names.has("col_yellow"):  # skins, shells, blobs, glints, chunks, rings
        for k in ["core", "yellow", "orange", "red", "deep"]:
            if names.has("col_" + k):
                m.set_shader_parameter("col_" + k, p[k])
        if names.has("col_dark"):
            m.set_shader_parameter("col_dark", p["deep"])
    elif names.has("col_line"):  # circle on the ground
        m.set_shader_parameter("col_hot", p["core"])
        m.set_shader_parameter("col_line", p["yellow"])
        m.set_shader_parameter("col_fill", p["orange"])
        m.set_shader_parameter("col_dark", p["red"])
    elif names.has("col_hot") and names.has("col_warm"):  # streaks
        m.set_shader_parameter("col_hot", p["core"])
        m.set_shader_parameter("col_warm", (p["yellow"] as Color).lerp(p["orange"], 0.5))
        m.set_shader_parameter("col_cool", p["red"])
    elif names.has("col_rim"):  # smoke
        m.set_shader_parameter("col_light", p["yellow"])
        m.set_shader_parameter("col_mid", p["orange"])
        m.set_shader_parameter("col_dark", p["red"])
        m.set_shader_parameter("col_rim", p["deep"])


# Sparks are vertex colored by a three-color gradient ending transparent, marked with the metadata `qz_ember`.
static func _embers(gp: GPUParticles3D, p: Dictionary, owner: int) -> void:
    var pm := gp.process_material as ParticleProcessMaterial
    if pm == null or not pm.has_meta("qz_ember") or not (pm.color_ramp is GradientTexture1D):
        return
    if int(pm.get_meta("ep_own", 0)) != owner or not pm.has_meta("ep_ramp"):
        pm = copy(pm, owner) as ParticleProcessMaterial
        var gt := pm.color_ramp.duplicate() as GradientTexture1D
        gt.gradient = gt.gradient.duplicate()
        pm.color_ramp = gt
        pm.set_meta("ep_ramp", true)
        gp.process_material = pm
    var g := (pm.color_ramp as GradientTexture1D).gradient
    g.set_color(0, (p["core"] as Color).lerp(p["yellow"], 0.3))
    g.set_color(1, p["orange"])
    g.set_color(2, Color((p["deep"] as Color), 0.0))
