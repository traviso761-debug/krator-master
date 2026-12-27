extends CompositorEffect
# The hero rim's grade: an effect on the frame's own light, before Godot's tone curve. Off, the frame is what KratorLook
# gives. hero_light.gd attaches it; `enabled` switches it, `amount` 0..1 mixes it in for A/B.
#
#   const HeroGrade := preload("res://krator/hero/hero_grade.gd")
#   var g := HeroGrade.attach(world_env)        # returns the effect
#   g.enabled = false
#
# Its shaders are GLSL compute kept in shaders/hero/grade_*.gdshaderinc and compiled here, so nothing has to be imported.

const DIR := "res://shaders/hero/grade_%s.gdshaderinc"
const PASSES := ["measure", "meter", "blur", "apply"]
const METER := 296                          # bytes: 8 numbers, 64 bins, 2 numbers more (the `Meter` buffer in the shaders)

@export_range(0.0, 1.0) var amount := 1.0
@export var exposure := 0.92                # on top of the meter's
@export_range(0.0, 1.0) var adapt := 0.55   # how far the meter is followed
@export var key := 0.20                     # the light the meter brings the middle of the frame to
@export var most := 4.5                     # how far up it may go, for a night and an eclipse (a day here reads 0.6 to 0.85)
## how firmly exposure is held down so that the brightest hundredth of the frame (the sky left out) stays under `guard_at`:
## a face square to a low sun in a dull frame. 0 lets the meter alone decide
@export_range(0.0, 1.0) var guard := 1.0
@export var guard_at := 1.15                # light after exposure: it leaves the tone curve at sRGB 224 of 255
## where most of what one looks at stands in the sun, the meter goes no farther up than `lit_most`, however dark the rest of the frame is.
## lit_at: the least light, before exposure, that counts as standing in the sun; 0 leaves the meter to itself
@export var lit_at := 0.0
@export var lit_most := 1.2
@export_range(0.0, 0.6) var local := 0.05   # local tone mapping
@export_range(0.0, 1.0) var burn := 0.0     # how firmly a bright part of the land is brought down by itself (at burn_at to 2^-burn, at twice that to 5^-burn)
@export var burn_at := 1.0                  # light after exposure
@export_range(0.0, 3.0) var burn_open := 0.0  # how much firmer for each stop the frame is opened by (at 1.4 and one stop: 2.4 times)
@export var vignette := 0.20
@export var contrast := 1.28               # about middle grey
@export var toe := 0.20
@export var grain := 0.022
@export var balance := Vector4(0.0, 0.5, 0.6, 1.10)     # warmth of the near sun, coolness of the near shade and of the distance, saturation

## how fast the meter moves, share of the way a frame; 0 its own pace (stills set 1)
var rate := 0.0

var _rd: RenderingDevice
var _shader := {}
var _pipe := {}
var _meter: RID
var _linear: RID
var _frame := 0
var _broken := false


static func attach(world_env: WorldEnvironment, _L := {}) -> CompositorEffect:
	var e: CompositorEffect = load("res://krator/hero/hero_grade.gd").new()
	var c := world_env.compositor if world_env.compositor != null else Compositor.new()
	var all: Array[CompositorEffect] = c.compositor_effects.duplicate()
	all.append(e)
	c.compositor_effects = all
	world_env.compositor = c
	return e


func _init() -> void:
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	access_resolved_color = true
	access_resolved_depth = true
	RenderingServer.call_on_render_thread(_setup)


func _setup() -> void:
	_rd = RenderingServer.get_rendering_device()
	if _rd == null:
		_broken = true
		return
	for n: String in PASSES:
		var src := RDShaderSource.new()
		src.language = RenderingDevice.SHADER_LANGUAGE_GLSL
		src.source_compute = (load(DIR % n) as ShaderInclude).code.replace("#[compute]", "")
		var sp := _rd.shader_compile_spirv_from_source(src)
		if sp.compile_error_compute != "":
			push_error("hero_grade: %s: %s" % [n, sp.compile_error_compute])
			_broken = true
			return
		_shader[n] = _rd.shader_create_from_spirv(sp)
		_pipe[n] = _rd.compute_pipeline_create(_shader[n])
	var b := PackedByteArray()
	b.resize(METER)
	_meter = _rd.storage_buffer_create(METER, b)
	var s := RDSamplerState.new()
	s.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	s.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	_linear = _rd.sampler_create(s)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _rd != null:
		for n: String in _shader:
			_rd.free_rid(_shader[n])          # its pipeline goes with it
		for r in [_meter, _linear]:
			if r.is_valid():
				_rd.free_rid(r)


