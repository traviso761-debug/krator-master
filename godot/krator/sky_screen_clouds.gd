## The volumetric clouds in screen space (Godot only, 2026-12-17): two passes krator/sky.gd adds under itself when its clouds
## are the volumes ("volumes"), on any renderer but the headless one.
##  - THE HISTORY (shaders/sky_clouds_ta.gdshader): the sky's march at a quarter of the screen's size into one of two
##    SubViewports a frame, blended into the other's last frame where the clouds were (reprojected by the march's depth and
##    the camera's move), so its dither walks with the frame and averages away, and it takes fewer steps (ta_steps).
##    sky.gdshader lays it over the sky in place of its own quarter-res march (uTaOn, uTaTex); the radiance map keeps the
##    sky's cheap march, the ground's cloud shade keeps its own (atmos_cloudshade), so neither changes.
##  - THE FRONT (shaders/sky_clouds_front.gdshader): a full-screen pass marching the same clouds from the eye to the scene's
##    depth where the line of sight crosses the clouds' layer first: peaks rise into cloud and a flyer flies through one.
## Both read the sky's own uniforms: each frame the ones they use are copied from the sky's material where they changed
## (other scripts set the sky's material too: the ridges, the eclipse), so the storms, the lightning's flash, the weather
## cells and the cover reach them as they reach the sky.
## Switches (any scene): --cloud-ta=0 (the sky's own march, as before), --cloud-front=0|1, --cloud-ta-steps=<0..1>,
## --cloud-ta-weight=<0..1>. The perf gate's A/B keys cloud_ta, cloud_front and cloud_screen (tests/xanadu_open_perf.gd).
## The ideas are SunshineClouds2's (MIT, (c) 2025 David House; THIRD_PARTY_NOTICES.md); no code of it is here.
extends Node

const TA_SHADER := preload("res://shaders/sky_clouds_ta.gdshader")
const FRONT_SHADER := preload("res://shaders/sky_clouds_front.gdshader")
## set here each frame, not copied from the sky's material
const OWN := ["uHist", "uInvVP", "uPrevVP", "uCamDelta", "uTa", "uCamPos", "uVolS", "uFront", "uDepth"]
## the front pass's quad: its own render layer (20), so a scene's probe or second camera can leave it out
const FRONT_LAYER := 1 << 19

var sky: Node                 # krator/sky.gd
var ta_on := true
var front_on := true          # (krator/sky.gd front_clouds sets it before _ready: off unless a host asks)
var ta_weight := 0.12         # the new frame's share of the history
var ta_steps := 0.6           # the history pass's march steps against the sky's (uVolS.w)
var front_lo := false         # the front pass's cheap march
var res_div := 4              # the history's size: the screen's over this (the sky's quarter-res pass)
var frames := 0
var _vps: Array[SubViewport] = []
var _mats: Array[ShaderMaterial] = []
var _front: MeshInstance3D
var _fmat: ShaderMaterial
var _names: PackedStringArray = []
var _last := {}
var _cur := 0
var _prev_vp := Projection.IDENTITY
var _prev_cam := Vector3.ZERO
var _reset := true
var _size := Vector2i.ZERO
var _active := false


static func supported() -> bool:
	return DisplayServer.get_name() != "headless"


func _ready() -> void:
	process_priority = 1000   # after the scene has moved its camera this frame
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--cloud-ta="):
			ta_on = a.get_slice("=", 1) != "0"
		elif a.begins_with("--cloud-front="):
			front_on = a.get_slice("=", 1) != "0"
		elif a.begins_with("--cloud-ta-steps="):
			ta_steps = clampf(float(a.get_slice("=", 1)), 0.1, 1.0)
		elif a.begins_with("--cloud-ta-weight="):
			ta_weight = clampf(float(a.get_slice("=", 1)), 0.02, 1.0)
	var seen := {}
	for sh: Shader in [TA_SHADER, FRONT_SHADER]:
		for u: Dictionary in sh.get_shader_uniform_list():
			var n := str(u["name"])
			if not OWN.has(n) and not seen.has(n):
				seen[n] = true
				_names.append(n)
	for i in 2:
		var vp := SubViewport.new()
		vp.name = "CloudHistory%d" % i
		vp.disable_3d = true
		vp.transparent_bg = true
		vp.use_hdr_2d = true   # RGBA16F: the clouds' colour runs past 1 and the blend needs the precision
		vp.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		vp.size = Vector2i(8, 8)
		var cr := ColorRect.new()
		cr.set_anchors_preset(Control.PRESET_FULL_RECT)
		var m := ShaderMaterial.new()
		m.shader = TA_SHADER
		cr.material = m
		vp.add_child(cr)
		add_child(vp)
		_vps.append(vp)
		_mats.append(m)
	_fmat = ShaderMaterial.new()
	_fmat.shader = FRONT_SHADER
	_fmat.render_priority = Material.RENDER_PRIORITY_MAX   # over the other transparent things
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	_front = MeshInstance3D.new()
	_front.name = "CloudFront"
	_front.mesh = q
	_front.material_override = _fmat
	_front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_front.custom_aabb = AABB(Vector3(-1e7, -1e7, -1e7), Vector3(2e7, 2e7, 2e7))   # never culled: the shader places it
	_front.layers = FRONT_LAYER
	_front.visible = false
	add_child(_front)


