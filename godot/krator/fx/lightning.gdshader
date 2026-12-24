// A lightning bolt on a quad: storms (a strike at the bearing Atmos gives) and abilities (a bolt from a hand to a
// target). The quad's V runs along the bolt, U across it; KLightning (lightning.gd) stretches it between two points
// and turns it round its long axis to face the camera.
// Adapted from "3D Lightning shader" by Loop_Box, CC0 1.0 (https://godotshaders.com/shader/3d-lightning-shader/),
// itself a 3D take on FencerDevLog's 2D lightning shader.
// Krator's changes: unshaded and additive (a bolt is light; the original was lit and alpha-blended, so it went grey in
// shade); the unused Power_Texture dropped; the axis billboard in vertex(); `strike` (0..1) fades the bolt out and
// `seed` freezes a bolt's shape (Speed 0 and a new seed per strike reads as a real strike; Speed > 0 crawls, for a
// sustained ability beam); the ends pinched so the bolt meets its two points; `branches` adds fainter forks; the
// 1/dist core clamped so it never divides by zero.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 Main_Color : source_color = vec3(1.0);
uniform vec3 Effect_Color : source_color = vec3(0.3, 0.3, 1.0);
uniform int Octave_Count : hint_range(1, 20) = 10;
uniform float Amp_Start = 0.5;
uniform float Amp_Coeff = 0.5;
uniform float Freq_Coeff = 2.0;
// How fast the bolt's path crawls (0 = frozen: a single strike).
uniform float Speed = 3.0;
// The bolt's length and width in noise units: Y_Size more = more kinks along it.
uniform float Y_Size = 4.0;
uniform float X_Size = 1.0;
uniform float Emission_Power = 2.0;
// The thickness of the bright core (the original's 0.05).
uniform float core = 0.05;
// Flicker: 0 = steady, 1 = the original's random strobe each frame.
uniform float flicker : hint_range(0.0, 1.0) = 1.0;
uniform float seed = 0.0;
// 1 = full, 0 = gone.
uniform float strike : hint_range(0.0, 1.0) = 1.0;
// Fainter forks beside the main channel (0 = none).
uniform float branches : hint_range(0.0, 1.0) = 0.0;
// Turn the quad round its long (local Y) axis to face the camera.
uniform bool axis_billboard = true;

float Hash12(vec2 p) {
	return fract(cos(mod(dot(p, vec2(13.9898, 8.141)), 3.14)) * 43758.5453);
}

vec2 Hash22(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return 2.0 * fract(sin(p) * 43758.5453123);
}

float Noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = smoothstep(0.0, 1.0, f);
	float a = dot(Hash22(i + vec2(0.0, 0.0)), f - vec2(0.0, 0.0));
	float b = dot(Hash22(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0));
	float c = dot(Hash22(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0));
	float d = dot(Hash22(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y) + 0.5;
}

float FBM(vec2 p) {
	float v = 0.0;
	float amp = Amp_Start;
	for (int i = 0; i < Octave_Count; i++) {
		v += amp * Noise(p);
		p *= Freq_Coeff;
		amp *= Amp_Coeff;
	}
	return v;
}

void vertex() {
	if (axis_billboard) {
		// the quad's local Y is the bolt; turn its X so the face looks at the camera
		vec3 axis = normalize(MODEL_MATRIX[1].xyz);
		vec3 to_cam = normalize(INV_VIEW_MATRIX[3].xyz - (MODEL_MATRIX * vec4(0.0, VERTEX.y, 0.0, 1.0)).xyz);
		vec3 side = normalize(cross(axis, to_cam));
		float sx = length(MODEL_MATRIX[0].xyz);
		vec3 world = (MODEL_MATRIX * vec4(0.0, VERTEX.y, 0.0, 1.0)).xyz + side * VERTEX.x * sx;
		VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
	}
}

void fragment() {
	vec2 m = 2.0 * UV - 1.0;
	float pinch = sin(clamp(UV.y, 0.0, 1.0) * 3.14159);
	m.y *= Y_Size;
	m.x *= X_Size;
	m.x -= Amp_Start;
	m += FBM(m + TIME * Speed + vec2(seed * 7.31, seed * 3.17));
	m.x += 0.5 - Amp_Coeff;
	// near the ends the wander shrinks to nothing, so the bolt leaves and lands on its points
	float dist = max(abs(mix(2.0 * UV.x - 1.0, m.x, smoothstep(0.0, 0.25, pinch))), 1e-4);
	float fl = mix(1.0, Hash12(vec2(TIME, seed)) * 2.0, flicker);
	float glow = core * fl / dist;
	if (branches > 0.0) {
		vec2 b = 2.0 * UV - 1.0;
		b.y *= Y_Size * 1.7;
		b.x *= X_Size * 0.8;
		b += FBM(b * 1.3 + TIME * Speed + vec2(seed * 2.9 + 11.0, seed * 5.3)) * 1.4;
		b.x += 0.5 - Amp_Coeff - 0.35;
		float bd = max(abs(b.x), 1e-4);
		// a fork fades out along its length, from where it leaves the channel
		glow += core * 0.45 * fl / bd * branches * smoothstep(0.1, 0.4, UV.y) * (1.0 - smoothstep(0.55, 0.95, UV.y));
	}
	glow = min(glow, 40.0) * strike;
	// fade at the quad's long edges so the halo never shows its rectangle
	glow *= 1.0 - smoothstep(0.7, 1.0, abs(2.0 * UV.x - 1.0));
	vec3 c = Effect_Color * glow;
	ALBEDO = c * Main_Color * Emission_Power;
	ALPHA = 1.0;
}
