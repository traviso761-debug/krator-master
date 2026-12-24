@tool
class_name QZWeaponWrap
extends RefCounted
## The shapes that wrap the part of a weapon a QZWeaponZone marks: a cylinder around a straight blade (the light, the streaks and the fire are drawn on it by
## the shader) and crystals that stand out of it. They are made in the unit space of the zone's box (the box is -0.5 .. 0.5 on every side) and sized in
## meters, so they hug the blade by the same distance whatever its width. `axis` is the box's long side, `way` says which end is the tip.

static var _cache := {}


## The mesh for one wrap layer: the metadata of its template node says which kind and how far from the blade (meters). `size` = the box in meters.
static func mesh(t: Node, axis: int, way: float, size: Vector3) -> ArrayMesh:
    var kind := String(t.get_meta("wrap"))
    var margin := float(t.get_meta("margin", 0.025))
    var taper := float(t.get_meta("taper", 1.0))
    var count := int(t.get_meta("count", 18))
    var reach := float(t.get_meta("reach", 0.05))
    var rise := float(t.get_meta("rise", 0.1))
    var key := "%s|%d|%d|%.3f|%.3f|%.3f|%.2f|%d|%.3f|%.3f" % [kind, axis, int(way), size.x, size.y, size.z, taper, count, reach, rise]
    key += "|%.3f" % margin
    if _cache.has(key):
        return _cache[key]
    var b := _Builder.new(axis, way, size)
    if kind == "shards":
        _shards(b, margin, count, reach, rise)
    else:
        _cylinder(b, margin, taper)
    var m := b.commit()
    _cache[key] = m
    return m


# 1 along the blade, shrinking to a point (taper 1) or a small ring (less) over the last quarter.
static func _profile(u: float, taper: float) -> float:
    return (0.9 + 0.1 * smoothstep(0.0, 0.12, u)) * (1.0 - taper * pow(smoothstep(0.76, 1.0, u), 0.7))


static func _cylinder(b: _Builder, margin: float, taper: float) -> void:
    var rings := 32
    var segs := 24
    var ra := 0.5 * b.sa + margin  # meters from the blade's middle: half the box plus the margin
    var rb := 0.5 * b.sb + margin
    for i in rings + 1:
        var u := float(i) / rings
        var k := _profile(u, taper)
        var slope := (_profile(minf(u + 0.01, 1.0), taper) - _profile(maxf(u - 0.01, 0.0), taper)) / (0.02 * b.sl)  # meters of radius per meter along
        for j in segs + 1:
            var t := TAU * j / segs
            var pos := b.at_m(u, cos(t) * ra * k, sin(t) * rb * k)
            var n := Vector3(-slope * (ra + rb) * 0.5, cos(t) / ra, sin(t) / rb)  # along, a, b: the normal in meters
            b.vert(pos, b.normal_m(n), Vector2(float(j) / segs, u), u)
    for i in rings:
        for j in segs:
            var a := i * (segs + 1) + j
            b.tri(a, a + 1, a + segs + 1)
            b.tri(a + 1, a + segs + 2, a + segs + 1)


static func _shards(b: _Builder, margin: float, count: int, reach: float, rise: float) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 7
    var ra := 0.5 * b.sa + margin * 0.4
    var rb := 0.5 * b.sb + margin * 0.4
    for i in count:
        var th := i * 2.399963 + rng.randf() * 0.6
        var u0 := lerpf(0.04, 0.7, pow(rng.randf(), 1.1))
        var k := _profile(u0, 1.0)
        var blade_len := rise * rng.randf_range(0.6, 1.2) * (1.0 - 0.4 * u0)
        var out := reach * rng.randf_range(0.6, 1.2)
        var wt := rise * rng.randf_range(0.07, 0.12)
        var base := b.at_m(u0, cos(th) * ra * k, sin(th) * rb * k)
        var tip := b.at_m(u0 + blade_len / b.sl, cos(th) * (ra * k + out), sin(th) * (rb * k + out))
        var tang := b.off_m(0.0, -sin(th) * wt, cos(th) * wt)
        var along := b.off_m(rise * 0.12, 0.0, 0.0)
        var c: Array[Vector3] = [base + tang, base + along, base - tang, base - along]
        for q in 4:
            var p0 := c[q]
            var p1 := c[(q + 1) % 4]
            var n := ((p1 - p0) * b.size).cross((tip - p0) * b.size).normalized()  # the face's normal in meters
            var first := b.count()
            b.vert(p0, (n * b.size).normalized(), Vector2(0, 0), u0)
            b.vert(p1, (n * b.size).normalized(), Vector2(1, 0), u0)
            b.vert(tip, (n * b.size).normalized(), Vector2(0.5, 1), u0)
            b.tri(first, first + 1, first + 2)


# Collects the arrays of one mesh. The vertex color carries the long axis (r, g, b = 1 on it, so the shader can find the length in meters) and
# where along the blade the vertex is (a).
class _Builder:
    var axis: int
    var way: float
    var size: Vector3  # the box in meters, by local axis
    var sl: float  # along the blade
    var sa: float  # across it
    var sb: float
    var pos := PackedVector3Array()
    var nrm := PackedVector3Array()
    var col := PackedColorArray()
    var uv := PackedVector2Array()
    var idx := PackedInt32Array()

    func _init(a: int, w: float, s: Vector3) -> void:
        axis = a
        way = w
        size = s
        sl = maxf(s[a], 0.001)
        sa = maxf(s[(a + 1) % 3], 0.001)
        sb = maxf(s[(a + 2) % 3], 0.001)

    ## A point `u` along the blade (0 hilt, 1 tip) and (am, bm) meters across it, as a position in the box's unit space.
    func at_m(u: float, am: float, bm: float) -> Vector3:
        var v := Vector3.ZERO
        v[axis] = way * (u - 0.5)
        v[(axis + 1) % 3] = am / sa
        v[(axis + 2) % 3] = bm / sb
        return v

    ## An offset of `along` meters toward the tip and (am, bm) meters across, in unit space.
    func off_m(along: float, am: float, bm: float) -> Vector3:
        var v := Vector3.ZERO
        v[axis] = way * along / sl
        v[(axis + 1) % 3] = am / sa
        v[(axis + 2) % 3] = bm / sb
        return v

    ## A normal given in meters (along, a, b) as the unit-space normal Godot turns back into it.
    func normal_m(n: Vector3) -> Vector3:
        var v := Vector3.ZERO
        v[axis] = way * n.x
        v[(axis + 1) % 3] = n.y
        v[(axis + 2) % 3] = n.z
        return (v * size).normalized()

    func vert(p: Vector3, n: Vector3, t: Vector2, u: float) -> void:
        pos.append(p)
        nrm.append(n)
        uv.append(t)
        col.append(Color(float(axis == 0), float(axis == 1), float(axis == 2), u))

    func count() -> int:
        return pos.size()

    func tri(a: int, b: int, c: int) -> void:
        idx.append_array(PackedInt32Array([a, b, c]))

    func commit() -> ArrayMesh:
        var arrays := []
        arrays.resize(Mesh.ARRAY_MAX)
        arrays[Mesh.ARRAY_VERTEX] = pos
        arrays[Mesh.ARRAY_NORMAL] = nrm
        arrays[Mesh.ARRAY_COLOR] = col
        arrays[Mesh.ARRAY_TEX_UV] = uv
        arrays[Mesh.ARRAY_INDEX] = idx
        var m := ArrayMesh.new()
        m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
        return m