## what the meter read in the last frame drawn, for tuning: exposure, held (what the guard left of it), mean and bright (the
## frame's middle light and its brightest hundredth, before exposure), seen (the share of the frame that is not sky), sunny (how much
## of the land stands in the sun)
func reading() -> Dictionary:
	var out := {}
	RenderingServer.call_on_render_thread(func() -> void:
		if _rd != null and _meter.is_valid():
			var f := _rd.buffer_get_data(_meter, 0, 32).to_float32_array()
			out.merge({"exposure": f[2], "held": f[3], "mean": f[4], "bright": f[5], "seen": f[6], "sunny": f[7]}))
	RenderingServer.force_sync()
	return out


func _u(type: int, binding: int, ids: Array) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = type
	u.binding = binding
	for i in ids:
		u.add_id(i)
	return u


func _run(list: int, name_: String, uniforms: Array[RDUniform], push: PackedByteArray, groups: Vector2i) -> void:
	_rd.compute_list_bind_compute_pipeline(list, _pipe[name_])
	_rd.compute_list_bind_uniform_set(list, UniformSetCacheRD.get_cache(_shader[name_], 0, uniforms), 0)
	_rd.compute_list_set_push_constant(list, push, push.size())
	_rd.compute_list_dispatch(list, groups.x, groups.y, 1)
	_rd.compute_list_add_barrier(list)


func _render_callback(_type: int, data: RenderData) -> void:
	if _broken or _rd == null or _pipe.size() < PASSES.size() or amount <= 0.0:
		return
	var rb := data.get_render_scene_buffers() as RenderSceneBuffersRD
	var sd := data.get_render_scene_data()
	if rb == null or sd == null:
		return
	var size := rb.get_internal_size()
	if size.x < 16 or size.y < 16:
		return
	var small := Vector2i(ceili(size.x / 8.0), ceili(size.y / 8.0))
	for n: StringName in [&"a", &"b"]:
		if not rb.has_texture(&"hero_grade", n):
			rb.create_texture(&"hero_grade", n, RenderingDevice.DATA_FORMAT_R16_SFLOAT, RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT, RenderingDevice.TEXTURE_SAMPLES_1, small, 1, 1, true, false)
	var a := rb.get_texture(&"hero_grade", &"a")
	var b := rb.get_texture(&"hero_grade", &"b")
	var proj := sd.get_cam_projection()
	_frame += 1
	const TEX := RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
	const IMG := RenderingDevice.UNIFORM_TYPE_IMAGE
	const BUF := RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
	for v in rb.get_view_count():
		var color := rb.get_color_layer(v)
		var depth := rb.get_depth_layer(v)
		var g := Vector2i(ceili(small.x / 8.0), ceili(small.y / 8.0))
		var list := _rd.compute_list_begin()
		_run(list, "measure", [_u(TEX, 0, [_linear, color]), _u(IMG, 1, [a]), _u(BUF, 2, [_meter]), _u(TEX, 3, [_linear, depth])], PackedFloat32Array([size.x, size.y, small.x, small.y,
			log(lit_at) / log(2.0) if lit_at > 0.0 else 99.0, 0.0, 0.0, 0.0]).to_byte_array(), g)
		_run(list, "meter", [_u(BUF, 0, [_meter])], PackedFloat32Array([rate if rate > 0.0 else (0.5 if _frame < 4 else 0.06), key, 0.6, most,
			adapt, exposure, guard, guard_at, small.x * small.y, 0.01, lit_most, 0.0]).to_byte_array(), Vector2i.ONE)
		_run(list, "blur", [_u(IMG, 0, [a]), _u(IMG, 1, [b])], PackedInt32Array([small.x, small.y, 1, 0]).to_byte_array(), g)
		_run(list, "blur", [_u(IMG, 0, [b]), _u(IMG, 1, [a])], PackedInt32Array([small.x, small.y, 0, 1]).to_byte_array(), g)
		_run(list, "apply", [_u(IMG, 0, [color]), _u(TEX, 1, [_linear, depth]), _u(TEX, 2, [_linear, a]), _u(BUF, 3, [_meter])],
			PackedFloat32Array([size.x, size.y, proj.get_z_near(), proj.get_z_far(), amount, exposure, local, grain, vignette, toe, float(_frame % 97), adapt, balance.x, balance.y, balance.z, balance.w, contrast, burn, burn_at, burn_open]).to_byte_array(),
			Vector2i(ceili(size.x / 8.0), ceili(size.y / 8.0)))
		_rd.compute_list_end()
