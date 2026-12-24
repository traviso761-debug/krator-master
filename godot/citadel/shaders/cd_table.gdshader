shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// THE TABLE THAT SEES (cd_obscura.gd): what the eye on the roof is looking at, thrown down through a lens on to a white stone. The far edge of the picture lies the way the
// eye looks, so whoever sits opposite sees it upright and everybody else goes round the table. It is as sharp as an old lens makes it: well in the middle, less at the rim.
uniform sampler2D view : source_color, filter_linear, repeat_disable;
uniform sampler2D alb : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 mid = vec2(0.0);
uniform float r = 1.1;
uniform float turn = 0.0;                       // which way it looks: 0 north, a quarter east
uniform float bright = 1.0;
uniform float on = 0.0;
varying vec2 at;
void vertex() { at = VERTEX.xz - mid; }
void fragment() {
	vec2 p = at / r;
	float d = length(p);
	vec2 f = vec2(sin(turn), -cos(turn));
	vec2 uv = vec2(0.5 + 0.5 * dot(p, vec2(-f.y, f.x)), 0.5 - 0.5 * dot(p, f));
	vec3 c = vec3(0.0);
	float b = 0.0012 + 0.0085 * d * d;
	for (int j = 0; j < 8; j++) {
		float a = float(j) * 2.3999;
		vec2 o = vec2(cos(a), sin(a)) * b * sqrt((float(j) + 0.5) / 8.0);
		c += vec3(texture(view, uv + o * 1.35).r, texture(view, uv + o).g, texture(view, uv + o * 0.7).b);
	}
	c /= 8.0;
	vec3 stone = texture(alb, at * 0.55).rgb;
	float rim = smoothstep(1.0, 0.94, d) * mix(1.0, 0.62, d * d);
	ALBEDO = stone * 0.60;
	EMISSION = c * stone * bright * rim * on;
	ROUGHNESS = 0.55;
}
