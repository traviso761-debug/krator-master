shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
// An energy shield around a character: a bright edge, a honeycomb that lights up in waves, flowing energy, a
// glowing line where it meets the floor or the body, and a ripple from the point of a hit (pulse(point)).

uniform sampler2D surface_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float flash = 0.0;
uniform vec3 hit_dir = vec3(0.0, 0.3, 1.0);
// Honeycomb cells across the sphere.
uniform float cells = 7.0;
uniform float gain = 1.5;
uniform vec3 col_core : source_color = vec3(0.92, 0.99, 1.0);
uniform vec3 col_yellow : source_color = vec3(0.66, 0.9, 1.0);
uniform vec3 col_orange : source_color = vec3(0.3, 0.68, 0.98);
uniform vec3 col_red : source_color = vec3(0.14, 0.4, 0.78);
uniform vec3 col_deep : source_color = vec3(0.05, 0.14, 0.36);

varying vec3 dir;

// x = 0 at a cell center, 1 on its border; y = a random value per cell
vec2 honeycomb(vec2 p) {
    vec2 s = vec2(1.0, 1.7320508);
    vec2 a = mod(p, s) - s * 0.5;
    vec2 b = mod(p - s * 0.5, s) - s * 0.5;
    vec2 g = dot(a, a) < dot(b, b) ? a : b;
    vec2 q = abs(g);
    vec2 id = p - g;
    return vec2(max(q.x, dot(q, normalize(s))) * 2.0, fract(sin(dot(floor(id * 2.0 + 0.5), vec2(12.99, 78.23))) * 43758.5));
}

void vertex() {
    dir = normalize(VERTEX);
    float ang = acos(clamp(dot(dir, normalize(hit_dir)), -1.0, 1.0));
    float ring = exp(-pow((ang - (1.0 - flash) * 3.4) * 4.0, 2.0)) * flash;
    VERTEX += dir * (ring * 0.05 + sin(TIME * 2.0 + dir.y * 9.0) * 0.004);
}

void fragment() {
    vec3 w = pow(abs(dir), vec3(6.0));
    w /= w.x + w.y + w.z;
    vec2 hx = honeycomb(dir.zy * cells);
    vec2 hy = honeycomb(dir.xz * cells);
    vec2 hz = honeycomb(dir.xy * cells);
    vec2 hc = hx * w.x + hy * w.y + hz * w.z;
    float line = smoothstep(0.82, 0.98, hc.x);
    float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.4);
    float flow = texture(surface_tex, vec2(dir.x + dir.z * 0.6, dir.y * 0.8 - TIME * 0.17) * 0.9).r * texture(surface_tex, vec2(dir.z - dir.x * 0.4 + TIME * 0.09, dir.y * 1.4) * 0.8).r;
    float sweep = pow(max(1.0 - abs(fract(dir.y * 0.4 - TIME * 0.32) - 0.5) * 5.0, 0.0), 2.0);
    float lit = smoothstep(0.65, 1.0, sin(TIME * 1.6 + hc.y * 40.0)) * (1.0 - smoothstep(0.7, 0.95, hc.x));

    float z = texture(depth_tex, SCREEN_UV).r;
    vec4 s = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
    float gap = -s.z / s.w + VERTEX.z;
    float touch = (1.0 - smoothstep(0.0, 0.16, gap)) * step(0.00001, z);

    float ang = acos(clamp(dot(dir, normalize(hit_dir)), -1.0, 1.0));
    float ring = exp(-pow((ang - (1.0 - flash) * 3.4) * 4.0, 2.0)) * flash;
    float spot = exp(-ang * ang * 5.0) * flash;

    // it builds itself from the bottom up
    float n = texture(surface_tex, dir.xz * 0.8 + dir.y * 0.4).r;
    float build = amount * 2.5 - 1.25;
    float h = dir.y + (n - 0.5) * 0.5;
    float shown = 1.0 - smoothstep(build - 0.05, build + 0.05, h);
    float front = shown * smoothstep(build - 0.22, build, h) * (1.0 - step(0.999, amount));

    float back = FRONT_FACING ? 1.0 : 0.35;
    float body = rim * 0.9 + line * (0.07 + sweep * 0.55 + flow * 0.5 + rim * 0.5) + flow * 0.14 + lit * 0.16;
    vec3 c = mix(col_red, col_orange, clamp(rim + line, 0.0, 1.0));
    c = mix(c, col_yellow, clamp(sweep * line + rim * rim, 0.0, 1.0));
    ALBEDO = (c * body + col_core * (touch * 1.1 + ring * (0.8 + line * 2.0) + spot * (0.6 + line) + front * 1.6) + col_orange * flash * 0.12) * gain * back;
    ALPHA = shown;
}
