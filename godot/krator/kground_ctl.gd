## THE GROUND'S CONTROL MAP (2026-12-17): es_ground.gdshader's slow fields (es_ground_fields.gdshaderinc: the macro field,
## the desert's, the puna's, the meadow's, the snow's, the verdure's, the relief's three octaves) baked round the eye into one
## RGBA16F texture at a 1 m texel, which the ground reads inside its box in place of working the value noise out per pixel.
## The values are the fields' own at each texel's centre, so the look is the same (filtered between texels); outside the box,
## and while a new box is baked, the ground works them out as before.
##   var ctl := KGroundCtl.new(); ctl.mat = region.mat_ground; parent.add_child(ctl)   # (xa_region_ground.gd does it)
## Baked again when the eye is REBAKE_M from the box's middle, or the ground's noise_off moves (a rebase): the material reads
## the map off (ctl_on 0) from the frame the bake is asked for until the frame after it is drawn. --no-ground-ctl leaves it off;
## the perf gate's "ground_ctl" key turns it off and on (tests/xanadu_open_perf.gd). Not under the Compatibility renderer, and
## not headless (no frames are drawn there).
## The idea is Terrain3D's control map (MIT, (c) 2023-2026 Cory Petkovsek, Roope Palmroos and contributors;
## THIRD_PARTY_NOTICES.md); no code of it is here.
class_name KGroundCtl
extends Node

const BAKE_SHADER := preload("res://esper/es_ground_ctl_bake.gdshader")
const TILES := 7                 # es_ground_fields.gdshaderinc CTL_TILES
const REBAKE_M := 256.0

var mat: ShaderMaterial = null   # the ground's material (its near and far builds copy its parameters)
var tile_px := 1024
var texel := 1.0
var enabled := true
var bakes := 0

var _vp: SubViewport = null
var _bake_mat: ShaderMaterial = null
var _centre := Vector2(INF, INF)
var _noise_off: Variant = null
var _pending := -1               # the frame the asked bake is drawn in; -1 none
var _box := Vector4.ZERO


static func supported() -> bool:
	return DisplayServer.get_name() != "headless" \
		and str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "forward_plus")) != "gl_compatibility" \
		and not OS.get_cmdline_user_args().has("--no-ground-ctl")


func _ready() -> void:
	process_priority = 900   # after the eye has moved this frame
	_vp = SubViewport.new()
	_vp.name = "GroundCtl"
	_vp.size = Vector2i(tile_px * TILES, tile_px)
	_vp.use_hdr_2d = true
	_vp.transparent_bg = true
	_vp.disable_3d = true
	_vp.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	var r := ColorRect.new()
	r.size = Vector2(_vp.size)
	_bake_mat = ShaderMaterial.new()
	_bake_mat.shader = BAKE_SHADER
	_bake_mat.set_shader_parameter("tile_px", float(tile_px))
	_bake_mat.set_shader_parameter("texel", texel)
	r.material = _bake_mat
	_vp.add_child(r)


## (the perf gate sets it every frame it measures: only a change does anything)
func set_enabled(on: bool) -> void:
	if on == enabled:
		return
	enabled = on
	if mat != null:
		mat.set_shader_parameter("ctl_on", 1.0 if on and _pending < 0 and _centre.x != INF else 0.0)


func state() -> Dictionary:
	return {"enabled": enabled, "bakes": bakes, "centre": _centre, "box": _box, "pending": _pending}


func _process(_dt: float) -> void:
	if mat == null or not enabled:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var frame := Engine.get_frames_drawn()
	if _pending >= 0:
		if frame > _pending:
			# the bake was drawn: the map on, with its box
			_pending = -1
			mat.set_shader_parameter("ctl_tex", _vp.get_texture())
			mat.set_shader_parameter("ctl_box", _box)
			mat.set_shader_parameter("ctl_noise_off", _noise_off)
			mat.set_shader_parameter("ctl_on", 1.0)
		return
	var eye := Vector2(cam.global_position.x, cam.global_position.z)
	var no: Variant = mat.get_shader_parameter("noise_off")
	if no == null:
		no = Vector2.ZERO
	if eye.distance_to(_centre) < REBAKE_M and no == _noise_off:
		return
	# a new box, its corner on the metre grid, the eye in its middle
	var size := float(tile_px) * texel
	var corner := (eye - Vector2(size, size) * 0.5).snapped(Vector2(texel, texel))
	_centre = corner + Vector2(size, size) * 0.5
	_noise_off = no
	_box = Vector4(corner.x, corner.y, 1.0 / size, 0.5 / float(tile_px))
	mat.set_shader_parameter("ctl_on", 0.0)
	_bake_mat.set_shader_parameter("origin", corner)
	_bake_mat.set_shader_parameter("noise_off", no)
	var ms: Variant = mat.get_shader_parameter("macro_scale")
	_bake_mat.set_shader_parameter("macro_scale", ms if ms != null else 0.0035)
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	_pending = frame
	bakes += 1
