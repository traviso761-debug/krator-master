// Mesh Dissolve with Glowing Edge for Godot 4
// MIT License. Copyright (c) 2026 gennai (https://gennai.itch.io)
// Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
// documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
// rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit
// persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and
// this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS
// PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
// MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
// HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
// ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
//
// From https://godotshaders.com/shader/dissolve-shader-with-glowing-edge/ (MIT).
// Dissolves any 3D mesh away along a direction, with a glowing burning edge. Animate dissolve_amount from 0 to 1;
// set front_extent to about half the mesh size along direction (KDissolve does both).
// Krator's changes (marked "Krator"): the mesh's own albedo texture (albedo_tex, use_albedo_tex) and a centre offset
// (origin, so a mesh need not be centred on its origin).
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, specular_schlick_ggx;

group_uniforms dissolve;
// 0 = intact, 1 = fully dissolved. Animate this.
uniform float dissolve_amount : hint_range(0.0, 1.0) = 0.5;
// Direction the front travels in mesh local space. It starts at the opposite side.
uniform vec3 direction = vec3(0.0, 1.0, 0.0);
// Half the size of the mesh along direction, in local units. The mesh origin is the centre.
uniform float front_extent : hint_range(0.05, 20.0) = 1.0;
// 0 = a clean flat front, 1 = the front follows the noise only.
uniform float noise_amount : hint_range(0.0, 1.0) = 0.35;
// Size of the noise. Higher = smaller holes (in 1 / mesh local units).
uniform float noise_scale : hint_range(0.5, 30.0) = 5.0;
// Changes the pattern so two meshes do not match.
uniform float seed : hint_range(0.0, 100.0) = 0.0;
// Krator: the mesh's middle, in local units
uniform vec3 origin = vec3(0.0);

group_uniforms edge;
// Width of the glowing band, as a fraction of the whole dissolve.
uniform float edge_width : hint_range(0.01, 0.5) = 0.15;
// Colour of the glowing edge.
uniform vec4 edge_color : source_color = vec4(1.0, 0.45, 0.08, 1.0);
// Brightness of the edge. Values above 1 bloom when glow is on.
uniform float edge_energy : hint_range(0.0, 12.0) = 2.5;

group_uniforms surface;
// Colour of the mesh before it dissolves.
uniform vec4 albedo_color : source_color = vec4(0.75, 0.75, 0.78, 1.0);
uniform float roughness : hint_range(0.0, 1.0) = 0.55;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
// Krator: the mesh's own texture
uniform bool use_albedo_tex = false;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 uv_scale = vec3(1.0, 1.0, 1.0);

varying vec3 v_local;

// Hashes without sin(), so every GPU gives the same pattern.
float ds_hash(vec3 p) {
	vec3 p3 = fract(p * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

float ds_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(ds_hash(i), ds_hash(i + vec3(1.0, 0.0, 0.0)), f.x);
	float b = mix(ds_hash(i + vec3(0.0, 1.0, 0.0)), ds_hash(i + vec3(1.0, 1.0, 0.0)), f.x);
	float c = mix(ds_hash(i + vec3(0.0, 0.0, 1.0)), ds_hash(i + vec3(1.0, 0.0, 1.0)), f.x);
	float d = mix(ds_hash(i + vec3(0.0, 1.0, 1.0)), ds_hash(i + vec3(1.0, 1.0, 1.0)), f.x);
	return mix(mix(a, b, f.y), mix(c, d, f.y), f.z);
}

float ds_fbm(vec3 p) {
	float sum = 0.0;
	float amp = 0.5;
	for (int o = 0; o < 3; o++) {
		sum += ds_noise(p) * amp;
		p *= 2.02;
		amp *= 0.5;
	}
	return sum / 0.875;
}

void vertex() {
	v_local = VERTEX;
}

void fragment() {
	// 0 at the start side of the mesh, 1 at the far side.
	float along = clamp(dot(v_local - origin, normalize(direction)) / (front_extent * 2.0) + 0.5, 0.0, 1.0);
	float n = clamp(ds_fbm(v_local * noise_scale + seed * 3.7), 0.0, 1.0);
	float field = mix(along, n, noise_amount);
	// The front starts below the lowest field value and ends above the highest one.
	float front = dissolve_amount * (1.0 + edge_width);
	if (field < front - edge_width) {
		discard;
	}
	float heat = clamp((front - field) / edge_width, 0.0, 1.0);
	heat = heat * heat;
	vec3 alb = albedo_color.rgb;
	if (use_albedo_tex) {
		alb *= texture(albedo_tex, UV * uv_scale.xy).rgb;
	}
	if (!FRONT_FACING) {
		ALBEDO = alb * 0.3;
		EMISSION = edge_color.rgb * edge_energy * heat * 0.6;
	} else {
		ALBEDO = mix(alb, edge_color.rgb * 0.3, heat);
		EMISSION = edge_color.rgb * edge_energy * heat;
	}
	ROUGHNESS = roughness;
	METALLIC = metallic;
}
