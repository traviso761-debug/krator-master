@tool
@icon("icons/qz_weapon.svg")
class_name QZWeaponBase
extends Node3D
## A weapon effect: an enchant, a charge, a flash, a banish...

signal finished
## Emitted when the effect starts. `strength` is the Shake value: use it to push your camera.
signal impact(strength: float)

const POINTS := 48

@export_group("Playback")
## Applies itself when the scene starts. Turn off to call apply() or play().
@export var autoplay := true
## The weapon the effect goes on (a MeshInstance3D, or a node with meshes below it). Empty = the parent of this node.
@export var target: Node3D
## Seconds to wait after the scene starts before the first play. Only used with Autoplay.
@export_range(0.0, 30.0, 0.05, "or_greater", "suffix:s") var start_delay := 0.0
## Speed of the whole effect: 1 is normal, 2 is twice as fast, 0.5 is slow motion.
@export_range(0.1, 3.0, 0.05) var speed := 1.0:
    set = set_speed
## Deletes the effect from the scene once it has finished. A dissolve leaves the weapon hidden.
@export var free_when_done := false
## Seconds it stays after fading in. -1 = until stop().
@export_range(-1.0, 60.0, 0.1, "or_greater", "suffix:s") var duration := -1.0:
    set = set_duration

@export_group("Repeat")
## Once, or repeat every Interval seconds.
@export_enum("once", "repeat") var mode := "once":
    set = set_mode
## Seconds between two plays in Repeat mode, from the start of one to the start of the next.
@export_range(0.05, 60.0, 0.01, "or_greater", "suffix:s") var interval := 2.0

@export_group("Weapon")
## The way the blade points in your mesh, from the hilt to the tip. Auto takes the longest side of the mesh, with the tip at the end farthest from
## the mesh origin (where the hand holds it). Effects spread from the hilt to the tip along it.
@export_enum("Auto", "+X", "-X", "+Y", "-Y", "+Z", "-Z") var blade_direction := 0

@export_group("Look")
## Effect color.
@export var palette := "white":
    set = set_palette
## Your own colors (QZWeaponColors), used instead of Palette when set.
@export var custom_palette: QZWeaponColors:
    set(v):
        custom_palette = v
        if v != null and not v.changed.is_connected(_recolor_custom):
            v.changed.connect(_recolor_custom)
        _recolor_custom()
## Particle and arc amount, and light brightness (0 to 1).
@export_range(0.0, 1.0, 0.01) var intensity := 1.0:
    set = set_intensity
## Size of the patterns on the weapon (ice crystals, cracks, veins): above 1 is finer, below 1 is bigger.
@export_range(0.1, 5.0, 0.05, "or_greater") var pattern_scale := 1.0:
    set(v):
        pattern_scale = v
        for pair in _mats:
            (pair[0] as ShaderMaterial).set_shader_parameter("pattern_scale", v)
## Multiplies the brightness of the effect's light: 1 is as designed, 0 turns the light off.
@export_range(0.0, 2.0, 0.05) var light_scale := 1.0:
    set = set_light_scale

@export_group("Timing")
## Seconds the effect takes to come on. On a dissolve or materialize this is how long the dissolve takes.
@export_range(0.01, 10.0, 0.01, "suffix:s") var fade_in := 0.4
## Seconds the effect takes to go away after stop(). On a dissolve: how long the weapon takes to come back.
@export_range(0.01, 10.0, 0.01, "suffix:s") var fade_out := 0.4

@export_group("Impact")
## Number sent with the `impact` signal for your camera shake.
@export var shake := 0.0
## Brightness of the effect's light.
@export var light_energy := 1.0
## How much the light flickers, 0 = steady.
@export_range(0.0, 1.0, 0.01) var light_flicker := 0.0

@export_group("Materials")
## Drawn over the weapon (ice, stone, gold, glow).
@export var coat: ShaderMaterial
## Drawn around the weapon, slightly bigger (flames, auras, outlines).
@export var shell: ShaderMaterial
## Low quality leaves the Shell layer out (flames or an aura around the body). Off where the shell is the
## effect itself, as in the outlines.
@export var shell_optional := false
## Drawn instead of the weapon (dissolve, ghost, cloak).
@export var replacement: ShaderMaterial
## The effect runs backwards: the weapon appears (materialize), then the effect removes itself.
@export var reverse := false
## At the end the weapon stays gone (dissolve away). stop() brings it back.
@export var hide_at_end := false
## Built-in versions of the particle draw shaders. A layer on the weapon's surface whose shader has an entry is
## built into the weapon, which is much cheaper with many weapons. The pack's effects are filled in.
@export var body_shaders: Dictionary[Shader, Shader] = {}:
    set(v):
        body_shaders = v
        update_configuration_warnings()

@export_group("Ground", "ground_")
## Decal-like: marks, rings and floor glows are painted onto the surfaces inside a box around them,
## so they follow slopes and steps (those surfaces must write depth). Flat Plane: flat sheets, cheaper.
@export_enum("Decal-like:1", "Flat Plane:2") var ground_mode := 1:
    set(v):
        ground_mode = v
        _ground_changed()
        update_configuration_warnings()
        notify_property_list_changed()  # the options below only show when they do something
## How far the decal box reaches up from the mark's center, in meters (not the box's whole height).
## The paint thins out near this limit. Scaling the effect does not change it.
@export_range(0.05, 10.0, 0.05, "or_greater", "suffix:m") var ground_box_top := 0.5:
    set(v):
        ground_box_top = v
        _ground_changed()
## How far the decal box reaches down from the mark's center, in meters: raise it for steps and
## ditches. The paint thins out near this limit. Scaling the effect does not change it.
@export_range(0.05, 10.0, 0.05, "or_greater", "suffix:m") var ground_box_bottom := 1.0:
    set(v):
        ground_box_bottom = v
        _ground_changed()
## Steepest surface painted, measured from the mark's own up direction: 0 = level surfaces only,
## 50 = floors and ramps but not walls, 90 = every surface.
@export_range(0.0, 90.0, 1.0, "suffix:°") var ground_max_slope := 50.0:
    set(v):
        ground_max_slope = v
        _ground_changed()
