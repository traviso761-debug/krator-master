shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, blend_add, depth_draw_never;
// Light drawn on a cylinder around the part of a weapon a zone marks (see QZWeaponWrap), or (on_mesh = 1) on a copy of the weapon's own mesh a little
// bigger than it, limited to that part.
// style 0: a glow that follows the outline, bright at the edge, with streaks of light running along it.
// style 1: streaks that curve and coil around the blade, like magic being drawn around it.
// style 2: crystals that stand out of the blade.
// style 3: fire: tongues of flame rising along the blade.

uniform int style : hint_range(0, 3) = 0;
// 1 = the shape is a copy of the weapon's mesh: it follows its exact outline, grows `shell` meters off it and shows only inside the zone's box.
uniform int on_mesh : hint_range(0, 1) = 0;
uniform float shell = 0.006;
uniform mat4 box_inv;  // the weapon's mesh space -> the zone box's space (meters)
uniform vec3 box_size = vec3(1.0);
uniform int box_axis = 2;
uniform float box_way = 1.0;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
// 0 = nothing, 1 = everywhere: it grows from the hilt to the tip.
uniform float amount : hint_range(0.0, 1.0) = 1.0;
uniform float flash = 0.0;
uniform float gain : hint_range(0.0, 4.0) = 1.0;
// How fast the light flows toward the tip.
uniform float flow = 1.0;
// How far the edge is torn by noise, in meters.
uniform float fuzz = 0.01;
// How tightly the glow hugs the edge: higher = a thinner rim.
uniform float rim_power : hint_range(0.5, 6.0) = 2.0;
// 0 = the glow is brightest at the silhouette (a clear outline); 1 = brightest facing you and fading smoothly toward the edge (no outline).
uniform float soft_edge : hint_range(0.0, 1.0) = 0.0;
// How many streaks of light run along one meter.
uniform float streaks = 1.5;
// Fire: how much cooler (redder) this layer is. An outer layer of fire is redder than the inner one.
uniform float heat_bias : hint_range(0.0, 1.0) = 0.0;

uniform vec3 col_core : source_color = vec3(1.0, 0.94, 0.7);
uniform vec3 col_yellow : source_color = vec3(1.0, 0.74, 0.2);
uniform vec3 col_orange : source_color = vec3(1.0, 0.4, 0.04);
uniform vec3 col_red : source_color = vec3(0.75, 0.12, 0.02);
uniform vec3 col_deep : source_color = vec3(0.12, 0.025, 0.012);

varying float v_len;
varying float v_u;
varying vec2 v_uv;
varying float v_mask;

void vertex() {
    vec3 sz = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
    // meters along the blade, and where along it (0 hilt .. 1 tip) this point is
    v_len = dot(sz, COLOR.rgb);
    v_u = COLOR.a;
    v_uv = UV;
    v_mask = 1.0;
    if (on_mesh == 1) {
        // where this point of the weapon is in the box, from its resting place (CUSTOM0), so the effect stays put on the weapon
        vec3 l = (box_inv * vec4(CUSTOM0.xyz, 1.0)).xyz;
        int ia = (box_axis + 1) % 3;
        int ib = (box_axis + 2) % 3;
        v_len = box_size[box_axis];
        v_u = 0.5 + box_way * l[box_axis] / box_size[box_axis];
        // the angle around the blade, in the box's proportions, so lines run on from one side of the blade to the other
        v_uv = vec2(atan(l[ib] / box_size[ib], l[ia] / box_size[ia]) / TAU + 0.5, v_u);
        vec3 h = box_size * 0.5;
        float inside = (1.0 - smoothstep(0.85, 1.0, abs(l[ia]) / h[ia])) * (1.0 - smoothstep(0.85, 1.0, abs(l[ib]) / h[ib]));
        float ends = smoothstep(0.0, 0.1, v_u) * (1.0 - smoothstep(0.9, 1.0, v_u));
        v_mask = inside * ends;
        float k = (sz.x + sz.y + sz.z) / 3.0;
        float n = textureLod(noise_tex, vec2(v_uv.x * 3.0, v_u * v_len * 1.4 - TIME * flow * 0.4), 0.0).r;
        VERTEX += NORMAL * (shell + (n - 0.4) * fuzz) / k;
    } else
    if (style == 0 || style == 3) {
        float speed = style == 3 ? 1.5 : 0.4;
        float n = textureLod(noise_tex, vec2(UV.x * 3.0, UV.y * v_len * 1.4 - TIME * flow * speed), 0.0).r;
        vec3 radial = NORMAL * (vec3(1.0) - COLOR.rgb);  // across the blade only
        vec3 phys = normalize(radial / max(sz, vec3(0.001)) + vec3(0.00001));  // the same direction in meters
        VERTEX += phys * (n - 0.4) * fuzz / max(sz, vec3(0.001));
    }
}

