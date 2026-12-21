shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled;

// Draw the back of a box and integrate the vapour inside it. The depth buffer
// shortens the ray where opaque ice, the floor, or a character cuts the volume.
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 diameter = vec3(1.0);
uniform vec3 col_light : source_color = vec3(0.86, 0.96, 1.0);
uniform vec3 col_mid : source_color = vec3(0.45, 0.76, 0.92);
uniform vec3 col_dark : source_color = vec3(0.22, 0.40, 0.58);
uniform float opacity : hint_range(0.0, 1.0) = 0.45;
uniform float grain : hint_range(0.0, 1.0) = 0.3;
uniform float motion : hint_range(0.0, 1.0) = 0.2;
instance uniform int detail = 2;

varying flat float age;
varying flat float seed;
varying flat mat3 view_to_cloud;
varying vec3 box_pos;

void vertex() {
    age = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
    seed = INSTANCE_CUSTOM.z; // Fixed random animation offset, carried with the sorted particle.
    box_pos = VERTEX * 2.0;
    float spread = mix(0.68, 1.0, smoothstep(0.0, 0.8, age));
    vec3 radii = 0.5 * diameter * vec3(spread, mix(0.76, 1.0, age), spread);
    VERTEX = box_pos * radii;
    view_to_cloud = inverse(mat3(MODELVIEW_MATRIX) * mat3(
        vec3(radii.x, 0.0, 0.0), vec3(0.0, radii.y, 0.0), vec3(0.0, 0.0, radii.z)));
}

// A folded bank with a dense leading lip and a thinner filament peeling off it.
// All coordinates travel with the particle, including the breakup along the lip.
vec2 condensation(vec3 p) {
    float phase = TAU * seed;
    vec2 along = vec2(cos(phase), sin(phase));
    vec2 floor_pos = vec2(dot(p.xz, along), dot(p.xz, vec2(-along.y, along.x)));
    float drift = age * motion;
    vec2 flow = floor_pos * 0.38 + vec2(p.y * 0.21 - drift * 0.2, seed * 5.3);
    float roll = textureLod(noise_tex, flow, 0.0).r - 0.5;
    float crest = 0.22 * sin(3.9 * floor_pos.x + phase - drift * 3.1 + roll * 2.0);
    float h = p.y - crest - roll * 0.65;
    float fine = textureLod(noise_tex, vec2(floor_pos.y + floor_pos.x * 0.36, h)
            * 0.84 + vec2(seed * 3.7, drift * 0.17), 0.0).r - 0.5;
    float fold = h + fine * mix(0.25, 0.57, grain);
    float core = 1.0 - smoothstep(0.03, mix(0.59, 0.23, age), abs(fold));
    float lip = 1.0 - smoothstep(0.015, 0.19, abs(fold - 0.23 - 0.16 * sin(floor_pos.y * 4.2 + phase + drift * 2.6)));
    float edge = 1.0 - smoothstep(0.48 + roll * 0.23, 1.0, dot(p, p));
    float gaps = smoothstep(-0.48 + age * 0.23, 0.12, fine + roll * 0.55);
    float density = edge * max(core, lip * 0.61) * mix(0.2, 1.0, gaps);
    return vec2(density, clamp(0.54 + fold * 0.62 + lip * 0.32 + fine * 0.38, 0.0, 1.0));
}

void fragment() {
    // Distances along the ray are measured in cloud radii, with t=0 at the back face.
    vec3 view_ray = PROJECTION_MATRIX[3][3] == 0.0 ? VERTEX / max(-VERTEX.z, 0.0001) : vec3(0.0, 0.0, -1.0);
    vec3 per_depth = view_to_cloud * view_ray;
    float units = length(per_depth);
    vec3 ray = per_depth / max(units, 0.0001);
    float middle = dot(box_pos, ray);
    float chord_sq = 1.0 - dot(box_pos - middle * ray, box_pos - middle * ray);
    if (chord_sq <= 0.0) { discard; }
    float half_chord = sqrt(chord_sq);
    float front = min(middle + half_chord, -VERTEX.z * units);
    float back = max(middle - half_chord, 0.0);
    float depth = textureLod(depth_tex, SCREEN_UV, 0.0).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    depth = depth * 2.0 - 1.0;
#endif
    vec4 hit = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
    if (hit.w > 0.000001) {
        back = max(back, (hit.z / hit.w - VERTEX.z) * units);
    }
    if (front <= back) { discard; }

    int samples = detail < 1 ? 3 : (detail == 1 ? 4 : (detail == 2 ? 6 : 8));
    float stride = (front - back) / float(samples);
    float mass = 0.0;
    float lit_mass = 0.0;
    for (int i = 0; i < samples; i++) {
        vec2 cloud = condensation(box_pos - ray * (front - (float(i) + 0.5) * stride));
        mass += cloud.x;
        lit_mass += cloud.x * cloud.y;
    }
    float light = lit_mass / max(mass, 0.0001);
    ALBEDO = mix(mix(col_dark, col_mid, smoothstep(0.14, 0.56, light)), col_light, smoothstep(0.48, 0.88, light));
    float life_fade = smoothstep(0.0, 0.09, age) * (1.0 - smoothstep(0.48, 1.0, age));
    ALPHA = (1.0 - exp(-2.8 * mass * stride)) * opacity * life_fade;
}