## For each flat ground shader, the one that paints it as a decal. Only shown while a part has no
## entry (your own shader): add the pair here.
@export var ground_wrap_shaders: Dictionary[Shader, Shader] = {}:
    set(v):
        ground_wrap_shaders = v
        _ground_changed()
        update_configuration_warnings()

@export_group("Editor")
## Plays in the editor viewport. The preview is never saved.
@export var preview_in_editor := true:
    set = set_preview_in_editor
## The weapon the editor previews on when the effect has none. Empty = a plain stand-in blade.
@export_file("*.tscn", "*.scn", "*.glb", "*.gltf") var preview_model := "":
    set(v):
        preview_model = v
        _preview_model_changed()
## Plays the effect once now, in the editor.
@export_tool_button("Play", "Play") var _btn_play := _tool_play
## Stops the effect.
@export_tool_button("Stop", "Stop") var _btn_stop := stop
## Stops the effect and plays it again from the start.
@export_tool_button("Restart", "Reload") var _btn_restart := restart

var active := false
## How far the effect is on the weapon right now (0..1).
var amount := 0.0
## Particle scale of this effect (see QZWeaponQuality).
var quality := 1.0

var _preview: QZWeaponPreview
var _preview_id := 0
var _dummy: Node3D
var _given: Node3D  # the model of the last apply()
var _model: Node3D
var _has_model := false
var _meshes: Array[MeshInstance3D] = []
var _shells: Array[MeshInstance3D] = []
var _extra_shells: Array[MeshInstance3D] = []  # the ones low quality hides
var _hidden: Array[MeshInstance3D] = []  # originals that a replacement stands in for
var _hid_model := false
var _mats: Array = []  # [copy, original] of every material the effect draws on the model
var _surface: QZWeaponSurface
var _points := {}  # front? -> [position image, normal image, position texture, normal texture]
var _now: Array[GPUParticles3D] = []
var _streams: Array[GPUParticles3D] = []
var _end_bursts: Array[GPUParticles3D] = []
var _skin: Array[GPUParticles3D] = []  # surface layers that still run as particles
var _built: Array[GPUParticles3D] = []  # surface layers built into the model
var _body := QZWeaponBody.new()
var _arcs: Array[QZWeaponArcs] = []
var _parts: Array[MeshInstance3D] = []
var _light: Light3D
var _tween: Tween
var _flash_tween: Tween
var _speed_base := {}
var _linger := 0.0
var _box := AABB(Vector3(-0.1, -0.1, -0.5), Vector3(0.2, 0.2, 1.0))
var _blade_of := {}  # mesh -> {axis, side, start (meters along the axis from the mesh origin), length (meters), hilt, tip (mesh space)}
var _cur := {}  # the blade of the mesh whose materials are being made
var _lead: MeshInstance3D  # the mesh the particles follow: the longest one
var _zones: Array[QZWeaponZone] = []
var _zoned: Array[GPUParticles3D] = []  # emitters that fill the zones
var _zone_info: Array = []  # the zones as boxes in the world: {frame, size, axis, sign}
var _zone_key: Array = []
var _zone_image: Image
var _zone_tex: ImageTexture
var _wrap_tpl: Array[MeshInstance3D] = []  # the wrap layers as drawn in the scene (never shown): one copy per zone is made when the effect plays
var _wraps: Array[MeshInstance3D] = []

const ZONE_POINTS := 512
var _id := 0
var _since := 0.0
var _armed := false
var _base := "white"


func _ready() -> void:
    if not _begin():
        return
    _base = String(get_meta("palette_base", "white"))
    _scan()
    _zones.assign(_find_zones())
    _look_ready()
    _idle()
    _finish_ready()


func _process(delta: float) -> void:
    if _has_model and not is_instance_valid(_model):  # the model was freed under us
        _release()
        active = false
        return
    if _has_model or active:
        _follow()
    _body.tick(delta * speed)
    if mode == "repeat" and _armed:
        _since += delta
        if _since >= interval:
            play()


# ---- API

## Starts the effect on `model`.
func apply(model: Node3D) -> void:
    _given = model
    play()


## Starts the effect (again) on `target`, the last applied model or the parent.
func play() -> void:
    if not is_inside_tree():
        return
    _release()
    _id += 1
    var id := _id
    active = true
    _armed = true
    _since = 0.0
    _model = _find_model()
    _has_model = _model != null
    _meshes = _meshes_of(_model)
    for mi in _meshes:
        if not mi.is_node_ready():  # nodes cannot be added to a model that is still being set up
            play.call_deferred()
            return
    if _meshes.is_empty() and not Engine.is_editor_hint():
        push_warning("Weapon effect '%s': no visible MeshInstance3D to apply to (put the effect under your weapon, set `target` or call apply(weapon))" % name)
    if reverse and _has_model and not Engine.is_editor_hint():
        _model.visible = true  # materialize: a model that was hidden appears
    _update_box()
    _build()
    _set_amount(1.0 if reverse else 0.0)
    _set_flash(0.0)
    _follow()
    set_process(true)
    for p in _parts:
        p.visible = true
    _apply_amount()
    for p in _now + _streams:
        _fire(p, float(p.get_meta("delay", 0.0)) / speed, id)
    _start_body()
    for a in _arcs:
        if a.material != null:
            a.time_scale = speed
            a.begin(_surface, _own(a.material, 1.0))
    _tween = create_tween().set_speed_scale(speed)
    _tween.tween_method(_set_amount, amount, 0.0 if reverse else 1.0, maxf(fade_in, 0.01))
    if reverse or hide_at_end:
        _tween.tween_callback(_complete.bind(id))
    elif duration >= 0.0:
        _tween.tween_interval(maxf(duration, 0.01))
        _tween.tween_callback(stop)
    impact.emit(shake)


## Fades the effect out (a dissolved model comes back).
func stop() -> void:
    _armed = false
    if not active:
        return
    _id += 1
    var id := _id
    active = false
    _set_emitting(false)
    if not reverse and not hide_at_end:  # the layers made for the moment it is let go
        for p in _end_bursts:
            p.restart()
            p.emitting = true
    if _tween:
        _tween.kill()
    _show_model()
    if reverse:
        _clear(id)
        return
    _tween = create_tween().set_speed_scale(speed)
    _tween.tween_method(_set_amount, amount, 0.0, maxf(fade_out, 0.01))
    _tween.tween_callback(_clear.bind(id))