void fragment() {
    float reveal = 1.0 - smoothstep(amount * 1.15 - 0.12, amount * 1.15, v_u);
    vec3 nrm = normalize(NORMAL);
    float ndv = abs(dot(nrm, normalize(VIEW)));
    float along = v_uv.y * v_len;
    vec3 c;
    float a;
    if (style == 0) {
        float rim = mix(pow(1.0 - ndv, rim_power), 1.0 - pow(ndv, 0.7), soft_edge);
        float body = mix(0.14 + 0.86 * rim, pow(ndv, 0.8) * 0.9 + 0.1 * rim, soft_edge);
        float n1 = texture(noise_tex, vec2(v_uv.x * 2.0 + 0.3, along * streaks - TIME * flow)).r;
        float n2 = texture(noise_tex, vec2(v_uv.x * 5.0, along * streaks * 2.2 - TIME * flow * 1.7)).g;
        float streak = smoothstep(0.25, 0.75, mix(n1, n2, 0.4));
        a = body * (0.4 + 0.75 * streak) * smoothstep(0.0, 0.1, v_u);
        c = mix(col_core, col_yellow, smoothstep(0.0, 0.3, rim));
        c = mix(c, col_orange, smoothstep(0.25, 0.6, rim));
        c = mix(c, col_red, smoothstep(0.55, 0.95, rim));
        c = mix(c, col_yellow, streak * 0.3 * (1.0 - rim));
    } else if (style == 1) {
        // Three families of thin lines coil around the cylinder, some left-handed and some right-handed, bent by slow noise so they curve like drawn
        // magic, and each one comes and goes along its length.
        float warp = texture(noise_tex, vec2(v_uv.x, along * 0.9 - TIME * flow * 0.15)).r - 0.5;
        float lines = 0.0;
        float glow = 0.0;
        for (int i = 0; i < 3; i++) {
            float fi = float(i);
            float arms = 2.0 + fi;
            float twist = (1.4 + fi * 0.7) * (i % 2 == 0 ? 1.0 : -1.0) * streaks;
            float ph = v_uv.x * arms + along * twist + warp * (1.3 + fi * 0.4) - TIME * flow * (0.35 + fi * 0.2) + fi * 0.37;
            float d = abs(fract(ph) - 0.5) * 2.0;
            float come = smoothstep(0.35, 0.7, texture(noise_tex, vec2(along * 1.1 + fi * 3.1, v_uv.x * 2.0 + TIME * flow * 0.1)).g);
            lines += (1.0 - smoothstep(0.0, 0.14, d)) * come;
            glow += (1.0 - smoothstep(0.0, 0.5, d)) * come;
        }
        float rim = mix(pow(1.0 - ndv, 2.0), 0.0, soft_edge);
        a = (lines * 0.9 + glow * 0.18 + rim * 0.16) * smoothstep(0.0, 0.1, v_u);
        c = mix(col_orange, col_yellow, clamp(a, 0.0, 1.0));
        c = mix(c, col_core, smoothstep(0.6, 1.2, a));
    } else if (style == 3) {
        // Flame: tongues that rise along the blade. The cut-off rises toward the tip, so there is more fire at the hilt and the flames thin out.
        vec2 q = vec2(v_uv.x * 3.0, along * 1.6 - TIME * flow);
        float n1 = texture(noise_tex, q).r;
        float n2 = texture(noise_tex, q * vec2(2.3, 2.1) + vec2(0.4, 0.7) - vec2(0.0, TIME * flow * 0.6)).g;
        float f = n1 * 0.6 + n2 * 0.4;
        float cut = mix(0.3, 0.62, v_u);
        float tongue = smoothstep(cut, cut + 0.16, f);
        float hot = smoothstep(cut + 0.1, cut + 0.5, f);
        float rim = pow(1.0 - ndv, 1.4);
        a = tongue * (0.5 + 0.5 * rim) * smoothstep(0.0, 0.06, v_u);
        float heat = clamp(hot * 0.75 + (1.0 - v_u) * 0.3 - heat_bias, 0.0, 1.0);
        c = mix(col_red, col_orange, smoothstep(0.05, 0.4, heat));
        c = mix(c, col_yellow, smoothstep(0.35, 0.7, heat));
        c = mix(c, col_core, smoothstep(0.7, 1.0, heat));
    } else {
        float rim = pow(1.0 - ndv, 1.6);
        float lit = dot(nrm, normalize(vec3(-0.35, 0.6, 0.7))) * 0.5 + 0.5;
        c = mix(col_red, col_orange, lit);
        c = mix(c, col_yellow, smoothstep(0.55, 1.0, lit));
        c = mix(c, col_core, rim * 0.8);
        a = 0.35 + 0.65 * rim + 0.2 * lit;
    }
    ALBEDO = c * gain * (1.0 + flash);
    ALPHA = clamp(a, 0.0, 1.0) * reveal * v_mask;
}
