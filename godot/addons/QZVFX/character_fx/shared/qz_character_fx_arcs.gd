@tool
class_name QZCharacterFXArcs
extends Node3D
## Electric arcs that crawl over a model: each one hops between a few points on the animated surface, flickers
## for a moment and jumps somewhere else.

## The arc material (character_fx_bolt.gdshader).
@export var material: ShaderMaterial
## Arcs alive at the same time.
@export_range(1, 16) var count := 5
## Width of an arc with its soft halo, in meters.
@export_range(0.01, 0.5, 0.005, "suffix:m") var width := 0.075
## Shortest and longest life of one arc, in seconds.
@export var life := Vector2(0.07, 0.2)
## Length of one hop over the surface, in meters.
@export_range(0.05, 1.0, 0.01, "suffix:m") var step := 0.24
## Hops per arc: more makes longer arcs.
@export_range(1, 8) var hops := 3
## How far an arc wanders off its path, in meters.
@export_range(0.0, 0.3, 0.005, "suffix:m") var jitter := 0.04

const SUB := 5  # points per hop

## Brightness of all arcs together right now (0..1): the effect's light follows it.
var level := 0.0
var time_scale := 1.0
## Share of the arcs that run (the effect's intensity).
var amount_ratio := 1.0
## The copy of `material` that is drawn (the palette recolors it).
var own: ShaderMaterial

var _surface: QZCharacterFXSurface
var _running := false
var _bolts: Array = []


func _ready() -> void:
    set_process(false)


## Starts crackling over `surface`, drawn with `mat`.
func begin(surface: QZCharacterFXSurface, mat: ShaderMaterial) -> void:
    clear()
    if surface == null or surface.pool.is_empty() or mat == null:
        return
    _surface = surface
    own = mat
    for i in count:
        var mi := MeshInstance3D.new()
        mi.mesh = ImmediateMesh.new()
        mi.material_override = own
        mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        mi.extra_cull_margin = 0.5
        mi.set_meta("qz_shell", true)
        add_child(mi, false, Node.INTERNAL_MODE_BACK)
        mi.top_level = true
        mi.global_transform = Transform3D.IDENTITY
        _bolts.append({"mi": mi, "t": randf() * life.y, "dur": 0.0, "chain": [], "jit": [], "shake": 0.0})
    _running = true
    set_process(true)


## No new arcs: the ones that are alive finish.
func end() -> void:
    _running = false


## Removes everything at once.
func clear() -> void:
    _running = false
    level = 0.0
    set_process(false)
    for b in _bolts:
        if is_instance_valid(b["mi"]):
            b["mi"].visible = false
            b["mi"].queue_free()
    _bolts.clear()
    _surface = null


func _process(delta: float) -> void:
    delta *= time_scale
    var sum := 0.0
    var alive := false
    var on := ceili(_bolts.size() * clampf(amount_ratio, 0.0, 1.0))
    for i in _bolts.size():
        var b: Dictionary = _bolts[i]
        var mi: MeshInstance3D = b["mi"]
        b["t"] -= delta
        if b["t"] <= 0.0:
            if _running and i < on:
                _strike(b)
            else:
                b["chain"] = []
                mi.visible = false
        if b["chain"].is_empty():
            alive = alive or _running
            continue
        alive = true
        b["shake"] -= delta
        if b["shake"] <= 0.0:  # new kinks 30 times a second: it crackles
            b["shake"] = 1.0 / 30.0
            _kinks(b)
        var k := clampf(b["t"] / b["dur"], 0.0, 1.0)
        var f := (0.35 + 0.65 * k) * (1.0 if randf() > 0.15 else 0.35)
        sum += f
        mi.set_instance_shader_parameter("flash", f)
        _draw(b)
    level = clampf(sum / maxf(_bolts.size() * 0.6, 1.0), 0.0, 1.0)
    if not alive and not _running:
        clear()


# A new path: start anywhere, then hop to surface points about `step` away.
func _strike(b: Dictionary) -> void:
    var n := _surface.pool.size()
    var chain := [randi() % n]
    for h in hops:
        var from := _surface.rest[chain[-1]]
        var best := -1
        var best_d := INF
        for t in 28:
            var c := randi() % n
            if chain.has(c):
                continue
            var d := absf(_surface.rest[c].distance_to(from) - step)
            if d < best_d:
                best_d = d
                best = c
        if best < 0 or best_d > step:
            break
        chain.append(best)
    if chain.size() < 2:
        chain = []
    b["chain"] = chain
    b["dur"] = randf_range(life.x, life.y)
    b["t"] = b["dur"]
    b["shake"] = 0.0
    (b["mi"] as MeshInstance3D).visible = not chain.is_empty()


func _kinks(b: Dictionary) -> void:
    var jit := []
    for i in (b["chain"].size() - 1) * SUB + 1:
        jit.append(Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * jitter * (0.35 if i % SUB == 0 else 1.0))
    jit.append(Vector3(randf_range(-1, 1), randf_range(-0.4, 1), randf_range(-1, 1)) * step * 0.8)  # where the fork ends
    b["jit"] = jit


func _draw(b: Dictionary) -> void:
    var chain: Array = b["chain"]
    var jit: Array = b["jit"]
    var anchors := []
    for c in chain:
        anchors.append(_surface.point(c))
    var pts := PackedVector3Array()
    for h in chain.size() - 1:
        var a: Array = anchors[h]
        var z: Array = anchors[h + 1]
        for s in SUB:
            var t := float(s) / SUB
            var lift: Vector3 = (a[1] as Vector3).lerp(z[1], t) * (0.025 + 0.07 * sin(t * PI))
            pts.append((a[0] as Vector3).lerp(z[0], t) + lift + jit[h * SUB + s])
    pts.append((anchors[-1][0] as Vector3) + (anchors[-1][1] as Vector3) * 0.025)
    var im := (b["mi"] as MeshInstance3D).mesh as ImmediateMesh
    im.clear_surfaces()
    _ribbon(im, pts, width)
    var mid := pts.size() / 2
    var tip: Vector3 = pts[mid] + (anchors[0][1] as Vector3) * step * 0.4 + jit[-1]
    _ribbon(im, PackedVector3Array([pts[mid], pts[mid].lerp(tip, 0.35) + jit[1], pts[mid].lerp(tip, 0.7) + jit[2], tip]), width * 0.55)


func _ribbon(im: ImmediateMesh, pts: PackedVector3Array, w: float) -> void:
    im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
    var last := pts.size() - 1
    for i in pts.size():
        var dir := pts[mini(i + 1, last)] - pts[maxi(i - 1, 0)]
        for side in 2:
            im.surface_set_normal(dir.normalized() if dir.length_squared() > 0.0000001 else Vector3.UP)
            im.surface_set_uv(Vector2(float(i) / last, side))
            im.surface_set_uv2(Vector2(w, 0.0))
            im.surface_add_vertex(pts[i])
    im.surface_end()