func remove() -> void:
    stop()


## Stops at once, then plays again.
func restart() -> void:
    _release()
    play()


## A flash on the effect. With a world `point` (a hit) a shield also ripples from there.
func pulse(point := Vector3.INF) -> void:
    if not active:
        return
    if point.is_finite():
        for p in _parts:
            if p.material_override is ShaderMaterial:
                var local := p.global_transform.affine_inverse() * point
                (p.material_override as ShaderMaterial).set_shader_parameter("hit_dir", local.normalized())
    if _flash_tween:
        _flash_tween.kill()
    _flash_tween = create_tween().set_speed_scale(speed)
    _flash_tween.tween_method(_set_flash, 1.0, 0.0, 0.55)


## Scales the number of particles and arcs (0..1).
func set_intensity(v: float) -> void:
    intensity = clampf(v, 0.0, 1.0)
    if _live():
        _apply_amount()


## Particle scale of this effect.
func set_quality(q: float) -> void:
    var was := QZWeaponQuality.level(quality)
    quality = clampf(q, 0.05, 1.0)
    _apply_amount()
    if active and QZWeaponQuality.level(quality) != was:
        _start_body()


## Recolors the effect.
func set_palette(palette_name: String) -> void:
    palette = palette_name
    if _live():
        if custom_palette == null and palette != "" and not QZWeaponPalette.PALETTES.has(palette):
            push_warning("QZWeaponPalette: there is no palette named \"%s\"." % palette)
            return
        QZWeaponPalette.walk(self, _colors(), get_instance_id())
        for pair in _mats:
            _paint(pair[0], pair[1])
        _body.refresh()


## Seconds the effect stays on (-1 = until stop()). In the editor the preview restarts so you see the change.
func set_duration(v: float) -> void:
    duration = v
    if Engine.is_editor_hint() and _preview != null and is_node_ready() and preview_in_editor:
        _editor_replay()


## once or repeat.
func set_mode(v: String) -> void:
    mode = v
    if is_node_ready() and mode == "repeat" and _live():
        set_process(true)
    notify_property_list_changed()


## Speed of everything (0.1..3, 1 = normal).
func set_speed(v: float) -> void:
    speed = clampf(v, 0.1, 3.0)
    if _live():
        _apply_speed()


## Multiplies the brightness of the light (0 = no light).
func set_light_scale(v: float) -> void:
    light_scale = clampf(v, 0.0, 2.0)


## Turns the editor preview on or off.
func set_preview_in_editor(on: bool) -> void:
    preview_in_editor = on
    if Engine.is_editor_hint() and _preview != null:
        if on:
            _editor_replay()
        else:
            _preview_id += 1
            _release()
            _drop_dummy()
            active = false
            _armed = false


# ---- the model

func _find_model() -> Node3D:
    if is_instance_valid(_given):
        return _given
    if is_instance_valid(target):
        return target
    var parent := get_parent() as Node3D
    if not Engine.is_editor_hint():
        return parent
    if not _meshes_of(parent).is_empty():
        return parent
    if _dummy == null:  # never saved
        _dummy = (load(preview_model) as PackedScene).instantiate() if not preview_model.is_empty() else stand_in()
        add_child(_dummy, false, Node.INTERNAL_MODE_BACK)
    return _dummy


## A plain sword (blade, guard, grip as one mesh, hilt at the origin, tip toward -Z): the pack has no models of its own.
static func stand_in() -> Node3D:
    var st := SurfaceTool.new()
    for part: Array in [[Vector3(0.07, 0.018, 0.8), Vector3(0, 0, -0.45)], [Vector3(0.26, 0.04, 0.045), Vector3(0, 0, -0.03)], [Vector3(0.03, 0.03, 0.2), Vector3(0, 0, 0.1)]]:
        var b := BoxMesh.new()
        b.size = part[0]
        st.append_from(b, 0, Transform3D(Basis(), part[1]))
    var steel := StandardMaterial3D.new()
    steel.albedo_color = Color(0.55, 0.58, 0.64)
    steel.metallic = 0.9
    steel.roughness = 0.35
    var mi := MeshInstance3D.new()
    mi.mesh = st.commit()
    mi.material_override = steel
    var root := Node3D.new()
    root.add_child(mi)
    return root


func _preview_model_changed() -> void:
    update_configuration_warnings()
    if is_node_ready() and _preview != null:
        _release()
        _drop_dummy()
        if preview_in_editor:
            _editor_replay()


func _drop_dummy() -> void:
    if _dummy != null:
        _dummy.queue_free()
        _dummy = null


# The visible meshes of a model, without the meshes that belong to these effects.
func _meshes_of(model: Node3D) -> Array[MeshInstance3D]:
    var out: Array[MeshInstance3D] = []
    if model == null:
        return out
    var all := model.find_children("*", "MeshInstance3D", true, false)
    if model is MeshInstance3D:
        all.push_front(model)
    for m in all:
        var mi := m as MeshInstance3D
        if mi.mesh == null or mi.has_meta("qz_shell") or not mi.visible:
            continue
        var n: Node = mi
        while n != model and not n is QZWeaponBase:
            n = n.get_parent()
        if n == model:
            out.append(mi)
    return out


