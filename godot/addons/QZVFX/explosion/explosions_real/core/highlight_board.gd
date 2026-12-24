extends Node3D
## Arranges effects in two rows and captures stills for thumbnails.

const VIEW_DIRECTION := Vector3(0.0, 0.74, 0.67)

@export_range(1, 12, 1, "or_greater") var columns := 3
@export_range(1, 12, 1, "or_greater") var rows := 2

var _still: CanvasLayer
var _capture_generation := 0
var holding := false


func slot_position(index: int, spacing: Vector2) -> Vector3:
    var column := index % columns
    var row := floori(float(index) / columns)
    return Vector3((column - (columns - 1) * 0.5) * spacing.x, 0.0, (row - (rows - 1) * 0.5) * spacing.y)


func frame(camera: Camera3D, spacing: Vector2, focus_height: float, effect_height: float,
        direction: Vector3 = VIEW_DIRECTION) -> void:
    var viewport_size := camera.get_viewport().get_visible_rect().size
    var aspect := viewport_size.x / maxf(viewport_size.y, 1.0)
    var width := spacing.x * columns
    var height := spacing.y * (rows - 1) * direction.y + effect_height * direction.z
    var focus := Vector3(0.0, focus_height, 0.0)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = maxf(width / maxf(aspect, 0.1), height) * 1.04
    camera.position = focus + direction.normalized() * maxf(width, 12.0)
    camera.look_at(focus)


func hold_frame(viewport: Viewport) -> void:
    if DisplayServer.get_name() == "headless":
        return
    holding = true
    _capture_generation += 1
    var generation := _capture_generation
    await RenderingServer.frame_post_draw
    if generation != _capture_generation or not is_inside_tree():
        return
    var frame_image := viewport.get_texture().get_image()
    if frame_image == null or frame_image.is_empty():
        holding = false
        return
    _still = CanvasLayer.new()
    _still.layer = 0
    add_child(_still)
    var still_image := TextureRect.new()
    still_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
    still_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    still_image.texture = ImageTexture.create_from_image(frame_image)
    _still.add_child(still_image)
    still_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func release_frame() -> void:
    _capture_generation += 1
    holding = false
    if is_instance_valid(_still):
        _still.free()
        _still = null


func clear() -> void:
    release_frame()
    for sample in get_children():
        sample.free()
