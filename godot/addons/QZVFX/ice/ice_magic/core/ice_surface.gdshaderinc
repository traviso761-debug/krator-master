// Shared look and math of the ice: lit, refractive, fractured inside, frosted outside.
// A shader that includes this writes a vertex() that sets obj_pos, hgt, vanish and flare.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D fracture_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : filter_linear_mipmap, repeat_enable;

instance uniform int detail = 2;  // quality: 0 = Low ... 3 = Ultra
instance uniform float t = 1.0;  // seconds since the cast
instance uniform float t_end = 1e9;  // when the spell is released
uniform vec3 col_core : source_color = vec3(0.93, 0.99, 1.0);
uniform vec3 col_ice : source_color = vec3(0.42, 0.78, 1.0);
uniform vec3 col_deep : source_color = vec3(0.04, 0.13, 0.36);
uniform float frost_amount : hint_range(0.0, 1.0) = 0.45;
uniform float alpha_base : hint_range(0.0, 1.0) = 1.0;
uniform float refraction : hint_range(0.0, 0.2) = 0.07;
uniform float facet_contrast : hint_range(0.0, 1.0) = 0.6;  // how differently each cut face is shaded
uniform float glint : hint_range(0.0, 3.0) = 1.0;  // flashes on the faces that catch the light

varying vec3 obj_pos;  // meters, fixed to the crystal
varying float hgt;  // 0 = foot, 1 = tip
varying float vanish;  // 0 = whole, above 1 = gone
varying float flare;  // extra light

float hash11(float p) {
    return fract(sin(p * 127.1 + 31.7) * 43758.5453);
}

float ease_out_back(float x) {
    float g = x - 1.0;
    return 1.0 + 2.7 * g * g * g + 1.7 * g * g;
}

vec3 spin_axis(vec3 v, vec3 axis, float a) {
    return v * cos(a) + cross(axis, v) * sin(a) + axis * dot(axis, v) * (1.0 - cos(a));
}

// Breaks the piece around `center` away: it flies out, tumbles, shrinks and falls along `down`.
// `key` is the piece's resting position: one that moves would reroll its direction every frame.
vec3 shatter(vec3 v, vec3 center, vec3 key, float age, float seed, float force, vec3 down) {
    if (age <= 0.0) {
        return v;
    }
    float k = seed + dot(key, vec3(12.9, 7.2, 3.7));
    vec3 r = vec3(hash11(k), hash11(k + 1.7), hash11(k + 4.1)) - 0.5;
    vec3 dir = normalize(center * vec3(1.0, 0.3, 1.0) + r * 0.6 + vec3(0.0, 0.3, 0.0));
    vec3 piece = spin_axis(v - center, normalize(r + 0.001), age * (1.0 + 2.0 * hash11(k + 2.3)));
    return center + piece * max(1.0 - age * 0.75, 0.0) + dir * force * 0.65 * (1.0 - exp(-age * 3.0)) * (0.7 + 0.6 * hash11(k + 8.0)) + down * 4.0 * age * age;
}

float triplanar(vec3 p, vec3 w) {
    return texture(fracture_tex, p.zy).r * w.x + texture(fracture_tex, p.xz).r * w.y + texture(fracture_tex, p.xy).r * w.z;
}