func _build() -> void:
    _blade_of.clear()
    _lead = null
    for mi in _meshes:
        var unit := _unit(mi)
        _cur = _blade(mi, unit)
        _blade_of[mi] = _cur
        if _lead == null or _cur["length"] > _blade_of[_lead]["length"]:
            _lead = mi
        if coat:
            _shell_on(mi, false).material_override = _own(coat, unit)
        if shell:
            var around := _shell_on(mi, true)
            around.material_override = _own(shell, unit)
            if shell_optional:
                _extra_shells.append(around)
        if replacement:
            var s := _shell_on(mi, false)
            s.cast_shadow = mi.cast_shadow
            for i in mini(s.mesh.get_surface_count(), mi.mesh.get_surface_count()):
                var m := _own(replacement, unit)
                _copy_look(mi.get_active_material(i), m)
                s.set_surface_override_material(i, m)
            # hidden through the renderer: the node itself is not changed
            RenderingServer.instance_set_visible(mi.get_instance(), false)
            _hidden.append(mi)
    _build_zones()
    for p in _parts:
        if p.material_override is ShaderMaterial:
            p.material_override = QZWeaponPalette.copy(p.material_override, get_instance_id())
    _build_wraps()
    if (_skin.is_empty() and _arcs.is_empty()) or _meshes.is_empty():
        return
    _surface = QZWeaponSurface.new(_meshes, _zone_keep())
    if _surface.pool.is_empty():
        return
    for p in _skin:
        var key := p.has_meta("front")
        if not _points.has(key):
            var a := Image.create_empty(POINTS, 1, false, Image.FORMAT_RGBF)
            var b := Image.create_empty(POINTS, 1, false, Image.FORMAT_RGBF)
            _points[key] = [a, b, ImageTexture.create_from_image(a), ImageTexture.create_from_image(b)]
        var pm := QZWeaponPalette.copy(p.process_material, get_instance_id()) as ParticleProcessMaterial
        p.process_material = pm
        var out := String(p.get_meta("surface")) == "out"
        pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_DIRECTED_POINTS if out else ParticleProcessMaterial.EMISSION_SHAPE_POINTS
        pm.emission_point_count = POINTS
        pm.emission_point_texture = _points[key][2]
        pm.emission_normal_texture = _points[key][3]


func _shell_on(mi: MeshInstance3D, smooth: bool) -> MeshInstance3D:
    var s := MeshInstance3D.new()
    s.mesh = QZWeaponSurface.bake(mi.mesh, smooth)
    s.set_meta("qz_shell", true)
    s.layers = mi.layers
    s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    s.skeleton = NodePath("")
    mi.add_child(s, false, Node.INTERNAL_MODE_BACK)
    var sk := mi.get_node_or_null(mi.skeleton)
    if sk is Skeleton3D:
        s.skin = mi.skin
        s.skeleton = s.get_path_to(sk)
    _shells.append(s)
    return s


# This play's own copy of a material (and of its next passes), in the effect's color.
func _own(mat: ShaderMaterial, unit: float) -> ShaderMaterial:
    var m := mat.duplicate() as ShaderMaterial
    m.set_meta("ep_src", mat)
    m.set_shader_parameter("unit_scale", unit)
    m.set_shader_parameter("pattern_scale", pattern_scale)
    if not _cur.is_empty():
        m.set_shader_parameter("blade_axis", _cur["axis"])
        m.set_shader_parameter("blade_side", _cur["side"])
        m.set_shader_parameter("base_y", _cur["start"])
        m.set_shader_parameter("height", _cur["length"])
    _mats.append([m, mat])
    _paint(m, mat)
    if mat.next_pass is ShaderMaterial:
        m.next_pass = _own(mat.next_pass, unit)
    return m


func _paint(m: ShaderMaterial, src: ShaderMaterial) -> void:
    if _recolored():
        QZWeaponPalette.paint(m, _colors())
    elif src.shader != null:  # the colors the effect was made in (or that you edited)
        for u in src.shader.get_shader_uniform_list():
            var n := String(u.name)
            if n.begins_with("col_") or n.ends_with("color"):
                m.set_shader_parameter(n, src.get_shader_parameter(n))


func _colors() -> Dictionary:
    if custom_palette != null:
        return custom_palette.to_dictionary()
    return QZWeaponPalette.PALETTES[palette if QZWeaponPalette.PALETTES.has(palette) else _base]


# A light color changed by hand while the editor preview runs is kept and saved.
func _keep_light_color() -> void:
    if _light != null and not _light.light_color.is_equal_approx(_colors()["light"]):
        _preview.keep(_light, "light_color", _light.light_color)


func _recolored() -> bool:
    return custom_palette != null or (palette != "" and palette != _base and QZWeaponPalette.PALETTES.has(palette))


# A replacement keeps the look of the material it stands in for: color, textures, roughness, metal.
func _copy_look(from: Material, to: ShaderMaterial) -> void:
    var look := {}
    if from is BaseMaterial3D:
        var b := from as BaseMaterial3D
        look = {"albedo": b.albedo_color, "albedo_tex": b.albedo_texture, "roughness": b.roughness, "metallic": b.metallic,
                "normal_tex": b.normal_texture if b.normal_enabled else null, "uv_scale": Vector2(b.uv1_scale.x, b.uv1_scale.y), "uv_offset": Vector2(b.uv1_offset.x, b.uv1_offset.y)}
    elif from is ShaderMaterial:
        for n in ["albedo", "albedo_color", "base_color"]:
            var c: Variant = (from as ShaderMaterial).get_shader_parameter(n)
            if c is Color or c is Vector3:
                look["albedo"] = c
                break
        for n in ["albedo_tex", "albedo_texture", "texture_albedo"]:
            var t: Variant = (from as ShaderMaterial).get_shader_parameter(n)
            if t is Texture2D:
                look["albedo_tex"] = t
                break
    var m := to
    while m != null:
        for k in look:
            if look[k] != null:
                m.set_shader_parameter(k, look[k])
        m = m.next_pass as ShaderMaterial


# Meters per unit of the mesh.
func _unit(mi: MeshInstance3D) -> float:
    var s := mi.global_basis.get_scale().abs()
    return maxf((s.x + s.y + s.z) / 3.0, 0.0001)


# The blade of a mesh: its axis from the hilt to the tip, a direction across it, and how far it reaches along the axis.
func _blade(mi: MeshInstance3D, unit: float) -> Dictionary:
    var box := mi.get_aabb()
    var i := box.size.max_axis_index()
    var dir := 1.0
    if blade_direction > 0:
        i = (blade_direction - 1) / 2
        dir = 1.0 if (blade_direction - 1) % 2 == 0 else -1.0
    elif absf(box.position[i]) > absf(box.end[i]):
        dir = -1.0  # the tip is the end farther from the mesh origin
    var axis := Vector3.ZERO
    axis[i] = dir
    var side := Vector3.ZERO
    side[(i + 1) % 3] = 1.0
    var lo := box.position[i] if dir > 0.0 else -box.end[i]  # where the mesh starts, measured along the axis
    var hilt := box.get_center()
    var tip := hilt
    hilt[i] = dir * lo
    tip[i] = dir * (lo + box.size[i])
    return {"axis": axis, "side": side, "start": lo * unit, "length": maxf(box.size[i] * unit, 0.01), "hilt": hilt, "tip": tip}


