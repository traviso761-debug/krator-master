shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_disabled, vertex_lighting, shadows_disabled;
// STEAM OVER WATER (cd_garden.gd steam, option "level"). A puff is a card that faces whoever looks, and a card that stands in a pond is cut off by its surface along a straight line, as if with
// a ruler: the engine's own fading looks for what is solid, and water is not. So whoever hangs steam over water says how high that lies, and the puff is gone by the time it gets there.
uniform sampler2D puff : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform float under = 0.4;              // how far the surface lies below the node, in metres
uniform float soft = 0.9;               // over what height it thins out
uniform float near_by = 0.8;            // and before anything solid
varying float over;
void vertex() {
	mat4 w = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	float a = INSTANCE_CUSTOM.x;
	w = w * mat4(vec4(cos(a), -sin(a), 0.0, 0.0), vec4(sin(a), cos(a), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	float s = length(MODEL_MATRIX[0].xyz);
	vec4 p = w * vec4(VERTEX * s, 1.0);
	MODELVIEW_MATRIX = VIEW_MATRIX * w * mat4(vec4(s, 0.0, 0.0, 0.0), vec4(0.0, s, 0.0, 0.0), vec4(0.0, 0.0, s, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	over = p.y - (NODE_POSITION_WORLD.y - under);
}
void fragment() {
	vec4 t = texture(puff, UV);
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	ALBEDO = t.rgb * COLOR.rgb;
	ALPHA = t.a * COLOR.a * smoothstep(0.0, near_by, VERTEX.z - q.z / q.w) * smoothstep(0.03, soft, over);
	ROUGHNESS = 1.0;
}
