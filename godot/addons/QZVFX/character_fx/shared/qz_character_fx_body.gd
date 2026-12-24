@tool
class_name QZCharacterFXBody
extends RefCounted
## The particles that come off a model, built into little meshes on it. A GPUParticles3D layer of an effect is
## the recipe: its amount, lifetime, process material and look are read when the effect plays. The script does
## not follow the surface; it only notes where the bones are 30 times a second, and each particle starts where
## its spot was at its birth, then moves on its own.

const NOISE := preload("../effects/core/noise.png")
const CHOICES := 8  # spots each particle picks from, a new one every life
const TICK := 1.0 / 30.0  # seconds between two notes (longer for very long-lived particles)
const ROWS := 64  # notes kept

static var _baked := {}

var _models: Array = []  # one entry per model mesh: see _add
var _layers: Array = []  # [emitter, built-in material per model mesh]
var _clock := 0.0
var _until := 1.0e9
var _tick := TICK
var _longest := 0.0
var _newest := -1


## Builds the layers onto `meshes`. `shaders` maps a layer's draw shader to its built-in version; the bones are
## noted every `every` seconds.
func start(layers: Array[GPUParticles3D], shaders: Dictionary, meshes: Array[MeshInstance3D], unit: float, ratio: float, every := TICK) -> void:
    clear()
    if layers.is_empty() or meshes.is_empty():
        return
    _clock = 0.0
    _until = 1.0e9
    _newest = -1
    _longest = 0.0
    for p in layers:
        _longest = maxf(_longest, p.lifetime + float(p.get_meta("delay", 0.0)))
    _tick = maxf(every, _longest / (ROWS - 4))
    var areas := PackedFloat32Array()
    var total := 0.0
    for mi in meshes:
        var data := QZCharacterFXSurface._data(mi.mesh)
        var s := mi.global_basis.get_scale().abs()
        var area: float = 0.0 if data["area"].is_empty() else data["area"][-1] * pow(s.x * s.y * s.z, 2.0 / 3.0)
        areas.append(area)
        total += area
    for i in meshes.size():
        if areas[i] > 0.0:
            _add(meshes[i], areas[i] / total, layers, shaders, unit)
    set_ratio(ratio)
    tick(0.0)


## No new particles from now on; the living ones finish.
func stop() -> void:
    _until = minf(_until, _clock)


func clear() -> void:
    for m: Dictionary in _models:
        for n in m["nodes"]:
            if is_instance_valid(n):
                n.queue_free()
    _models.clear()
    _layers.clear()


## Share of the particles that run (single glows stay whole).
func set_ratio(ratio: float) -> void:
    for layer: Array in _layers:
        for mat: ShaderMaterial in layer[1]:
            mat.set_shader_parameter("body_ratio", ratio if (layer[0] as GPUParticles3D).amount > 3 else 1.0)


## Takes the layers' current colors (after a palette change).
func refresh() -> void:
    for layer: Array in _layers:
        for mat: ShaderMaterial in layer[1]:
            _look(layer[0], mat)


## Moves the clock on and notes the bones when due.
func tick(delta: float) -> void:
    if _models.is_empty():
        return
    _clock += delta
    if _clock > _until + _longest + 0.1:
        clear()
        return
    var due := floori(_clock / _tick)
    for m: Dictionary in _models:
        if due != _newest and is_instance_valid(m["mi"]):
            _note(m, due)
    _newest = due
    for m: Dictionary in _models:
        for n in m["nodes"]:
            if is_instance_valid(n):
                var mat := (n as MeshInstance3D).material_override as ShaderMaterial
                mat.set_shader_parameter("body_clock", _clock)
                mat.set_shader_parameter("body_until", _until)
                mat.set_shader_parameter("body_newest", float(_newest))


