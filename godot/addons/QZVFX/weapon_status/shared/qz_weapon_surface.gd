@tool
class_name QZWeaponSurface
extends RefCounted
## The surface of a weapon, for the effects.
## shortcut: blend shapes are not followed.

const POOL := 480

static var _baked := {}
static var _arrays := {}

## Entries [mesh index, vertex index], spread evenly over the weapon's area.
var pool: Array[Vector2i] = []
## World position of every pool entry in the rest pose, at the time the surface was built.
var rest := PackedVector3Array()

var _meshes: Array = []


static func bake(mesh: Mesh, smooth: bool) -> ArrayMesh:
    var key := [mesh, smooth]
    if _baked.has(key):
        return _baked[key]
    var out := ArrayMesh.new()
    for s in mesh.get_surface_count():
        var a := mesh.surface_get_arrays(s)
        var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
        if v.is_empty():
            continue
        var n := PackedVector3Array()
        if a[Mesh.ARRAY_NORMAL] != null:
            n = a[Mesh.ARRAY_NORMAL]
        if n.size() != v.size():
            n.resize(v.size())
            n.fill(Vector3.UP)
        var c0 := PackedFloat32Array()
        var c1 := PackedFloat32Array()
        c0.resize(v.size() * 3)
        c1.resize(v.size() * 3)
        for i in v.size():
            for k in 3:
                c0[i * 3 + k] = v[i][k]
                c1[i * 3 + k] = n[i][k]
        a[Mesh.ARRAY_CUSTOM0] = c0
        a[Mesh.ARRAY_CUSTOM1] = c1
        a[Mesh.ARRAY_CUSTOM2] = null
        a[Mesh.ARRAY_CUSTOM3] = null
        if smooth:  # one normal per position, so a shell does not split open along hard edges
            var sum := {}
            for i in v.size():
                var p := v[i].snappedf(0.0001)
                sum[p] = sum.get(p, Vector3.ZERO) + n[i]
            var sn := n.duplicate()
            for i in v.size():
                var t: Vector3 = sum[v[i].snappedf(0.0001)]
                if t.length_squared() > 0.000001:
                    sn[i] = t.normalized()
            a[Mesh.ARRAY_NORMAL] = sn
        var flags: int = (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
        if a[Mesh.ARRAY_WEIGHTS] != null and (a[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).size() == v.size() * 8:
            flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
        # the same levels of detail as the original, or the original would poke through the effect at a distance
        var lods := {}
        for l in RenderingServer.mesh_get_surface(mesh.get_rid(), s).get("lods", []):
            var bytes: PackedByteArray = l["index_data"]
            var idx := PackedInt32Array()
            if v.size() <= 0x10000:
                for i in bytes.size() / 2:
                    idx.append(bytes.decode_u16(i * 2))
            else:
                idx = bytes.to_int32_array()
            lods[l["edge_length"]] = idx
        out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, flags)
    _baked[key] = out
    return out


# A mesh's surfaces joined, with running triangle areas for random points.
static func _data(mesh: Mesh) -> Dictionary:
    if _arrays.has(mesh):
        return _arrays[mesh]
    var v := PackedVector3Array()
    var n := PackedVector3Array()
    var bones := PackedInt32Array()
    var weights := PackedFloat32Array()
    var area := PackedFloat32Array()
    var verts := PackedInt32Array()
    var tris := PackedInt32Array()
    var total := 0.0
    var k := 0
    for s in mesh.get_surface_count():
        var a := mesh.surface_get_arrays(s)
        var sv: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
        if sv.is_empty() or a[Mesh.ARRAY_NORMAL] == null:
            continue
        var first := v.size()
        v.append_array(sv)
        n.append_array(a[Mesh.ARRAY_NORMAL])
        if a[Mesh.ARRAY_WEIGHTS] != null:
            k = (a[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).size() / sv.size()
            bones.append_array(a[Mesh.ARRAY_BONES])
            weights.append_array(a[Mesh.ARRAY_WEIGHTS])
        var idx := PackedInt32Array()
        if a[Mesh.ARRAY_INDEX] != null:
            idx = a[Mesh.ARRAY_INDEX]
        var count := idx.size() if not idx.is_empty() else sv.size()
        for t in range(0, count - 2, 3):
            var i0 := idx[t] if not idx.is_empty() else t
            var i1 := idx[t + 1] if not idx.is_empty() else t + 1
            var i2 := idx[t + 2] if not idx.is_empty() else t + 2
            var size := (sv[i1] - sv[i0]).cross(sv[i2] - sv[i0]).length()
            if size <= 0.0:
                continue
            total += size
            area.append(total)
            verts.append(first + [i0, i1, i2][t / 3 % 3])
            tris.append_array(PackedInt32Array([first + i0, first + i1, first + i2]))
    var out := {"v": v, "n": n, "b": bones, "w": weights, "k": k if weights.size() == v.size() * k else 0, "area": area, "verts": verts, "tris": tris}
    _arrays[mesh] = out
    return out


## Random points on the surface of `mi`'s mesh that `keep` (optional, called with the mesh instance and a point in mesh space) accepts: [positions, normals], mesh space.
static func sample(mi: MeshInstance3D, count: int, keep := Callable()) -> Array:
    var pos := PackedVector3Array()
    var nor := PackedVector3Array()
    var d := _data(mi.mesh)
    var area: PackedFloat32Array = d["area"]
    if area.is_empty():
        return [pos, nor]
    var v: PackedVector3Array = d["v"]
    var n: PackedVector3Array = d["n"]
    var tris: PackedInt32Array = d["tris"]
    var tries := 0
    while pos.size() < count and tries < count * 40:
        tries += 1
        var j := mini(area.bsearch(randf() * area[-1]), area.size() - 1)
        var a := randf()
        var b := randf()
        if a + b > 1.0:
            a = 1.0 - a
            b = 1.0 - b
        var i0 := tris[j * 3]
        var i1 := tris[j * 3 + 1]
        var i2 := tris[j * 3 + 2]
        var at := v[i0] + (v[i1] - v[i0]) * a + (v[i2] - v[i0]) * b
        if keep.is_valid() and not keep.call(mi, at):
            continue
        pos.append(at)
        nor.append((n[i0] * (1.0 - a - b) + n[i1] * a + n[i2] * b).normalized())
    return [pos, nor]


## `keep` (optional) takes a mesh and one of its vertices (mesh space) and says whether the surface point may be used.
func _init(meshes: Array[MeshInstance3D], keep := Callable()) -> void:
    var upto := PackedFloat32Array()  # running area over the meshes, in world units
    var total := 0.0
    for mi in meshes:
        var d := _data(mi.mesh)
        if d["area"].is_empty():
            continue
        var e := {"mi": mi, "d": d, "k": 0, "skin": null, "sk": null, "cache": {}, "frame": -1, "scale": 0.0}
        var sk := mi.get_node_or_null(mi.skeleton) as Skeleton3D
        if d["k"] > 0 and sk != null:
            e["k"] = d["k"]
            e["sk"] = sk
            e["skin"] = mi.skin if mi.skin != null else sk.create_skin_from_rest_transforms()
        var s := mi.global_basis.get_scale().abs()
        e["scale"] = pow(s.x * s.y * s.z, 2.0 / 3.0)
        total += d["area"][-1] * e["scale"]
        upto.append(total)
        _meshes.append(e)
    if _meshes.is_empty():
        return
    var tries := 0
    while pool.size() < POOL and tries < POOL * (30 if keep.is_valid() else 1):
        var at := ((pool.size() + randf()) / POOL if not keep.is_valid() else randf()) * total
        tries += 1
        var m := mini(upto.bsearch(at), _meshes.size() - 1)
        var d: Dictionary = _meshes[m]["d"]
        var local: float = (at - (upto[m - 1] if m > 0 else 0.0)) / _meshes[m]["scale"]
        var vertex: int = d["verts"][mini(d["area"].bsearch(local), d["verts"].size() - 1)]
        if keep.is_valid() and not keep.call(_meshes[m]["mi"], d["v"][vertex]):
            continue
        pool.append(Vector2i(m, vertex))
    # shuffled, so any slice of the pool is spread over the whole model
    for i in range(pool.size() - 1, 0, -1):
        var r := randi() % (i + 1)
        var t := pool[i]
        pool[i] = pool[r]
        pool[r] = t
    for p in pool:
        var e: Dictionary = _meshes[p.x]
        rest.append((e["mi"] as MeshInstance3D).global_transform * (e["d"]["v"][p.y] as Vector3))


## [world position, world normal] of pool entry `i` in the current pose.
func point(i: int) -> Array:
    var p := pool[i]
    var e: Dictionary = _meshes[p.x]
    var mi: MeshInstance3D = e["mi"]
    if not is_instance_valid(mi):
        return [Vector3.ZERO, Vector3.UP]
    var d: Dictionary = e["d"]
    var v: Vector3 = d["v"][p.y]
    var n: Vector3 = d["n"][p.y]
    var k: int = e["k"]
    if k > 0 and is_instance_valid(e["sk"]):
        var sv := Vector3.ZERO
        var sn := Vector3.ZERO
        var sum := 0.0
        for j in k:
            var w: float = d["w"][p.y * k + j]
            if w <= 0.0:
                continue
            var m := _bone(e, d["b"][p.y * k + j])
            sv += (m * v) * w
            sn += (m.basis * n) * w
            sum += w
        if sum > 0.0:
            v = sv / sum
            n = sn
    var xf := mi.global_transform
    return [xf * v, (xf.basis * n).normalized()]


func _bone(e: Dictionary, bind: int) -> Transform3D:
    var frame := Engine.get_process_frames()
    if e["frame"] != frame:
        e["frame"] = frame
        e["cache"].clear()
    var cache: Dictionary = e["cache"]
    if not cache.has(bind):
        var skin: Skin = e["skin"]
        var sk: Skeleton3D = e["sk"]
        var m := Transform3D.IDENTITY
        if bind < skin.get_bind_count():
            var bone := skin.get_bind_bone(bind)
            if bone < 0:
                bone = sk.find_bone(skin.get_bind_name(bind))
            if bone >= 0:
                m = sk.get_bone_global_pose(bone) * skin.get_bind_pose(bind)
        cache[bind] = m
    return cache[bind]
