class_name QZFireAim
extends RefCounted
## Helpers for the fire controllers.


## Yaw (around Y) that turns the horizontal direction of `forward` onto that of `dir`.
static func yaw_between(forward: Vector3, dir: Vector3) -> float:
    var a := atan2(dir.x, dir.z)
    var b := atan2(forward.x, forward.z)
    return a - b


## Basis that turns `forward` onto `dir` the short way (full 3D).
static func aim_basis(forward: Vector3, dir: Vector3) -> Basis:
    var f := forward.normalized()
    var d := dir.normalized()
    if f.dot(d) < -0.9999:
        return Basis(Vector3.UP, PI)
    return Basis(Quaternion(f, d))
