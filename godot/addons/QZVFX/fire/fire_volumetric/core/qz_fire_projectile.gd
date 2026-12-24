@tool
class_name QZFireVolumetricProjectile
extends QZFireVolumetric
## A fireball or comet that travels.

signal hit(point: Vector3)

@export_group("Projectile")
## The editor button flies the projectile this far along its forward axis, then the preview restarts.
@export var test_distance := 6.0
## Flies the projectile forward for Test Distance meters, then restarts the preview.
@export_tool_button("Test launch", "Play") var _btn_launch := _test_launch

var _target := Vector3.ZERO
var _target_node: Node3D
var _speed := 0.0
var _flying := false


func launch(from: Vector3, to: Vector3, speed := 12.0) -> void:
    _target_node = null
    _start(from, to, speed)


func launch_at(from: Vector3, node: Node3D, speed := 12.0) -> void:
    _target_node = node
    _start(from, node.global_position, speed)


func _start(from: Vector3, to: Vector3, speed: float) -> void:
    follow = null
    global_position = from
    if (to - from).length_squared() > 0.0001:  # face the way it flies, so that the tail trails behind
        global_basis = QZFireAim.aim_basis(Vector3.FORWARD, to - from) * Basis.from_scale(global_basis.get_scale())
    _target = to
    _speed = maxf(speed, 0.1)
    _flying = true
    play()


func _process(delta: float) -> void:
    super._process(delta)
    if not _flying:
        return
    if _target_node != null and is_instance_valid(_target_node):
        _target = _target_node.global_position
    var to := _target - global_position
    var step := _speed * delta
    if to.length() <= step:
        global_position = _target
        _flying = false
        hit.emit(_target)
        stop()
    else:
        global_position += to.normalized() * step


func _test_launch() -> void:
    launch(global_position, global_position - global_basis.z.normalized() * test_distance, 8.0)