# The zones as boxes in the world: {frame (middle, no scale), size (meters), axis (index of the long side), sign (+1 when the tip is toward + that axis)}.
# No zone = the whole mesh.
func _zone_boxes() -> Array:
    var out := []
    if _lead == null or not is_instance_valid(_lead):
        return out
    if _zones.is_empty():
        var b: Dictionary = _blade_of[_lead]
        var at := _lead.global_transform
        var box := _lead.get_aabb()
        var axis: int = (b["axis"] as Vector3).abs().max_axis_index()
        out.append({"frame": Transform3D(at.basis.orthonormalized(), at * box.get_center()), "size": box.size * at.basis.get_scale().abs(), "axis": axis, "sign": (b["axis"] as Vector3)[axis]})
        return out
    for z in _zones:
        var frame := z.frame()
        var size := z.size()
        var axis := size.max_axis_index()
        var way := 1.0 if (_lead.global_position - frame.origin).dot(frame.basis[axis]) < 0.0 else -1.0  # the tip is the end farther from the mesh origin
        out.append({"frame": frame, "size": size, "axis": axis, "sign": -way if z.flip else way})
    return out


# Spreads the emission points over the zones when they are new or moved: random points on the weapon's own surface inside the zones (a bit off it,
# along the normal), in its space, so a swinging weapon needs no update. With no surface inside the zones the points fill their volume.
func _sync_zones(force := false) -> void:
    if _lead == null or not is_instance_valid(_lead):
        return
    var inv := _lead.global_transform.affine_inverse()
    var key := []
    for z in _zones:
        key.append(inv * z.global_transform)
    var same := key.size() == _zone_key.size()
    for i in (key.size() if same else 0):
        same = same and (key[i] as Transform3D).is_equal_approx(_zone_key[i])
    if same and not force:
        return
    _zone_key = key
    _zone_info = _zone_boxes()
    _fit_wraps()
    if _zoned.is_empty():
        return
    var found := QZWeaponSurface.sample(_lead, ZONE_POINTS, _zone_keep())
    var pos: PackedVector3Array = found[0]
    var nor: PackedVector3Array = found[1]
    var total := 0.0
    for b: Dictionary in _zone_info:
        var s: Vector3 = b["size"]
        total += s.x * s.y * s.z
    for i in ZONE_POINTS:
        var at: Vector3
        if not pos.is_empty():
            at = pos[i % pos.size()] + nor[i % pos.size()] * 0.01
        else:
            var pick := randf() * total
            var chosen: Dictionary = _zone_info[-1]
            for b: Dictionary in _zone_info:
                var s: Vector3 = b["size"]
                pick -= s.x * s.y * s.z
                if pick <= 0.0:
                    chosen = b
                    break
            at = inv * ((chosen["frame"] as Transform3D) * (Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (chosen["size"] as Vector3)))
        _zone_image.set_pixel(i, 0, Color(at.x, at.y, at.z))
    _zone_tex.update(_zone_image)


# The emitters get the points.
func _build_zones() -> void:
    _zones.assign(_find_zones())  # zones added since the scene opened
    if _lead == null:
        return
    _zone_image = Image.create_empty(ZONE_POINTS, 1, false, Image.FORMAT_RGBF)
    _zone_tex = ImageTexture.create_from_image(_zone_image)
    _sync_zones(true)
    for p in _zoned:
        var pm := QZWeaponPalette.copy(p.process_material, get_instance_id()) as ParticleProcessMaterial
        pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINTS
        pm.emission_point_count = ZONE_POINTS
        pm.emission_point_texture = _zone_tex
        p.process_material = pm


# The wrap layers (a sleeve, ribbons, crystals) get one copy on every zone. They are made in the unit space of the zone's box and are its children, so
# they follow it and fit its size. With no zone they fit the weapon's own box.
func _build_wraps() -> void:
    if _wrap_tpl.is_empty() or _lead == null or _zone_info.is_empty():
        return
    var hosts: Array = []
    if _zones.is_empty():
        var box := _lead.get_aabb()
        hosts.append([_lead, Transform3D(Basis.from_scale(box.size), box.get_center())])
    else:
        for z in _zones:
            hosts.append([z, Transform3D()])
    for i in hosts.size():
        var info: Dictionary = _zone_info[mini(i, _zone_info.size() - 1)]
        for t in _wrap_tpl:
            var mi := MeshInstance3D.new()
            if String(t.get_meta("fit", "")) == "mesh":  # a copy of the weapon's own mesh, limited to the zone
                mi.mesh = QZWeaponSurface.bake(_lead.mesh, true)
                mi.material_override = _own(t.material_override as ShaderMaterial, 1.0)
                mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                mi.layers = _lead.layers
                mi.set_meta("qz_shell", true)
                mi.set_meta("qz_zone", mini(i, _zone_info.size() - 1))
                _lead.add_child(mi, false, Node.INTERNAL_MODE_BACK)
                _wraps.append(mi)
                _parts.append(mi)
                continue
            mi.mesh = QZWeaponWrap.mesh(t, info["axis"], info["sign"], info["size"])
            mi.material_override = _own(t.material_override as ShaderMaterial, 1.0)
            mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            mi.set_meta("qz_shell", true)
            mi.transform = hosts[i][1]
            (hosts[i][0] as Node).add_child(mi)
            _wraps.append(mi)
            _parts.append(mi)
    _fit_wraps()


# The copies of the weapon's mesh learn where their zone is on it.
func _fit_wraps() -> void:
    if _lead == null or not is_instance_valid(_lead):
        return
    for w in _wraps:
        if not is_instance_valid(w) or not w.has_meta("qz_zone"):
            continue
        var info: Dictionary = _zone_info[mini(int(w.get_meta("qz_zone")), _zone_info.size() - 1)]
        var m := w.material_override as ShaderMaterial
        m.set_shader_parameter("box_inv", Projection((info["frame"] as Transform3D).affine_inverse() * _lead.global_transform))
        m.set_shader_parameter("box_size", info["size"])
        m.set_shader_parameter("box_axis", info["axis"])
        m.set_shader_parameter("box_way", signf(info["sign"]))


