extends CompositorEffect
## PIXELS WITHOUT A COLOUR. The edges are smoothed four times over (MSAA), and what a face looks like is then worked out for the middle of a pixel, though only a corner of the
## pixel may lie on it. For a sliver seen edge on the middle can lie so far off the face that the sum has no answer; the pixel comes out as "not a number", and the glow makes a
## white ball of it, eighty pixels wide, for as long as one stands just there. So before the glow each such pixel is given the mean of its neighbours.
## (No shader can catch it: the vertex shader's own results are already spoilt. It costs one read of the picture.)  Off with --fx-off=cd_specks
const CODE := """
#version 450
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(rgba16f, set = 0, binding = 0) uniform image2D pic;
layout(push_constant, std430) uniform P { ivec2 size; ivec2 none; } p;

bool sound(vec4 c) {      // (written so that a colour that is no number fails it)
	return all(greaterThanEqual(c.rgb, vec3(-1.0))) && all(lessThan(c.rgb, vec3(60000.0)));
}

void main() {
	ivec2 at = ivec2(gl_GlobalInvocationID.xy);
	if (any(greaterThanEqual(at, p.size))) {
		return;
	}
	if (sound(imageLoad(pic, at))) {
		return;
	}
	vec4 sum = vec4(0.0);
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			ivec2 q = clamp(at + ivec2(x, y), ivec2(0), p.size - 1);
			vec4 c = imageLoad(pic, q);
			if (sound(c)) {
				sum += vec4(min(c.rgb, vec3(8.0)), 1.0) / float(1 + x * x + y * y);
			}
		}
	}
	imageStore(pic, at, vec4(sum.a > 0.0 ? sum.rgb / sum.a : vec3(0.0), 1.0));
}
"""
var _rd: RenderingDevice
var _shader := RID()
var _pipe := RID()


func _init() -> void:
	effect_callback_type = CompositorEffect.EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	RenderingServer.call_on_render_thread(_make)


func _make() -> void:
	_rd = RenderingServer.get_rendering_device()
	if _rd == null:      # (no Vulkan: nothing to mend)
		return
	var src := RDShaderSource.new()
	src.language = RenderingDevice.SHADER_LANGUAGE_GLSL
	src.source_compute = CODE.strip_edges()
	var spv := _rd.shader_compile_spirv_from_source(src)
	if spv.compile_error_compute != "":
		push_error("cd_specks: " + spv.compile_error_compute)
		return
	_shader = _rd.shader_create_from_spirv(spv)
	if _shader.is_valid():
		_pipe = _rd.compute_pipeline_create(_shader)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _shader.is_valid():
		RenderingServer.free_rid(_shader)      # (and with it what hangs on it)


func _render_callback(_type: int, data: RenderData) -> void:
	if _rd == null or not _pipe.is_valid():
		return
	var b := data.get_render_scene_buffers() as RenderSceneBuffersRD
	if b == null:
		return
	var size := b.get_internal_size()
	if size.x < 1 or size.y < 1:
		return
	var push := PackedInt32Array([size.x, size.y, 0, 0]).to_byte_array()
	for v in b.get_view_count():
		var u := RDUniform.new()
		u.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
		u.binding = 0
		u.add_id(b.get_color_layer(v))
		var set0 := UniformSetCacheRD.get_cache(_shader, 0, [u])
		var l := _rd.compute_list_begin()
		_rd.compute_list_bind_compute_pipeline(l, _pipe)
		_rd.compute_list_bind_uniform_set(l, set0, 0)
		_rd.compute_list_set_push_constant(l, push, push.size())
		_rd.compute_list_dispatch(l, (size.x + 7) / 8, (size.y + 7) / 8, 1)
		_rd.compute_list_end()
