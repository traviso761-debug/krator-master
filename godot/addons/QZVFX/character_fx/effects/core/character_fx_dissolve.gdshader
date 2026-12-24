shader_type spatial;
render_mode blend_mix, cull_disabled, diffuse_burley, specular_schlick_ggx;
// A model that dissolves away (or materializes).

#include "character_fx_common.gdshaderinc"

uniform int style : hint_range(0, 4) = 0;
uniform vec3 albedo : source_color = vec3(0.6);
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float roughness : hint_range(0.0, 1.0) = 0.7;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
// How much the cut follows height (1) rather than noise (0), and its direction.
uniform float grad : hint_range(0.0, 1.0) = 0.7;
uniform bool from_bottom = true;
uniform float edge_w : hint_range(0.02, 0.4) = 0.1;
uniform float pre_w : hint_range(0.02, 0.6) = 0.22;
uniform float glow = 4.0;
// Size of a voxel (digital) or a facet (frost shatter), in meters.
uniform float cell = 0.07;

float random_of(sampler2D t, vec3 id) {
    return texelFetch(t, ivec2(int(id.x) * 7 + int(id.z) * 61, int(id.y) * 13 + int(id.z) * 29) & ivec2(255), 0).a;
}

void vertex() {
    BODY_VARYINGS
    if (style == 2 || style == 3) {
        // pieces near the front come loose and drift off
        float h = (world_pos.y - base_y) / max(height, 0.01);
        h = from_bottom ? h : 1.0 - h;
        float r = random_of(surface_tex, floor(rest_pos / cell));
        float d = mix(r, clamp(h, 0.0, 1.0), grad) * (1.0 - edge_w);
        float cut = amount * (1.0 + edge_w) - edge_w * 0.5;
        float near = (1.0 - smoothstep(0.0, edge_w + pre_w * 0.5, d - cut)) * step(0.001, amount);
        VERTEX += NORMAL * near * near * r * (style == 2 ? 0.09 : 0.045) / unit_scale;
    }
}