# Keeps the arcs on the zones: true when the surface point (mesh space) lies in a zone.
func _zone_keep() -> Callable:
    if _zones.is_empty():
        return Callable()
    var boxes := _zone_boxes()
    return func(mi: MeshInstance3D, v: Vector3) -> bool:
        var w := mi.global_transform * v
        for b: Dictionary in boxes:
            var l: Vector3 = (b["frame"] as Transform3D).affine_inverse() * w
            var h: Vector3 = (b["size"] as Vector3) * 0.5
            if absf(l.x) <= h.x and absf(l.y) <= h.y and absf(l.z) <= h.z:
                return true
        return false


# The hilt and the tip of the weapon in the world.
func _ends() -> Array[Vector3]:
    if _lead == null or not is_instance_valid(_lead):
        return [global_position, global_position + Vector3.UP * 0.5]
    var b: Dictionary = _blade_of[_lead]
    var at := _lead.global_transform
    return [at * (b["hilt"] as Vector3), at * (b["tip"] as Vector3)]


func _update_box() -> void:
    var box := AABB()
    var first := true
    for mi in _meshes:
        if not is_instance_valid(mi) or mi.mesh == null:
            continue
        var b := mi.global_transform * mi.get_aabb()
        box = b if first else box.merge(b)
        first = false
    _box = AABB(global_position + Vector3(-0.4, 0.0, -0.4), Vector3(0.8, 1.8, 0.8)) if first else box


# Each frame: follow the model, move the emission points, update the light.
func _follow() -> void:
    _update_box()
    for mi in _hidden:
        if is_instance_valid(mi):
            RenderingServer.instance_set_visible(mi.get_instance(), false)  # showing the node again would bring the original back
    _sync_zones()
    var ends := _ends()
    var length := ends[0].distance_to(ends[1])
    var front := _front_height()
    var front_on := amount > 0.02 and amount < 0.98
    for c in get_children():
        if not (c is Node3D) or not c.has_meta("place"):
            continue
        var size := float(c.get_meta("size", 1.0))
        var unit := Basis.from_scale(Vector3.ONE * QZWeaponSize.of(self)) if c is GPUParticles3D else Basis()
        match String(c.get_meta("place")):
            "center":
                c.global_transform = Transform3D(unit, ends[0].lerp(ends[1], 0.5))
            "base":
                c.global_transform = Transform3D(unit, ends[0])
            "tip":
                c.global_transform = Transform3D(unit, ends[1])
            "sphere":
                c.global_transform = Transform3D(Basis().scaled(Vector3.ONE * length * 0.62 * size), ends[0].lerp(ends[1], 0.5))
            "front":
                c.global_transform = Transform3D(unit, ends[0].lerp(ends[1], front))
            "zone":
                if c is GPUParticles3D and _lead != null:
                    c.global_transform = _lead.global_transform  # the points are in the weapon's own space
    if active:
        for p in _streams:
            if p.has_meta("front") and p.emitting != front_on:
                p.emitting = front_on
    _update_points(front)
    _update_light(front_on)


# Where the dissolve front is (0 = hilt, 1 = tip): the same math as the cut in weapon_dissolve.gdshader.
func _front_height() -> float:
    var g: Variant = _dissolve_value("grad")
    var e: Variant = _dissolve_value("edge_w")
    if g == null or e == null:
        return 0.0  # not a dissolve: nothing follows a front
    var ew := float(e)
    var cut := amount * (1.0 + ew) - ew * 0.5
    var h := clampf((cut / (1.0 - ew) - 0.5 * (1.0 - float(g))) / maxf(float(g), 0.1), 0.0, 1.0)
    return h if _dissolve_value("from_bottom") != false else 1.0 - h


# The replacement material's value, or the one its shader declares.
func _dissolve_value(param: String) -> Variant:
    if replacement == null or replacement.shader == null:
        return null
    var v: Variant = replacement.get_shader_parameter(param)
    return RenderingServer.shader_get_parameter_default(replacement.shader.get_rid(), param) if v == null else v


func _update_points(front: float) -> void:
    if _surface == null or _points.is_empty():
        return
    var n := _surface.pool.size()
    for key in _points:
        var ids: Array[int] = []
        if key:  # the points near the dissolve front
            var h := maxf(_box.size.y, 0.1)
            for i in n:
                if absf((_surface.rest[i].y - _box.position.y) / h - front) < 0.07:
                    ids.append(i)
                    if ids.size() == POINTS:
                        break
        var data: Array = _points[key]
        var emitter: GPUParticles3D
        for p in _skin:
            if p.has_meta("front") == key:
                emitter = p
                break
        var inv := emitter.global_transform.affine_inverse()
        for i in POINTS:
            var q := _surface.point(ids[i % ids.size()] if not ids.is_empty() else (i * 7) % n)
            var at: Vector3 = inv * (q[0] as Vector3)
            var nr: Vector3 = q[1]
            (data[0] as Image).set_pixel(i, 0, Color(at.x, at.y, at.z))
            (data[1] as Image).set_pixel(i, 0, Color(nr.x, nr.y, nr.z))
        (data[2] as ImageTexture).update(data[0])
        (data[3] as ImageTexture).update(data[1])


func _update_light(front_on: bool) -> void:
    if _light == null:
        return
    var k := (1.0 if front_on else 0.0) if hide_at_end or reverse else amount
    if not _arcs.is_empty():
        k *= 0.3 + _arcs[0].level
    if light_flicker > 0.0:
        var t := Time.get_ticks_msec() * 0.001
        k *= 1.0 - light_flicker * (0.5 + 0.5 * sin(t * 17.0) * sin(t * 29.3 + 1.7))
    var flash: float = 0.0
    if _flash_tween != null and _flash_tween.is_running():
        flash = 1.0
    var lit := 1.0 if QZWeaponQuality.level(quality) > 1 else 0.0
    _light.light_energy = light_energy * light_scale * intensity * (k + flash) * lit
    _light.visible = _light.light_energy > 0.0


# ---- children