void fragment() {
    vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
    if (dot(n, VIEW) < 0.0) {
        n = -n;
    }
    vec3 w = abs(normalize(cross(dFdx(obj_pos), dFdy(obj_pos)) + 1e-6));
    w /= w.x + w.y + w.z;
    float surface = triplanar(obj_pos * 1.3, w);
    float edge = 0.0;
    if (vanish > 0.0) {
        float keep = surface * 0.75 + 0.25 * texture(fracture_tex, obj_pos.xy * 3.0).r;
        if (keep < vanish) {
            discard;
        }
        edge = (1.0 - smoothstep(vanish, vanish + 0.1, keep)) * smoothstep(0.0, 0.1, vanish);
    }
    vec3 bump = texture(normal_tex, obj_pos.zy * 1.7).rgb * w.x + texture(normal_tex, obj_pos.xz * 1.7).rgb * w.y + texture(normal_tex, obj_pos.xy * 1.7).rgb * w.z;
    if (detail >= 1) {
        n = normalize(n + vec3(bump.xy * 2.0 - 1.0, 0.0) * 0.24);
    }

    // fractures at two depths, shifted by the view so they sit inside
    vec3 into = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
    float inner = 0.0;
    float deep = 0.0;
    if (detail >= 1) {
        inner = 1.0 - smoothstep(0.0, 0.13, triplanar((obj_pos - into * 0.09) * 0.9, w));
    }
    if (detail >= 2) {
        deep = 1.0 - smoothstep(0.0, 0.2, triplanar((obj_pos - into * 0.24) * 0.6, w));
    }

    float ndv = clamp(dot(n, VIEW), 0.0, 1.0);
    float fres = pow(1.0 - ndv, 3.0);
    float frost = smoothstep(0.55, 0.95, surface + (1.0 - hgt) * 0.6) * frost_amount;
    vec2 offset = n.xy * refraction / max(-VERTEX.z * 0.25, 1.0);
    // one shade per cut face, so the shape of the crystal reads
    vec3 face = normalize(cross(dFdx(obj_pos), dFdy(obj_pos)) + 1e-6);
    float tone = 0.5 + 0.5 * sin(dot(face, vec3(5.1, 3.7, 4.3)));
    float shade = mix(1.0, 0.35 + 1.3 * tone, facet_contrast);
    // dark saturated foot, bright tip
    vec3 body = mix(col_deep, col_ice, smoothstep(0.05, 1.0, hgt * 0.75 + (1.0 - ndv) * 0.35));
    body = mix(body, col_core, smoothstep(0.72, 1.0, hgt) * 0.4);
    vec3 behind = body;
    if (detail >= 1) {
        behind = textureLod(screen_tex, SCREEN_UV + offset, 0.5 + frost * 3.0).rgb;
    }
    float glitter = 0.0;
    if (detail >= 3) {
        // color fringes and tiny facets that catch the light
        behind.r = textureLod(screen_tex, SCREEN_UV + offset * 1.35, 0.5 + frost * 3.0).r;
        behind.b = textureLod(screen_tex, SCREEN_UV + offset * 0.65, 0.5 + frost * 3.0).b;
        vec3 cell = floor(obj_pos * 38.0);
        float grain = fract(sin(dot(cell, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
        glitter = step(0.97, grain) * pow(abs(sin(grain * 90.0 + dot(VIEW, n) * 22.0)), 12.0) * 2.0;
    }

    // two imagined lights in the world: whole faces flash as the camera or the ice turns
    vec3 bounce = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz;
    float key = pow(max(dot(bounce, vec3(0.41, 0.82, -0.41)), 0.0), 14.0);
    float fill = pow(max(dot(bounce, vec3(-0.75, 0.25, 0.61)), 0.0), 8.0);
    // thick middles soak up light, thin rims let it through
    vec3 through = behind * mix(col_ice, col_deep * 2.0, ndv * 0.6) * 0.65;
    float pulse = 0.75 + 0.25 * sin(t * 2.6 - hgt * 7.0);  // cold light moving inside the cracks
    vec3 cracks = mix(col_ice, col_core, 0.4) * inner * 0.55 * pulse + col_ice * deep * 0.25;

    ALBEDO = mix(col_deep * 0.6, col_core * 0.8, frost);
    NORMAL = n;
    ROUGHNESS = mix(0.04, 0.55, frost);
    SPECULAR = 0.75;
    BACKLIGHT = col_ice * 0.5;
    EMISSION = ((through + body * 0.5) * shade + cracks) * (1.0 - frost * 0.65)
            + col_ice * fres * 0.7 + col_core * pow(fres, 3.0) * 0.8 + (col_core * key + col_ice * fill * 0.55) * glint
            + col_core * (edge * 2.5 + flare + glitter) + col_ice * flare;
    ALPHA = clamp(mix(alpha_base, 1.0, fres) + frost * 0.3 + edge + flare, 0.0, 1.0);
}