func _add(mi: MeshInstance3D, share: float, layers: Array[GPUParticles3D], shaders: Dictionary, unit: float) -> void:
    var counts := []
    var solids := []
    for p in layers:
        counts.append(maxi(roundi(p.amount * share), 1))
        solids.append(null if p.draw_pass_1 is QuadMesh else p.draw_pass_1)
    var baked := _bake(mi.mesh, counts, solids)
    var binds: PackedInt32Array = baked[1]
    var skeleton := mi.get_node_or_null(mi.skeleton) as Skeleton3D
    var skin: Skin = null
    var bones := PackedInt32Array()
    if skeleton != null:
        skin = mi.skin if mi.skin != null else skeleton.create_skin_from_rest_transforms()
        for bind in binds:
            var bone := -1
            if bind >= 0 and bind < skin.get_bind_count():
                bone = skin.get_bind_bone(bind)
                if bone < 0:
                    bone = skeleton.find_bone(skin.get_bind_name(bind))
            bones.append(bone)
    var notes := PackedFloat32Array()
    notes.resize(binds.size() * 12 * ROWS)
    var image := Image.create_empty(binds.size() * 3, ROWS, false, Image.FORMAT_RGBAF)
    var m := {"mi": mi, "skeleton": skeleton, "skin": skin, "binds": binds, "bones": bones, "notes": notes,
            "image": image, "texture": ImageTexture.create_from_image(image), "nodes": []}
    _models.append(m)
    for i in layers.size():
        var p := layers[i]
        var draw := (p.draw_pass_1 as PrimitiveMesh).material as ShaderMaterial
        var mat := ShaderMaterial.new()
        mat.shader = shaders[draw.shader]
        mat.render_priority = draw.render_priority
        var pm := p.process_material as ParticleProcessMaterial
        var values := {"body_random": NOISE, "body_notes": m["texture"], "body_tick": _tick, "body_count": float(counts[i]),
                "body_life": p.lifetime, "body_life_random": pm.lifetime_randomness, "body_delay": float(p.get_meta("delay", 0.0)),
                "body_explosive": p.explosiveness, "body_once": p.one_shot,
                "body_outward": String(p.get_meta("surface")) == "out", "body_direction": pm.direction, "body_spread": deg_to_rad(pm.spread),
                "body_speed": Vector2(pm.initial_velocity_min, pm.initial_velocity_max), "body_gravity": pm.gravity,
                "body_damping": Vector2(pm.damping_min, pm.damping_max), "body_scale": Vector2(pm.scale_min, pm.scale_max),
                "body_size": (p.draw_pass_1 as QuadMesh).size if p.draw_pass_1 is QuadMesh else Vector2.ONE, "body_unit": unit,
                "body_curve": pm.scale_curve}
        for key: String in values:
            mat.set_shader_parameter(key, values[key])
        while _layers.size() <= i:
            _layers.append([layers[_layers.size()], []])
        _layers[i][1].append(mat)
        _look(p, mat)
        var node := MeshInstance3D.new()
        node.mesh = baked[0][i]
        node.material_override = mat
        node.set_meta("qz_shell", true)  # effects leave it out of the model's meshes
        node.set_meta("qz_body", true)
        node.layers = mi.layers
        node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.extra_cull_margin = 8.0  # the particles leave the body
        mi.add_child(node, false, Node.INTERNAL_MODE_BACK)
        node.skeleton = NodePath("")  # the shader places the particles itself
        m["nodes"].append(node)


# The draw material's settings and the color over life, as the layer has them now.
func _look(p: GPUParticles3D, mat: ShaderMaterial) -> void:
    var draw := (p.draw_pass_1 as PrimitiveMesh).material as ShaderMaterial
    for u in draw.shader.get_shader_uniform_list():
        var value: Variant = draw.get_shader_parameter(u.name)
        if value != null:
            mat.set_shader_parameter(u.name, value)
    mat.set_shader_parameter("body_ramp", (p.process_material as ParticleProcessMaterial).color_ramp)