# The zones of this effect: its own children, or else the ones on the weapon it sits under (children of its parent, or of `target`), so one set of zones serves
# every effect you put on the weapon.
func _find_zones() -> Array[QZWeaponZone]:
    var out: Array[QZWeaponZone] = []
    for c in get_children():
        if c is QZWeaponZone:
            out.append(c)
    if out.is_empty():
        var host: Node = target if target != null else get_parent()
        if host != null:
            for c in host.get_children():
                if c is QZWeaponZone:
                    out.append(c)
    return out


func _scan() -> void:
    for c in get_children():
        if c is GPUParticles3D:
            var p := c as GPUParticles3D
            if _can_build(p) and body_shaders.has(((p.draw_pass_1 as PrimitiveMesh).material as ShaderMaterial).shader):
                _built.append(p)
                _linger = maxf(_linger, p.lifetime + float(p.get_meta("delay", 0.0)))
                continue
            if p.has_meta("at_end"):
                _end_bursts.append(p)
            elif p.one_shot:
                _now.append(p)
            else:
                _streams.append(p)
            if p.has_meta("surface"):
                _skin.append(p)
            if String(p.get_meta("place", "")) == "zone":
                _zoned.append(p)
            _linger = maxf(_linger, p.lifetime + float(p.get_meta("delay", 0.0)))
        elif c is QZWeaponArcs:
            _arcs.append(c)
            _linger = maxf(_linger, (c as QZWeaponArcs).life.y)
        elif c is MeshInstance3D:
            if c.has_meta("wrap"):
                _wrap_tpl.append(c)
            else:
                _parts.append(c)
        elif c is Light3D and _light == null:
            _light = c


func _fire(p, delay: float, id: int) -> void:  # untyped: the layer may be gone when the timer ends
    if delay > 0.0:
        get_tree().create_timer(delay).timeout.connect(_fire.bind(p, 0.0, id))
        return
    if id != _id or not is_instance_valid(p) or not is_inside_tree() or _skipped(p as GPUParticles3D):
        return
    if p.has_meta("front"):
        return  # follows the dissolve front (see _follow)
    p.restart()
    p.emitting = true


# True for a layer that can be built into the model: on the surface and not tied to a dissolve's edge or end.
func _can_build(p: Node) -> bool:
    var gp := p as GPUParticles3D
    if gp == null or not gp.has_meta("surface") or gp.has_meta("front") or gp.has_meta("at_end"):
        return false
    var draw := gp.draw_pass_1 as PrimitiveMesh
    return draw != null and draw.material is ShaderMaterial and gp.process_material is ParticleProcessMaterial


# Builds the surface layers onto the model, as the quality allows.
func _start_body() -> void:
    var layers: Array[GPUParticles3D] = []
    var level := QZWeaponQuality.level(quality)
    if level > 0:
        layers.assign(_built.filter(func(p: GPUParticles3D) -> bool: return not _skipped(p)))
    var every := QZWeaponBody.TICK * (1.0 if level == 3 else 2.0)
    _body.start(layers, body_shaders, _meshes, QZWeaponSize.of(self), clampf(intensity * quality, 0.0, 1.0), every)


# Low quality drops the decorations (metadata `qz_lux`).
func _skipped(c: Node) -> bool:
    return c.has_meta("qz_lux") and clampf(intensity * quality, 0.0, 1.0) < 0.5


# A dissolve is complete / a materialize has fully appeared.
func _complete(id: int) -> void:
    if id != _id or not is_inside_tree():
        return
    _set_emitting(false)
    for p in _end_bursts:
        p.restart()
        p.emitting = true
    if reverse:
        active = false
        _clear(id)
        return
    if hide_at_end and not Engine.is_editor_hint() and _has_model and is_instance_valid(_model) and _model.visible:
        _model.visible = false  # it is gone (its shadow too); stop() shows it again
        _hid_model = true
    get_tree().create_timer((_linger + 0.1) / speed).timeout.connect(_done.bind(id))


# The effect has faded: the model is as it was. `finished` follows once the last particle is gone.
func _clear(id: int) -> void:
    if id != _id:
        return
    _release_model()
    for p in _parts:
        p.visible = false
    if _light:
        _light.visible = false
    get_tree().create_timer((_linger + 0.1) / speed).timeout.connect(_done.bind(id))


func _done(id: int) -> void:
    if id != _id or not is_inside_tree():
        return
    if not (mode == "repeat" and _armed) and not _has_model:
        set_process(false)
    finished.emit()
    if free_when_done and not Engine.is_editor_hint():
        _hid_model = false  # a dissolved model stays hidden
        queue_free()


func _set_emitting(on: bool) -> void:
    for p in _streams:
        p.emitting = on
    if not on:
        _body.stop()
        for a in _arcs:
            a.end()


func _show_model() -> void:
    if _hid_model and is_instance_valid(_model):
        _model.visible = true
    _hid_model = false


func _release_model() -> void:
    _show_model()
    for w in _wraps:
        _parts.erase(w)
        if is_instance_valid(w):
            w.queue_free()
    _wraps.clear()
    for s in _shells:
        if is_instance_valid(s):
            s.visible = false
            for i in s.get_surface_override_material_count():  # let go in this order, or the renderer asks about a material that is already gone
                s.set_surface_override_material(i, null)
            s.queue_free()
    for mi in _hidden:
        if is_instance_valid(mi) and mi.is_inside_tree():
            RenderingServer.instance_set_visible(mi.get_instance(), mi.is_visible_in_tree())
    _zone_key = []
    _shells.clear()
    _extra_shells.clear()
    _hidden.clear()
    _mats.clear()
    _points.clear()
    _surface = null
    _has_model = false


# Everything off at once.
func _release() -> void:
    _id += 1
    for t in [_tween, _flash_tween]:
        if t:
            t.kill()
    for a in _arcs:
        a.clear()
    _body.clear()
    _release_model()
    _idle()
    amount = 0.0


func _idle() -> void:
    for p in _now + _streams + _end_bursts:
        p.emitting = false
    for p in _parts:
        p.visible = false
    if _light:
        _light.light_energy = 0.0
        _light.visible = false


func _set_amount(v: float) -> void:
    amount = v
    for pair in _mats:
        (pair[0] as ShaderMaterial).set_shader_parameter("amount", v)
    for p in _parts:
        if p.material_override is ShaderMaterial:
            (p.material_override as ShaderMaterial).set_shader_parameter("amount", v)


