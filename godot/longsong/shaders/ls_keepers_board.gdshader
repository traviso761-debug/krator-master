shader_type spatial;
render_mode specular_schlick_ggx, diffuse_burley;
// THE BOARDS THEY HANG ON (ls_z_keepers.gd). UV counts hooks: x a row of them from floor to vault, and that is a board; y from the top one down. Under every hook that has a watch
// on it the wood is in the watch's shade; round an empty one there is only the shade of a hook. Where hands have hung things up for eight hundred years it is polished.

uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(0.30, 0.24, 0.19);
uniform vec2 cell = vec2(0.195, 0.19);
uniform float taken = 2011.0;
uniform float tile = 1.7;
uniform vec2 alone = vec2(-1.0);          // one more, a long way on: its board, its hook

float h11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void fragment() {
	float b = floor(UV.x);
	float h = h11(b + 3.0);
	vec2 uv = vec2(UV.y * cell.y + h * 7.3, (UV.x - b) * cell.x + h * 3.1) / tile;      // (the grain goes up the board)
	vec3 c = texture(alb, uv).rgb;
	float g = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(vec3(g), c, 0.7) * tint * 3.0 * mix(0.72, 1.18, h11(b + 41.0));
	float edge = min(UV.x - b, b + 1.0 - UV.x) * cell.x;
	float seam = smoothstep(0.0022, 0.0006 , edge);
	// which hook is it, and does anything hang on it
	float r = floor(UV.y + 0.5);
	float own = floor(b / 10.0) * 210.0 + mod(b, 10.0) * 21.0;
	float shade = 0.0;
	for (float j = -1.0; j <= 0.0; j += 1.0) {
		float q = r + j;
		if (q < 0.0 || q > 20.0) { continue; }
		vec2 d = vec2((UV.x - b - 0.5) * cell.x, (UV.y - q) * cell.y);
		if (own + q < taken || (abs(b - alone.x) < 0.5 && abs(q - alone.y) < 0.5)) {
			vec2 e = d - vec2(0.006, 0.082);
			shade = max(shade, 0.86 * smoothstep(0.082, 0.024, length(e * vec2(1.0, 0.82))));
		} else {
			vec2 e = d - vec2(0.004, 0.016);
			shade = max(shade, 0.62 * smoothstep(0.022, 0.003, length(e * vec2(1.0, 0.45))));
		}
	}
	float y = 4.35 - UV.y * cell.y;
	float hand = smoothstep(0.75, 1.15, y) * smoothstep(1.95, 1.45, y);
	ALBEDO = c * (1.0 - shade) * (1.0 - 0.8 * seam);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.45;
	ROUGHNESS = mix(0.52, 0.34, hand);
	SPECULAR = 0.42;
	AO = 1.0 - shade * 0.8;
}