func _wanted() -> bool:
	if sky == null or sky.get("mat") == null or str(sky.get("cloud_quality")) != "volumes":
		return false
	var m: Object = sky.get("model")
	return m != null and not (m.get("volclouds") as Dictionary).is_empty()


func _process(_dt: float) -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_3d() if vp else null
	var on := _wanted() and cam != null
	var smat: ShaderMaterial = sky.get("mat") if sky != null else null
	if not on or not (ta_on or front_on):
		if _active:
			_active = false
			_front.visible = false
			if smat:
				smat.set_shader_parameter("uTaOn", 0.0)
		return
	if not _active:
		_active = true
		_reset = true
		_last.clear()
	frames += 1
	_copy(smat)
	var cpos := cam.global_position
	var cam_u := Vector3(cpos.x, maxf(cpos.y, 1.7), cpos.z)   # as krator/sky.gd gives the sky
	var vs: Vector4 = smat.get_shader_parameter("uVolS")
	# THE HISTORY
	if ta_on:
		var sz := Vector2i((vp.get_visible_rect().size / float(res_div)).ceil())
		sz = sz.max(Vector2i(8, 8))
		if sz != _size:
			_size = sz
			for v in _vps:
				v.size = sz
			_reset = true
		var vr := Projection(Transform3D(cam.global_transform.basis.orthonormalized(), Vector3.ZERO).affine_inverse())
		var vpm := cam.get_camera_projection() * vr
		if cpos.distance_to(_prev_cam) > 300.0:
			_reset = true   # a rebase or a jump: the history is of other clouds
		var n := fmod(vs.w, 100.0)
		var vs_ta := Vector4(vs.x, vs.y, vs.z, maxf(8.0, roundf(n * ta_steps)) + (vs.w - n))
		var m := _mats[_cur]
		m.set_shader_parameter("uHist", _vps[1 - _cur].get_texture())
		m.set_shader_parameter("uInvVP", vpm.inverse())
		m.set_shader_parameter("uPrevVP", _prev_vp)
		m.set_shader_parameter("uCamDelta", cpos - _prev_cam)
		m.set_shader_parameter("uCamPos", cam_u)
		m.set_shader_parameter("uVolS", vs_ta)
		m.set_shader_parameter("uTa", Vector4(ta_weight, fmod(frames * 0.6180339887, 1.0), 1.0 if _reset else 0.0, 0.0))
		_vps[_cur].render_target_update_mode = SubViewport.UPDATE_ONCE
		smat.set_shader_parameter("uTaTex", _vps[_cur].get_texture())
		smat.set_shader_parameter("uTaOn", 1.0)
		_prev_vp = vpm
		_cur = 1 - _cur
		_reset = false
	else:
		smat.set_shader_parameter("uTaOn", 0.0)
		_reset = true
	_prev_cam = cpos
	# THE FRONT (Forward+ and Mobile: the Compatibility renderer's depth is another range)
	var front := front_on and RenderingServer.get_current_rendering_method() != "gl_compatibility"
	_front.visible = front
	if front:
		_fmat.set_shader_parameter("uCamPos", cam_u)
		_fmat.set_shader_parameter("uVolS", vs)
		_fmat.set_shader_parameter("uFront", Vector4(0.0, 1.0 if front_lo else 0.0, 0.0, 0.0))


## the sky's uniforms these passes use, copied where they changed since the last frame
func _copy(smat: ShaderMaterial) -> void:
	for n in _names:
		var v: Variant = smat.get_shader_parameter(n)
		if v == null:
			continue
		if _last.has(n) and typeof(_last[n]) == typeof(v) and _last[n] == v:
			continue
		_last[n] = v
		for m in _mats:
			m.set_shader_parameter(n, v)
		_fmat.set_shader_parameter(n, v)


## what the tests read: whether each pass draws this frame
func state() -> Dictionary:
	return {"active": _active, "ta": _active and ta_on, "front": _front.visible, "size": _size, "names": _names.size()}
