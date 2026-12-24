@tool
class_name QZIceMagic
extends QZIceBase
## Controller of the 3D ice magic effects: goes on the root of an effect made of crystal meshes
## (qz_ice_magic_part.gd), GPUParticles3D and an OmniLight3D, all under a child named "Spell".
## Emitters read the metadata `delay` and `gate`, the root `impact_at`, as in the other ice effects.

const SHARE := [0.2, 0.38, 0.59, 1.0]  # of each emitter's particles, per Detail
const CRYSTALS := [0.37, 0.56, 0.74, 1.0]  # of the loose crystals (MultiMeshes with metadata `thin`)

@export_group("Quality")
## Low drops the light, shockwaves and refraction and thins crystals and particles. Low and Medium also use lighter meshes. Ultra shows all of them
## and adds color fringes and glitter in the ice.
@export_enum("Low:0", "Medium:1", "High:2", "Ultra:3") var detail := 2:
    set(v):
        detail = clampi(v, 0, 3)
        if _live():
            _apply_detail()

@export_group("Targeting")
## Optional aim point for play(), autoplay and repeat. A Marker3D works as a body socket.
@export var target: Node3D
## Track the target during the cast. Off: its position is taken at launch.
@export var follow_target := false

## Seconds since the cast.
var time := 0.0

var _spell: Node3D
var _targeted := false
var _destination := Vector3.ZERO
var _tracking: Node3D
var _open := false  # an aimed flight: the timers of the base wait until it arrives
var _undo := {}  # [object, property] -> what the scene had


func _ready() -> void:
    _spell = get_node_or_null("Spell")
    super()
    if _live():
        _apply_detail()


func _process(delta: float) -> void:
    super(delta)  # repeat and follow
    if not active or (Engine.is_editor_hint() and _preview == null):
        return
    var step := delta * speed
    time += step
    if _targeted:
        if is_instance_valid(_tracking) and _tracking.is_inside_tree():
            _destination = _tracking.global_position
        _target_step(step)
    _cast_step()


## Casts where it is, toward -Z (or at Target).
func play() -> void:
    if is_instance_valid(target) and target.is_inside_tree():
        cast_on(target, 1.8, follow_target)
    else:
        _launch(false, Vector3.ZERO, null)


## Casts from this node toward a world position, or centers an area effect there.
func cast_to(world_point: Vector3) -> void:
    _launch(true, world_point, null)


## Casts at a node. If it disappears mid-cast, its last position remains the destination.
func cast_on(node: Node3D, _target_height := 1.8, keep_following := false) -> void:
    if is_instance_valid(node) and node.is_inside_tree():
        _launch(true, node.global_position, node if keep_following else null)


## Casts at `point`, facing `dir` if given.
func cast_at(point: Vector3, dir := Vector3.ZERO) -> void:
    follow = null
    _place(point, dir)
    _launch(false, Vector3.ZERO, null)


func stop() -> void:
    var was_open := _open
    _open = false
    if _fly_tween != null:
        _fly_tween.kill()
    super()
    if was_open:
        for c in _parts:
            c.end()


## True for an ongoing effect waiting for stop().
func is_held() -> bool:
    return active and duration < 0.0 and not _open and _sustained()


# ---- what a kind of spell changes

func _prepare_cast() -> void:
    pass


func _target_step(_delta: float) -> void:
    if time < float(get_meta("locks_at", INF)):  # metadata: stop following from that moment
        _spell.global_position = _destination


func _cast_step() -> void:
    pass


# ---- plumbing

func _launch(aimed: bool, point: Vector3, tracked: Node3D) -> void:
    _targeted = aimed
    _destination = point
    _tracking = tracked
    _open = false
    time = 0.0
    _untweak()
    _spell.top_level = false
    _spell.transform = Transform3D.IDENTITY
    _prepare_cast()
    super.play()
    if _open:
        _unfly()
        for c in _parts:
            c.hold_open()
    if _targeted:
        _target_step(0.0)
    _cast_step()


# Turns the shapes toward the destination, leaving the root alone. Returns the distance.
func _aim_spell() -> float:
    var offset := to_local(_destination)
    if offset.length_squared() > 0.000001:
        var up := Vector3.RIGHT if absf(offset.normalized().y) > 0.99 else Vector3.UP
        _spell.basis = Basis.looking_at(offset, up)
    return offset.length()


# A per-node shader value that is not stored on the node, so saving the scene never writes it.
func _shader_value(g: GeometryInstance3D, uniform: StringName, value: Variant) -> void:
    RenderingServer.instance_geometry_set_shader_parameter(g.get_instance(), uniform, value)


