uniform vec3 deep = vec3(0.10, 0.085, 0.08);      // the light that is left where it is darkest
uniform float far = 46.0;
varying vec2 at;
varying flat vec4 box;      // half as wide, half as deep, how far beyond it the dark reaches, how dark (less than nothing: it is round)

void vertex() {
#ifdef LAID
	box = CUSTOM0;      // (a mesh of patches, each cut to what it lies on: UV is where one is from its middle, in metres)
	at = UV;
#else
	box = INSTANCE_CUSTOM;
	at = VERTEX.xz * (box.xy + box.z);
#endif
}

void fragment() {
	vec2 q = abs(at) - box.xy;
	float d = box.w < 0.0 ? length(at) - box.x : length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
	float f = 1.0 - clamp(d / box.z, 0.0, 1.0);
	f = f * f * abs(box.w);
	f *= smoothstep(far, far * 0.6, -VERTEX.z);
	ALBEDO = mix(vec3(1.0), deep, f);
}
