shader_type spatial;
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
// A volume of fire. The mesh is a box (x and z from -1 to 1, y from 0 to 1) and every pixel marches through
// it, so the flame has real depth from every side, above and inside included. The node's scale is its size.
// Moving 3D noise bends the flame and carves it into tongues that lick away and tear off.

uniform sampler3D flame_noise : filter_linear, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

// 0 = a flame that rises, 1 = a jet that widens away from its nozzle, 2 = a ball of fire
uniform int shape : hint_range(0, 2) = 0;
// noise repeats per box unit along x, y and z
uniform vec3 tiles = vec3(0.36, 0.5, 0.36);
// how fast the fire flows along y (noise repeats per second)
uniform float rise = 0.45;
// 0 = a calm candle flame, 1 = a wild fire
uniform float wild : hint_range(0.0, 1.0) = 1.0;
// 1 = comes to a point, 0 = a wide sheet of tongues (walls)
uniform float taper : hint_range(0.0, 1.0) = 1.0;
// above 0 the flame is a ring: this is the ring's radius in box units
uniform float hollow : hint_range(0.0, 0.9) = 0.0;
uniform float variation = 0.0;
// how solid the flame is
uniform float thickness : hint_range(1.0, 40.0) = 4.5;
// how far the hot core goes over full brightness (this is what blooms)
uniform float heat_glow : hint_range(0.0, 5.0) = 1.35;

// set by the effect while it runs (the quality settings choose steps and detail)
uniform float burn : hint_range(0.0, 1.0) = 0.0;
uniform float phase = 0.0;
uniform float flame_speed = 1.0;
uniform int steps : hint_range(8, 64) = 36;
uniform bool detail = true;

uniform vec3 col_core : source_color = vec3(1.0, 0.96, 0.72);
uniform vec3 col_yellow : source_color = vec3(1.0, 0.82, 0.25);
uniform vec3 col_orange : source_color = vec3(1.0, 0.54, 0.12);
uniform vec3 col_red : source_color = vec3(0.88, 0.23, 0.12);
uniform vec3 col_deep : source_color = vec3(0.54, 0.11, 0.15);

varying flat mat4 view_to_box;
varying flat float half_width;
varying flat vec2 squash;  // keeps the bending the same size in meters on a box that is wider than deep

void vertex() {
    VERTEX.y += 0.5;  // the box stands on its node
    view_to_box = inverse(MODEL_MATRIX) * INV_VIEW_MATRIX;
    vec2 sides = max(vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[2].xyz)), vec2(0.0001));
    half_width = min(sides.x, sides.y);
    squash = half_width / sides;
}