# Changes a property for this cast only: the next cast and saving the scene put it back.
func _tweak(object: Object, property: String, value: Variant) -> void:
    var key := [object, property]
    if not _undo.has(key):
        _undo[key] = object.get(property)
    object.set(property, value)


func _untweak() -> void:
    for key: Array in _undo:
        if is_instance_valid(key[0]):
            key[0].set(key[1], _undo[key])
    _undo.clear()


# An aimed flight is over: the parts let go and the usual ending follows.
func _arrive() -> void:
    _open = false
    for c in _parts:
        c.end()
    _stop_streams(_id)


func _stop_streams(id: int) -> void:
    if not _open:
        super(id)


func _done(id: int) -> void:
    if not _open:
        super(id)


func _arm_impact(id: int, k: float) -> void:
    if _open:
        return  # the flight says when it hits
    if float(get_meta("impact_at", 0.0)) > 0.0 and _light != null:  # the flash waits for the impact
        if _light_tween:
            _light_tween.kill()
        _light.light_energy = 0.0
        _light.visible = false
    super(id, k)


func _impact(id: int) -> void:
    if id == _id and float(get_meta("impact_at", 0.0)) > 0.0:
        _pulse(light_energy * light_scale * intensity)
    super(id)


func _pulse(energy: float, hold := false) -> void:
    if detail > 0:
        super(energy, hold)


func _skipped(c: Node) -> bool:
    if detail == 0 and c.has_meta("magic_lux"):
        c.set("visible", false)
        return true
    return super(c)


func _sync_process() -> void:
    set_process(active or (_armed and mode == "repeat"))


func _apply_amount() -> void:
    super()
    for p in _now + _bursts + _streams:
        if (p as GPUParticles3D).amount > 3:
            (p as GPUParticles3D).amount_ratio *= SHARE[detail]


func _apply_speed() -> void:
    super()
    for c in _parts:
        c.time_scale = speed


func _apply_detail() -> void:
    for g: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
        _shader_value(g, "detail", detail)
        if g is MultiMeshInstance3D and g.has_meta("thin"):
            var mm := (g as MultiMeshInstance3D).multimesh
            mm.visible_instance_count = maxi(roundi(mm.instance_count * CRYSTALS[detail]), 1)
    if detail == 0 and _light != null:
        _light.visible = false
    _apply_amount()
    _apply_meshes(detail)


# Low and Medium swap in lighter meshes (`<name>_low.res`, `<name>_med.res`); High puts the full ones back.
func _apply_meshes(level: int) -> void:
    for g: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
        if g is MeshInstance3D:
            (g as MeshInstance3D).mesh = _lod((g as MeshInstance3D).mesh, level)
        elif g is MultiMeshInstance3D:
            var mm := (g as MultiMeshInstance3D).multimesh
            mm.mesh = _lod(mm.mesh, level)
        elif g is GPUParticles3D:
            (g as GPUParticles3D).draw_pass_1 = _lod((g as GPUParticles3D).draw_pass_1, level)


func _lod(mesh: Mesh, level: int) -> Mesh:
    if mesh is CylinderMesh or mesh is SphereMesh:  # built in the scene: fewer segments
        var full: Mesh = mesh.get_meta("full", mesh)
        if level >= 2:
            return full
        var light := full.duplicate() as Mesh
        light.set("radial_segments", maxi(roundi(full.get("radial_segments") * [0.3, 0.6][level]), 6))
        light.set("rings", maxi(roundi(full.get("rings") * [0.3, 0.6][level]), 2))
        light.set_meta("full", full)
        return light
    if mesh == null or not mesh.resource_path.ends_with(".res"):
        return mesh
    var base := mesh.resource_path.trim_suffix(".res").trim_suffix("_low").trim_suffix("_med")
    var path: String = base + ["_low", "_med", "", ""][level] + ".res"
    return load(path) if ResourceLoader.exists(path) else mesh


func _notification(what: int) -> void:
    if _preview == null:
        return
    if what == NOTIFICATION_EDITOR_PRE_SAVE:
        set_process(false)  # saving runs frames: a running cast would aim itself again (the replay after saving turns it on)
        _untweak()
        _spell.top_level = false
        _spell.transform = Transform3D.IDENTITY
        _apply_meshes(2)  # never save the light ones
        for g: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
            if g is MultiMeshInstance3D:
                (g as MultiMeshInstance3D).multimesh.visible_instance_count = -1
    elif what == NOTIFICATION_EDITOR_POST_SAVE:
        _apply_detail()
