extends Node3D
## Single-preset preview with controls shared in layout with the muzzle flash showcase.

signal capture_mode_changed(enabled: bool)

@export var presets: Array[PackedScene]
@export var bounds: PackedVector3Array
@export var replay_times: PackedFloat32Array
@export var preview_heights: PackedFloat32Array
@export var highlight_indices: PackedInt32Array
@export var highlight_speeds: PackedFloat32Array
@export var highlight_scales: PackedFloat32Array
@export var start_preset := 0

const ANGLES := [Vector3(0.62, 0.30, 0.76), Vector3(0.78, 0.13, -0.60), Vector3(0.43, 0.84, 0.34)]
const ANGLE_NAMES := ["Stage view", "Low view", "High view"]
const HIGHLIGHT_SPACING := Vector2(7.5, 7.8)
# name, columns, rows, blasts; the last grid shows only the blast picked in the list
const GRIDS := [["12 blasts", 4, 3, 12], ["9 blasts", 3, 3, 9], ["6 blasts", 3, 2, 6], ["4 blasts", 2, 2, 4], ["2 blasts", 2, 1, 2], ["1 blast", 1, 1, 1]]
const HIGHLIGHT_ANGLE := Vector3(0.0, 0.64, 0.77)

@onready var _hud: CanvasLayer = $Hud
@onready var _mount: Node3D = $Effects
@onready var _wall: MeshInstance3D = $PreviewWall
@onready var _camera: Camera3D = $Camera
@onready var _freecam = $FreeCam
@onready var _fps_timer: Timer = $FpsRefresh
@onready var _replay: Timer = $Replay
@onready var _picker: OptionButton = %Preset
@onready var _highlights: MenuButton = %Highlights
@onready var _board = $HighlightBoard
@onready var _fps: Label = %Fps
@onready var _title: Label = %EffectName
@onready var _category: Label = %Category
@onready var _loop: Button = %Loop
@onready var _slow: Button = %Slow
@onready var _angle_button: Button = %Angle
@onready var _grid_picker: OptionButton = %Grid
@onready var _hold_button: Button = %HoldFrame
@onready var _fly_button: Button = %FlyCamera
@onready var _fly_help: Label = %FlyHelp

var _effect: QZExplosionBase
var _selected := 0
var _angle := 0
var _mouse_on_entry := Input.MOUSE_MODE_VISIBLE
var _showing_highlights := false
var _samples: Array[QZExplosionBase] = []
var _sample_speeds: Array[float] = []


func _ready() -> void:
    _mouse_on_entry = Input.mouse_mode
    if presets.is_empty():
        return
    _freecam.cursor_mode = _mouse_on_entry
    var last_group := ""
    for i in presets.size():
        var path := presets[i].resource_path
        var group := path.get_base_dir().get_file()
        if group != last_group:
            _picker.add_separator(group.capitalize())
            last_group = group
        _picker.add_item(path.get_file().trim_suffix("_real.tscn").capitalize(), i)
    var highlight_menu := _highlights.get_popup()
    highlight_menu.add_item("Single preset", 0)
    highlight_menu.add_item("Highlights grid", 1)
    highlight_menu.id_pressed.connect(_set_showcase_view)
    _picker.item_selected.connect(func(i: int) -> void: _select(_picker.get_item_id(i)))
    var preset_menu := _picker.get_popup()
    preset_menu.window_input.connect(_capture_shortcut.bind(preset_menu))
    highlight_menu.window_input.connect(_capture_shortcut.bind(highlight_menu))
    %Previous.pressed.connect(func() -> void: _select(_selected - 1))
    %Next.pressed.connect(func() -> void: _select(_selected + 1))
    %Play.pressed.connect(_play)
    %Capture.pressed.connect(_toggle_capture)
    _fly_button.pressed.connect(_toggle_fly_camera)
    _hold_button.pressed.connect(_toggle_hold)
    _loop.toggled.connect(_set_loop)
    _slow.toggled.connect(_set_slow)
    _angle_button.pressed.connect(_cycle_angle)
    for grid in GRIDS:
        _grid_picker.add_item(grid[0])
    _grid_picker.select(2)
    _grid_picker.item_selected.connect(_set_grid)
    _replay.timeout.connect(_play)
    get_viewport().size_changed.connect(_frame_highlights)
    _fps_timer.timeout.connect(_update_fps)
    _fps_timer.start()
    _update_fps()
    _select(start_preset)