void fragment() {
    if (burn <= 0.001) {
        discard;
    }
    // the ray through this pixel, in the box's own space; distances stay in meters
    bool ortho = PROJECTION_MATRIX[3][3] > 0.5;
    vec3 origin = ortho ? vec3(VERTEX.xy, 0.0) : vec3(0.0);
    vec3 way = ortho ? vec3(0.0, 0.0, -1.0) : normalize(VERTEX);
    vec3 ro = (view_to_box * vec4(origin, 1.0)).xyz;
    vec3 rd = (view_to_box * vec4(way, 0.0)).xyz;
    rd = mix(rd, vec3(0.00001), lessThan(abs(rd), vec3(0.00001)));
    vec3 ta = (vec3(-1.0, 0.0, -1.0) - ro) / rd;
    vec3 tb = (vec3(1.0, 1.0, 1.0) - ro) / rd;
    vec3 near_t = min(ta, tb);
    vec3 far_t = max(ta, tb);
    float t0 = max(max(near_t.x, near_t.y), max(near_t.z, 0.0));
    float t1 = min(min(far_t.x, far_t.y), far_t.z);
    // stop at whatever solid thing is inside the flame
    float zs = texture(depth_tex, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    zs = zs * 2.0 - 1.0;
#endif
    vec4 hit = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, zs, 1.0);
    if (abs(hit.w) > 0.000001) {
        t1 = min(t1, dot(hit.xyz / hit.w - origin, way));
    }
    if (t1 <= t0) {
        discard;
    }

    float dt = (t1 - t0) / float(steps);
    // a fixed grain hides the sample slices (it never moves, so nothing shimmers)
    float grain = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
    float flow = (TIME * flame_speed + phase) * rise;
    vec3 shift = vec3(variation, variation * 2.7 + phase * 0.13, variation * 1.9);
    float grow = mix(0.3, 1.0, burn);  // grows out of its base as it catches
    float ring = 1.0 / (1.0 - hollow);
    vec3 sum = vec3(0.0);
    float cover = 0.0;
    for (int i = 0; i < steps; i++) {
        vec3 p = ro + rd * (t0 + dt * (float(i) + grain));
        float y = shape == 2 ? p.y : p.y / grow;
        if (y >= 1.0) {
            continue;
        }
        // the outline without noise: how wide, how strong, and how far the noise may push it
        float width;
        float lift;
        float reach;
        float sway;
        if (shape == 2) {
            width = 0.72 * grow;
            lift = 0.2;
            reach = 0.95;
            sway = 0.22;
        } else if (shape == 1) {
            width = mix(0.1, 0.72, pow(max(y, 0.0), 0.6));
            lift = 0.2 - y * y * 0.75;
            reach = 0.35 + 1.9 * y;
            sway = 0.45 * y * wild;
        } else {
            width = mix(0.7, 0.68 * pow(1.0 - max(y, 0.0), 0.55) + 0.04, taper) * sqrt(clamp(y * 3.5 + 0.15, 0.0, 1.0));
            // the second part ends the tongues by themselves, below the top of the box
            lift = 0.16 - y * y * 0.5 - 0.85 * wild * smoothstep(0.5, 1.0, y);
            reach = 0.5 + 2.2 * y;
            sway = 0.8 * y * wild;
        }
        reach *= mix(0.25, 1.0, wild);
        vec3 flat_p = vec3(p.x, shape == 2 ? (p.y - 0.5) * 2.0 : 0.0, p.z);
        float r = length(flat_p);
        if (hollow > 0.0) {
            r = abs(r - hollow) * ring;
        }
        // empty space: even the strongest noise could not put fire here
        if ((1.0 - (r - 0.6 * sway * ring) / width) * 0.8 + lift + 0.45 * reach < 0.0) {
            continue;
        }
        vec3 q = p * tiles + shift;
        vec3 bend = vec3(0.0);
        if (detail) {
            bend = texture(flame_noise, q * 0.5 - vec3(0.0, flow * 0.55, 0.0)).rgb - 0.5;
        }
        vec2 n2 = texture(flame_noise, q + bend * 0.22 - vec3(0.0, flow, 0.0)).rg;
        float n = n2.r * 0.62 + n2.g * 0.38 - 0.5;
        flat_p.xz += bend.rb * sway * squash;
        r = length(flat_p);
        if (hollow > 0.0) {
            r = abs(r - hollow) * ring;
        }
        float f = min(1.0 - r / width, 1.0) * 0.8 + lift + n * reach;
        float density = smoothstep(0.02, 0.36, f) * (1.0 - smoothstep(0.82, 1.0, max(abs(p.x), abs(p.z))));
        if (shape == 2) {
            density *= smoothstep(0.0, 0.1, p.y) * (1.0 - smoothstep(0.9, 1.0, p.y));
        } else {
            density *= smoothstep(0.0, shape == 1 ? 0.025 : 0.09, p.y) * (1.0 - smoothstep(shape == 1 ? 0.84 : 0.76, 1.0, y));
        }
        if (density <= 0.002) {
            continue;
        }
        float h = clamp(f * 0.87 + (shape == 2 ? 0.25 : (1.0 - y) * 0.5) - 0.22 + n * 0.35, 0.0, 1.0);
        vec3 c = col_deep;
        c = mix(c, col_red, smoothstep(0.02, 0.24, h));
        c = mix(c, col_orange, smoothstep(0.24, 0.5, h));
        c = mix(c, col_yellow, smoothstep(0.52, 0.76, h));
        c = mix(c, col_core, smoothstep(0.76, 0.96, h));
        c *= 0.85 + 0.25 * h + heat_glow * smoothstep(0.55, 1.0, h);
        float a = 1.0 - exp(-density * thickness * dt / half_width);
        sum += (1.0 - cover) * c * a;
        cover += (1.0 - cover) * a * mix(0.75, 0.4, h);  // the hot parts glow through, the cooler ones hide what is behind
        if (cover > 0.97) {
            break;
        }
    }
    float show = smoothstep(0.0, 0.3, burn);
    ALBEDO = sum * show;
    ALPHA = cover * show;
}