void fragment() {
    vec3 p = rest_pos;
    float t = TIME;
    float h = clamp((world_pos.y - base_y) / max(height, 0.01), 0.0, 1.0);
    h = from_bottom ? h : 1.0 - h;
    vec4 a = tri(surface_tex, p * 1.5, rest_nrm);
    vec4 b = tri(surface_tex, p * 4.2 + 0.21, rest_nrm);
    vec3 id = floor((p + (style == 3 ? (vec3(a.r, b.r, a.a) - 0.5) * cell : vec3(0.0))) / cell);
    float rnd = style == 2 || style == 3 ? random_of(surface_tex, id) : clamp(a.r * 0.75 + b.r * 0.25, 0.0, 1.0);
    float jag = 0.0;
    if (style == 0) {
        jag = (tri(surface_tex, p * 3.0 + vec3(0.0, -t * 0.45, 0.0), rest_nrm).r - 0.5) * 0.09;
    } else if (style == 1) {
        jag = sin(p.x * 11.0 + t * 3.0) * sin(p.z * 9.0 - t * 2.2) * 0.025;
    }
    float d = (mix(rnd, h, grad) + jag) * (1.0 - edge_w);
    float cut = amount * (1.0 + edge_w) - edge_w * 0.5;
    if (amount > 0.001 && (d < cut || amount > 0.999)) {
        discard;
    }
    float on = smoothstep(0.0, 0.04, amount);
    float k = clamp((d - cut) / edge_w, 0.0, 1.0);  // 0 at the cut, 1 where the edge ends
    float edge = (1.0 - k) * on;
    float pre = (1.0 - clamp((d - cut - edge_w) / pre_w, 0.0, 1.0)) * on;

    vec3 base = albedo * texture(albedo_tex, UV * uv_scale + uv_offset).rgb;
    float rough = roughness;
    float metal = metallic;
    vec3 emit = vec3(0.0);
    vec3 hot = mix(col_core, col_yellow, smoothstep(0.0, 0.3, k));
    hot = mix(hot, col_orange, smoothstep(0.25, 0.65, k));
    hot = mix(hot, col_red, smoothstep(0.6, 1.0, k));
    NORMAL_MAP = texture(normal_tex, UV * uv_scale + uv_offset).rgb;
    vec3 g = abs(fract(p / cell) - 0.5) * 2.0;  // 1 on a voxel border
    float grid = smoothstep(0.82, 0.96, max(max(g.x * (1.0 - abs(rest_nrm.x)), g.y * (1.0 - abs(rest_nrm.y))), g.z * (1.0 - abs(rest_nrm.z))));
    if (style == 0) {
        float flick = tri(surface_tex, p * 2.2 + vec3(0.0, -t * 0.35, 0.0), rest_nrm).r;
        base = mix(base, col_deep * 0.25, smoothstep(0.0, 0.75, pre));
        rough = mix(rough, 0.95, pre);
        metal *= 1.0 - pre;
        float crack = 1.0 - smoothstep(0.0, 0.13, a.b);
        emit += mix(col_red, col_orange, flick) * crack * pre * pre * (0.6 + 3.0 * flick);
        emit += col_yellow * smoothstep(0.88, 0.97, b.a * (0.6 + flick)) * pre * 3.0;
    } else if (style == 1) {
        vec4 r = tri(surface_tex, p * 2.4 + vec3(0.0, -t * 0.12, 0.0), rest_nrm);
        float lattice = 1.0 - smoothstep(0.0, 0.07, r.b);
        float twinkle = smoothstep(0.8, 0.95, tri(surface_tex, p * 6.0 + vec3(t * 0.3), rest_nrm).a);
        base = mix(base, col_deep, pre * 0.8);
        emit += col_orange * lattice * pre * pre * 3.2 + col_core * twinkle * pre * 3.0 + col_red * pre * pre * 0.7;
    } else if (style == 2) {
        float blink = random_of(surface_tex, id + floor(t * 11.0));
        base = mix(base, col_deep, pre * 0.7);
        emit += col_orange * grid * pre * 2.6 + col_core * step(0.93, blink) * pre * 3.0;
        emit += col_yellow * pow(0.5 + 0.5 * sin(world_pos.y * 90.0 - t * 14.0), 4.0) * pre * pre * 0.9;
    } else if (style == 3) {
        float frost = smoothstep(0.0, 0.55, pre);
        float seam = 1.0 - smoothstep(0.0, 0.1, a.b);
        base = mix(base, mix(col_orange, col_core, b.a * 0.8), frost * 0.9);
        rough = mix(rough, 0.12 + 0.4 * b.r, frost);
        emit += col_core * (seam * frost * 1.3 + smoothstep(0.82, 0.95, b.a) * frost * 1.5);
        emit += col_orange * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * frost;
    } else {
        float scan = pow(0.5 + 0.5 * sin(world_pos.y * 60.0 - t * 9.0), 6.0);
        float lines = max(grid, scan);
        base = mix(base, col_deep, pre * 0.75);
        emit += mix(col_orange, col_core, scan) * lines * pre * 2.2;
        emit += col_yellow * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0) * pre * 2.0;
    }
    emit += hot * smoothstep(0.0, 0.6, edge) * glow;
    base *= 1.0 - smoothstep(0.1, 0.6, edge);
    if (!FRONT_FACING) {  // the inside of the model seen through the holes: a dim glow
        base = vec3(0.0);
        emit = mix(col_deep, col_red, 0.5 + 0.5 * pre) * on * 1.4 + hot * edge * glow;
        rough = 1.0;
    }
    ALBEDO = base;
    ROUGHNESS = rough;
    METALLIC = metal;
    EMISSION = emit + col_core * flash * 2.0;
}