func _input(event: InputEvent) -> void:
    if presets.is_empty():
        return
    _capture_shortcut(event, get_viewport())
    if not event is InputEventKey or not event.pressed or event.echo:
        return
    match event.keycode:
        KEY_F:
            _toggle_fly_camera()
        KEY_ESCAPE:
            if not _freecam.active:
                return
            _toggle_fly_camera()
        KEY_HOME:
            _reset_camera()
        KEY_P:
            if not _showing_highlights:
                return
            _toggle_hold()
        _:
            return
    get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
    if presets.is_empty() or not event is InputEventKey or not event.pressed or event.echo:
        return
    if _showing_highlights and event.keycode != KEY_SPACE and not _single_blast():
        return
    match event.keycode:
        KEY_SPACE:
            _play()
        KEY_LEFT:
            _select(_selected - 1)
        KEY_RIGHT:
            _select(_selected + 1)
        _:
            return
    get_viewport().set_input_as_handled()


func _exit_tree() -> void:
    Input.mouse_mode = _mouse_on_entry


func _capture_shortcut(event: InputEvent, viewport: Viewport) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
        viewport.set_input_as_handled()
        _toggle_capture()


func _toggle_capture() -> void:
    var capturing := _hud.visible
    if capturing:
        _picker.get_popup().hide()
        _highlights.get_popup().hide()
        _freecam.cursor_mode = Input.MOUSE_MODE_HIDDEN
        _fps_timer.stop()
    else:
        _freecam.cursor_mode = _mouse_on_entry
        _update_fps()
        _fps_timer.start()
    _hud.visible = not capturing
    capture_mode_changed.emit(capturing)


func _update_fps() -> void:
    _fps.text = "%d FPS" % roundi(Engine.get_frames_per_second())


func _select(index: int) -> void:
    _replay.stop()
    _selected = posmod(index, presets.size())
    if _showing_highlights:
        _picker.select(_picker.get_item_index(_selected))
        _build_highlights()
        return
    if is_instance_valid(_effect):
        _effect.free()
    var preset := presets[_selected]
    _effect = preset.instantiate() as QZExplosionBase
    _configure_effect(_effect, 0.62)
    _effect.position.y = preview_heights[_selected]
    _wall.visible = preset.resource_path.get_file() == "wall_blast_real.tscn"
    if _wall.visible:
        _effect.position.z = 0.026
        _effect.rotation.x = PI / 2.0
    _mount.add_child(_effect)
    var item := _picker.get_item_index(_selected)
    _picker.select(item)
    _title.text = _picker.get_item_text(item)
    _category.text = preset.resource_path.get_base_dir().get_file().capitalize()
    _frame_effect()
    if _loop.button_pressed:
        _replay.start(0.35)


func _play() -> void:
    var replay_time := replay_times[_selected]
    if _showing_highlights:
        _board.release_frame()
        _hold_button.text = "Hold frame [P]"
        for effect in _samples:
            effect.restart()
        replay_time = 6.0
    elif is_instance_valid(_effect):
        _effect.restart()
    if _loop.button_pressed:
        _replay.start(replay_time / _speed() + 0.80)


func _set_loop(on: bool) -> void:
    if on:
        _play()
    else:
        _replay.stop()


func _set_slow(_on: bool) -> void:
    if _showing_highlights:
        for i in _samples.size():
            _samples[i].speed = _speed() * _sample_speeds[i]
    else:
        _effect.speed = _speed()
    _play()


func _cycle_angle() -> void:
    _angle = (_angle + 1) % ANGLES.size()
    _angle_button.text = ANGLE_NAMES[_angle]
    _reset_camera()


func _set_fly_camera(enabled: bool) -> void:
    if enabled:
        _camera.projection = Camera3D.PROJECTION_PERSPECTIVE
        _freecam.start()
    else:
        _freecam.stop()
    _fly_button.set_pressed_no_signal(_freecam.active)
    _fly_help.visible = _freecam.active