func _set_flash(v: float) -> void:
    for pair in _mats:
        (pair[0] as ShaderMaterial).set_shader_parameter("flash", v)
    for p in _parts:
        if p.material_override is ShaderMaterial:
            (p.material_override as ShaderMaterial).set_shader_parameter("flash", v)


func _apply_amount() -> void:
    QZWeaponSize.apply(self)
    var r := clampf(intensity * quality, 0.01, 1.0)
    for p in _now + _streams + _end_bursts:
        if p.amount > 3:  # single-particle bodies (a flash) stay whole
            p.amount_ratio = r
    var level := QZWeaponQuality.level(quality)
    for a in _arcs:
        a.amount_ratio = clampf(intensity * quality, 0.0, 1.0) if level > 0 else 0.0
    _body.set_ratio(r)
    for p in _now + _streams + _end_bursts:
        p.visible = level > 0
    for s in _extra_shells:
        if is_instance_valid(s):
            s.visible = level > 1
    if active:
        var floor_stays := shell != null and not shell_optional  # an outline's ring is part of it
        for p in _parts:
            p.visible = level > 0 or floor_stays or not String(p.get_meta("place", "")) in ["feet", "base"]


func _apply_speed() -> void:
    for p in _speed_base:
        if is_instance_valid(p):
            p.speed_scale = float(_speed_base[p]) * speed
    for a in _arcs:
        a.time_scale = speed
    if _tween != null and _tween.is_valid():
        _tween.set_speed_scale(speed)


# ---- plumbing

# True when the controller may touch its children: in game after _ready, in the editor only while previewing.
func _live() -> bool:
    return is_node_ready() and (not Engine.is_editor_hint() or _preview != null)


# First thing in _ready(). False = an editor instance that stays quiet.
func _begin() -> bool:
    set_process(false)
    if Engine.is_editor_hint():
        if not QZWeaponPreview.editing(self):
            return false
        _preview = QZWeaponPreview.new(self)
    _base = String(get_meta("palette_base", "white"))
    add_to_group("qz_weapon")
    if not Engine.is_editor_hint():
        quality = QZWeaponQuality.scale
    return true


func _look_ready() -> void:
    for p in find_children("*", "GPUParticles3D", true, false):
        _speed_base[p] = p.speed_scale
    if _recolored():
        QZWeaponPalette.walk(self, _colors(), get_instance_id())
    _apply_speed()
    QZWeaponGround.apply(self)


func _finish_ready() -> void:
    if Engine.is_editor_hint():
        finished.connect(_editor_replay_later)
        add_child(QZWeaponGroundBox.new(), false, Node.INTERNAL_MODE_BACK)
        if preview_in_editor:
            _editor_replay.call_deferred()
    elif autoplay:
        if start_delay > 0.0:
            get_tree().create_timer(start_delay).timeout.connect(play)
        else:
            play.call_deferred()


func _exit_tree() -> void:
    if _has_model or active:
        _release()
        active = false
    _body.clear()


func _editor_replay() -> void:
    _preview_id += 1
    play()


func _editor_replay_later() -> void:
    var id := _preview_id
    get_tree().create_timer(1.0).timeout.connect(func() -> void:
        if id == _preview_id and is_inside_tree() and preview_in_editor and mode != "repeat":
            _editor_replay())


func _tool_play() -> void:
    if Engine.is_editor_hint() and _preview == null:
        return
    play()


# A changed Ground option shows at once.
func _ground_changed() -> void:
    if _live():
        QZWeaponGround.apply(self)


# Ground options show only where they do something; the wrap shaders only while a part has none.
func _ground_shown(option: String) -> bool:
    if get_child_count() == 0:
        return true
    if option == "ground_wrap_shaders":
        return ground_mode == 1 and not QZWeaponGround.without_wrap(self).is_empty()
    return not QZWeaponGround.parts(self).is_empty() and (option == "ground_mode" or ground_mode == 1)


func _validate_property(property: Dictionary) -> void:
    if property.name in ["coat", "shell", "shell_optional", "replacement", "reverse", "hide_at_end"]:  # the effects of this pack do not use them
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name.begins_with("ground_") and not _ground_shown(property.name):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "palette":
        property.hint = PROPERTY_HINT_ENUM
        property.hint_string = ",".join(PackedStringArray(QZWeaponPalette.names()))
    elif property.name == "body_shaders" and get_child_count() > 0 and not find_children("*", "GPUParticles3D", false, false).any(_can_build):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "duration" and (hide_at_end or reverse):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "interval" and mode != "repeat":
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name in ["light_energy", "light_scale", "light_flicker"] and get_child_count() > 0 and find_children("*", "Light3D", false, false).is_empty():
        property.usage = PROPERTY_USAGE_NO_EDITOR


func _get_configuration_warnings() -> PackedStringArray:
    var w := PackedStringArray()
    var plain := PackedStringArray()
    for c in find_children("*", "GPUParticles3D", false, false):
        if _can_build(c) and not body_shaders.has(((c as GPUParticles3D).draw_pass_1 as PrimitiveMesh).material.shader):
            plain.append(c.name)
    if not plain.is_empty():
        w.append("No entry in Body Shaders for: %s. They run as particles, which costs more with many weapons." % ", ".join(plain))
    if ground_mode == 1:
        var bare := QZWeaponGround.without_wrap(self)
        if not bare.is_empty():
            w.append("No entry in Ground Wrap Shaders for: %s. They stay flat." % ", ".join(bare))
    return w


func _notification(what: int) -> void:
    if _preview == null:
        return
    if what == NOTIFICATION_EDITOR_PRE_SAVE:
        _preview_id += 1
        _release()
        active = false
        _keep_light_color()
        _preview.restore()
        QZWeaponSize.restore(self)
    elif what == NOTIFICATION_EDITOR_POST_SAVE:
        if _recolored():
            QZWeaponPalette.walk(self, _colors(), get_instance_id())
        _apply_speed()
        _apply_amount()
        QZWeaponGround.apply(self)
        if preview_in_editor:
            _editor_replay()


func _recolor_custom() -> void:
    set_palette(palette)
