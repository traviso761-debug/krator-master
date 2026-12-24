shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Smooth column of light on an open CylinderMesh of radius 1 and height 1 that the effect scales
// (qz_portal_part.gd): a beam-up, a waypoint, a summoning pillar.

uniform sampler2D noise_tex : filter_linear, repeat_enable;

// Not used by the smooth version (kept so a scene of either style has the same parameters).
uniform float pixel_world = 0.01;
instance uniform float qz_size = 1.0;  // set from the effect's scale
// Share of the height (0..1) over which the column thins out (the rest of the time it is dense).
uniform float thin : hint_range(0.0, 1.0) = 0.6;
// Brightness (HDR).
uniform float gain : hint_range(0.0, 6.0) = 2.4;

uniform vec3 col_core : source_color = vec3(1.0, 1.0, 0.85);
uniform vec3 col_main : source_color = vec3(1.0, 0.8, 0.25);
uniform vec3 col_dark : source_color = vec3(0.6, 0.35, 0.1);
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

instance uniform float progress = 1.0;
instance uniform float fade = 0.0;
instance uniform float flash = 0.0;

// 0 where the scene is at the same depth as this pixel, 1 when it is `dist` meters (or more) behind it
float soft(vec2 suv, float vz, mat4 ip, float dist) {
    float zs = texture(depth_tex, suv).r;
    if (zs <= 0.00001) {
        return 1.0;
    }
    vec4 sv = ip * vec4(suv * 2.0 - 1.0, zs, 1.0);
    return clamp((-sv.z / sv.w + vz) / dist, 0.0, 1.0);
}

varying vec3 opos;
varying vec3 sc;
varying vec3 wnorm;

void vertex() {
    opos = VERTEX;
    sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
    wnorm = normalize((MODELVIEW_MATRIX * vec4(VERTEX.x, 0.0, VERTEX.z, 0.0)).xyz);  // view space, like VIEW
}

void fragment() {
    float H = sc.y;
    float h01 = clamp(opos.y + 0.5, 0.0, 1.0);
    float ang = atan(opos.z, opos.x) / 6.28318 + 0.5;
    float circ = 6.28318 * sc.x;
    // how much this wall faces you: 1 in the middle of the tube as you see it, 0 at its sides
    float face = abs(dot(normalize(wnorm), normalize(VIEW)));
    float body = pow(face, 1.6);
    // wisps that stream up the wall, each column at its own speed
    float col = floor(ang * max(floor(circ * 6.0), 12.0));
    float sp = 0.5 + 0.9 * fract(col * 0.618);
    float w1 = texture(noise_tex, vec2(ang * 3.0 + col * 0.13, h01 * H * 0.25 - TIME * sp * 0.6)).r;
    float w2 = texture(noise_tex, vec2(ang * 7.0 + 0.3, h01 * H * 0.5 - TIME * 1.3)).r;
    float wisps = 0.55 + 0.7 * smoothstep(0.35, 0.85, w1) + 0.35 * smoothstep(0.5, 0.9, w2);
    // dense at the bottom, thinning toward the top
    float dens = mix(1.0, 1.0 - h01, thin);
    dens = pow(max(dens, 0.0), 1.2);
    float base = exp(-h01 * H * 5.0) * 1.2;  // a bright ring where the column touches the ground
    float top = 1.0 - smoothstep(0.82, 1.0, h01);
    // the column rises from the ground
    float rise = 1.0 - smoothstep(progress - 0.12, progress, h01);
    rise *= step(0.001, progress);
    // dissolve
    float n = texture(noise_tex, vec2(ang * 4.0, h01 * H * 0.3 + 0.2)).r;
    float dis = fade <= 0.001 ? 1.0 : 1.0 - smoothstep(0.0, 0.3, fade * 1.25 - n * 0.5);
    float a = body * (dens * wisps * 0.8 + base) * top * rise * dis;
    float t = clamp(h01 * 0.9 + (1.0 - face) * 0.5, 0.0, 1.0);
    vec3 c = mix(col_core, col_main, smoothstep(0.0, 0.45, t));
    c = mix(c, col_dark, smoothstep(0.5, 1.0, t));
    c = mix(c, col_core, clamp(flash, 0.0, 1.0));
    ALBEDO = c * gain * (1.0 + flash);
    ALPHA = clamp(a, 0.0, 1.0) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.4);
}