# Writes where every used bone is now into the rows that are due.
func _note(m: Dictionary, due: int) -> void:
    var mi: MeshInstance3D = m["mi"]
    var skeleton: Skeleton3D = m["skeleton"]
    var skin: Skin = m["skin"]
    var binds: PackedInt32Array = m["binds"]
    var bones: PackedInt32Array = m["bones"]
    var place := mi.global_transform
    var now: Array[Transform3D] = []
    for c in binds.size():
        if skeleton != null and is_instance_valid(skeleton) and bones[c] >= 0:
            now.append(place * skeleton.get_bone_global_pose(bones[c]) * skin.get_bind_pose(binds[c]))
        else:
            now.append(place)
    var notes: PackedFloat32Array = m["notes"]
    var wide := binds.size() * 12  # floats in one row
    for note in range(maxi(_newest + 1, due - ROWS + 1), due + 1):
        var at := (note % ROWS) * wide
        for t in now:
            var b := t.basis
            for j in 3:
                notes[at] = b.x[j]
                notes[at + 1] = b.y[j]
                notes[at + 2] = b.z[j]
                notes[at + 3] = t.origin[j]
                at += 4
    m["notes"] = notes
    var image: Image = m["image"]
    image.set_data(binds.size() * 3, ROWS, false, Image.FORMAT_RGBAF, notes.to_byte_array())
    (m["texture"] as ImageTexture).update(image)


# For every layer, `count` x CHOICES particles on random spots of the surface (small areas get fewer), each
# following the strongest bone of its spot. Returns [meshes, bindings of the note columns]. Made once per model.
static func _bake(mesh: Mesh, counts: Array, solids: Array) -> Array:
    var key := [mesh, counts, solids]
    if _baked.has(key):
        return _baked[key]
    var data := QZCharacterFXSurface._data(mesh)
    var area: PackedFloat32Array = data["area"]
    var picks: PackedInt32Array = data["verts"]
    var per: int = data["k"]
    var columns := {}  # binding -> column
    var meshes := []
    var rng := RandomNumberGenerator.new()
    for i in counts.size():
        rng.seed = hash([i, counts[i]])
        var piece: Array = [] if solids[i] == null else (solids[i] as Mesh).surface_get_arrays(0)
        var shape := PackedVector3Array([Vector3(-0.5, 0.5, 0), Vector3(0.5, 0.5, 0), Vector3(0.5, -0.5, 0), Vector3(-0.5, -0.5, 0)])
        var order := PackedInt32Array([0, 1, 2, 0, 2, 3])
        if not piece.is_empty():
            shape = piece[Mesh.ARRAY_VERTEX]
            order = piece[Mesh.ARRAY_INDEX]
        var verts := PackedVector3Array()
        var uvs := PackedVector2Array()
        var who := PackedFloat32Array()  # particle, which of its spots, bone column
        var normals := PackedFloat32Array()
        var offsets := PackedFloat32Array()
        var indices := PackedInt32Array()
        for q in int(counts[i]) * CHOICES:
            var v := picks[mini(area.bsearch(rng.randf() * area[-1]), picks.size() - 1)]
            var bind := -1
            if per > 0:
                var best := 0
                for k in range(1, per):
                    if data["w"][v * per + k] > data["w"][v * per + best]:
                        best = k
                bind = data["b"][v * per + best]
            if not columns.has(bind):
                columns[bind] = columns.size()
            var first := verts.size()
            var at: Vector3 = data["v"][v]
            var normal: Vector3 = data["n"][v]
            for c in shape.size():
                verts.append(at)
                uvs.append(Vector2(shape[c].x + 0.5, 0.5 - shape[c].y))
                who.append_array(PackedFloat32Array([q / CHOICES, q % CHOICES, columns[bind]]))
                normals.append_array(PackedFloat32Array([normal.x, normal.y, normal.z]))
                offsets.append_array(PackedFloat32Array([shape[c].x, shape[c].y, shape[c].z]))
            for index in order:
                indices.append(first + index)
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = verts
        arrays[Mesh.ARRAY_TEX_UV] = uvs
        arrays[Mesh.ARRAY_CUSTOM0] = who
        arrays[Mesh.ARRAY_CUSTOM1] = normals
        arrays[Mesh.ARRAY_CUSTOM2] = offsets
        arrays[Mesh.ARRAY_INDEX] = indices
        var kind := Mesh.ARRAY_CUSTOM_RGB_FLOAT
        var flags: int = (kind << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (kind << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (kind << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
        var out := ArrayMesh.new()
        out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
        meshes.append(out)
    _baked[key] = [meshes, PackedInt32Array(columns.keys())]
    return _baked[key]