func _toggle_fly_camera() -> void:
    if _freecam.active:
        _set_fly_camera(false)
        _reset_camera()
    else:
        if _board.holding:
            _play()
        _set_fly_camera(true)


func _reset_camera() -> void:
    var resume_flight: bool = _freecam.active
    if resume_flight:
        _freecam.stop()
    if _showing_highlights:
        _frame_highlights()
    else:
        _camera.projection = Camera3D.PROJECTION_PERSPECTIVE
        _frame_effect()
    if resume_flight:
        _set_fly_camera(true)


func _frame_effect() -> void:
    if _freecam.active:
        return
    var extent := bounds[_selected]
    var focus := Vector3(0.0, extent.y * 0.30 + preview_heights[_selected] * 0.65, 0.0)
    var distance := maxf(maxf(extent.x, extent.z) * 0.71, extent.y * 1.02)
    var direction: Vector3 = ANGLES[_angle]
    if _wall.visible:
        direction.z = absf(direction.z)
    _camera.position = focus + direction.normalized() * distance
    _camera.look_at(focus)


func _speed() -> float:
    return 0.25 if _slow.button_pressed else 1.0


func _configure_effect(effect: QZExplosionBase, light_factor: float) -> void:
    effect.autoplay = false
    effect.speed = _speed()
    effect.light_scale = light_factor


func _set_showcase_view(view: int) -> void:
    var highlight_view := view == 1
    if _showing_highlights == highlight_view:
        return
    _set_fly_camera(false)
    _showing_highlights = highlight_view
    _highlights.text = "Highlights ▾" if highlight_view else "Showcase ▾"
    _hold_button.text = "Hold frame [P]"
    _hold_button.visible = highlight_view
    _grid_picker.visible = highlight_view
    _angle_button.visible = not highlight_view
    _update_pickers()
    if not highlight_view:
        _replay.stop()
        _samples.clear()
        _board.clear()
        _camera.projection = Camera3D.PROJECTION_PERSPECTIVE
        _select(_selected)
        return

    _effect.free()
    _wall.hide()
    _build_highlights()


func _single_blast() -> bool:
    var grid: Array = GRIDS[_grid_picker.selected]
    return grid[3] == 1


func _update_pickers() -> void:
    for control in [_picker, %Previous, %Next]:
        control.visible = not _showing_highlights or _single_blast()


func _set_grid(_item: int) -> void:
    _update_pickers()
    _build_highlights()


func _build_highlights() -> void:
    _replay.stop()
    _samples.clear()
    _sample_speeds.clear()
    _board.clear()
    var grid: Array = GRIDS[_grid_picker.selected]
    _board.columns = grid[1]
    _board.rows = grid[2]
    var count: int = grid[3]
    var single := count == 1
    _title.text = _picker.get_item_text(_picker.get_item_index(_selected)) if single else "Highlights"
    _category.text = "1 effect" if single else "%d effects" % count
    for i in count:
        var index := _selected if single else highlight_indices[i]
        var speed := 1.0 if single else highlight_speeds[i]
        var effect := presets[index].instantiate() as QZExplosionBase
        var extent := bounds[index]
        var scale_factor := minf(8.3 / maxf(extent.x, extent.z), 5.9 / extent.y) * (1.0 if single else highlight_scales[i])
        _configure_effect(effect, 0.36)
        effect.speed = _speed() * speed
        effect.position = _board.slot_position(i, HIGHLIGHT_SPACING)
        effect.position.y = preview_heights[index] * scale_factor
        effect.scale = Vector3.ONE * scale_factor
        _board.add_child(effect)
        _samples.append(effect)
        _sample_speeds.append(speed)
    _frame_highlights()
    _play()


func _frame_highlights() -> void:
    if _showing_highlights and not _freecam.active:
        _board.frame(_camera, HIGHLIGHT_SPACING, 2.35, 7.6, HIGHLIGHT_ANGLE)


func _toggle_hold() -> void:
    if _board.holding:
        _play()
        return
    _replay.stop()
    _set_fly_camera(false)
    if _hud.visible:
        _toggle_capture()
    _board.hold_frame(get_viewport())
    _hold_button.text = "Release frame [P]"
