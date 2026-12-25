shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A COLOSSUS IN SHEET METAL: a statue made at three metres and stood at sixteen has the wrong grain and no size. This gives it plates
// of a known height with a seam round each (so the eye can count them), a grain in the world's own metres, and rain in its folds.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(1.0, 0.75, 0.33);
uniform vec3 low = vec3(0.30, 0.17, 0.05);      // what gathers in the folds
uniform float tile = 2.6;
uniform float plate = 1.25;                     // metres
uniform float rough = 0.34;
uniform float metal = 0.82;
uniform float seam_k = 1.0;                     // 1 plates with a gap round them, 0 one casting
varying vec3 p;
varying vec3 wn;

void vertex() {
	vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	p = VERTEX * s;
	wn = NORMAL;
}
void fragment() {
	vec3 w = pow(abs(normalize(wn)), vec3(4.0));
	w /= w.x + w.y + w.z;
	vec3 a = texture(alb, p.zy / tile).rgb * w.x + texture(alb, p.xz / tile).rgb * w.y + texture(alb, p.xy / tile).rgb * w.z;
	float r = texture(rgh, p.zy / tile).r * w.x + texture(rgh, p.xz / tile).r * w.y + texture(rgh, p.xy / tile).r * w.z;
	float l = dot(a, vec3(0.333));
	float row = p.y / plate;
	float fy = abs(fract(row) - 0.5);
	float ang = atan(p.x, p.z) / 6.2831853;
	float n = max(3.0, floor(length(p.xz) * 3.0 / plate));
	float col = ang * n + 0.5 * mod(floor(row), 2.0);
	float fx = abs(fract(col) - 0.5);
	float wy = fwidth(row) + 1e-4;
	float seam = smoothstep(0.5 - 0.016 - wy, 0.5 - 0.004, fy);
	float per = length(p.xz) * 6.2831853 / n;
	seam = max(seam, smoothstep(0.5 - 0.020 / max(per, 0.2) - 0.012, 0.5, fx) * step(0.7, length(p.xz)));
	seam *= clamp(1.0 - wy * 3.0, 0.0, 1.0) * seam_k;
	float id = fract(sin(floor(row) * 12.98 + floor(col) * 78.23) * 43758.5);
	float under = clamp(-normalize(wn).y * 0.6 + 0.12, 0.0, 1.0);
	vec3 c = tint * mix(0.80, 1.14, l) * mix(1.0, mix(0.88, 1.10, id), seam_k);
	ALBEDO = mix(c, low, clamp(seam * 0.75 + under * 0.55, 0.0, 0.9));
	METALLIC = metal;
	ROUGHNESS = clamp(rough * mix(0.75, 1.35, r) + 0.10 * id * seam_k + seam * 0.25, 0.08, 1.0);
	SPECULAR = 0.5;
}
