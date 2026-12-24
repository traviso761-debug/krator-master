shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;

uniform sampler2D turbulence : filter_linear_mipmap, repeat_enable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 col_light : source_color = vec3(0.63, 0.58, 0.56);
uniform vec3 col_mid : source_color = vec3(0.42, 0.37, 0.38);
uniform vec3 col_dark : source_color = vec3(0.23, 0.21, 0.25);
uniform vec3 col_rim : source_color = vec3(0.12, 0.10, 0.13);
uniform vec3 under_col : source_color = vec3(1.0, 0.48, 0.15);
uniform float growth = 0.5;
uniform float fade_in : hint_range(0.01, 0.3) = 0.16;
uniform float fade_start = 0.55;
uniform float soft_distance = 0.3;

varying float life;
varying flat float seed;
varying float particle_scale;

void vertex() {
    life = COLOR.r;
    seed = fract(float(INSTANCE_ID) * 0.618034);
    particle_scale = length(MODEL_MATRIX[0].xyz);
    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
        vec4(INV_VIEW_MATRIX[0].xyz * particle_scale, 0.0),
        vec4(INV_VIEW_MATRIX[1].xyz * length(MODEL_MATRIX[1].xyz), 0.0),
        vec4(INV_VIEW_MATRIX[2].xyz * length(MODEL_MATRIX[2].xyz), 0.0),
        MODEL_MATRIX[3]);
}

float puff_lobe(vec2 point, vec2 inverse_radius) {
    vec2 elliptical = point * inverse_radius;
    return 1.0 - dot(elliptical, elliptical);
}

void fragment() {
    vec2 uv = UV * 2.0 - 1.0;
    float angle = seed * TAU + (seed - 0.34) * life * 0.64;
    mat2 rotation = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
    float spread = smoothstep(0.0, 0.76, life);
    float radius = max(0.10, mix(growth * 0.8, 0.92, spread));
    vec2 p = rotation * uv / radius;
    vec2 flow = vec2(seed * 5.83, seed * 2.63 - life * 0.13);
    float billow = texture(turbulence, p * 0.26 + flow).r;
    vec2 fold_uv = p * 0.61 + flow * 0.75 + (billow - 0.5) * 0.21;
    float fold = texture(turbulence, fold_uv).r;
    float fine = texture(turbulence, p * 1.51 - flow * 0.63 + (fold - 0.5) * 0.13).r;
    float filament = billow * 0.52 + fold * 0.39 + fine * 0.09;

    // Overlap projected lobes and use their thickness to build up opacity through the puff.
    float core = puff_lobe(p, vec2(1.29, 1.19));
    float crest = puff_lobe(p - vec2(0.24, -0.32 - spread * 0.11), vec2(1.97, 1.91)) * 0.81;
    float side = puff_lobe(p - vec2(-0.37 - spread * 0.07, -0.07), vec2(1.94, 1.77)) * 0.78;
    float wake = puff_lobe(p - vec2(0.31 + spread * 0.07, 0.31), vec2(1.82, 1.96)) * 0.68;
    float hull = max(max(core, crest), max(side, wake));
    float cooling = smoothstep(fade_start, 1.0, life);
    float contour = hull + (filament - 0.5) * 0.64 - cooling * (0.20 - filament * 0.14);
    float thickness = smoothstep(-0.10, 0.88, contour);
    float density = thickness * mix(0.43, 1.0, smoothstep(0.18, 0.78, filament));
    float opacity = 1.0 - exp(-density * 2.28);
    float edge = 1.0 - smoothstep(0.82, 1.0, length(uv));
    float dissipation = smoothstep(fade_in * 0.0625, fade_in, life) * (1.0 - cooling);

    // Compare density toward the light to shade the folds from upper left to lower right.
    float toward_light = texture(turbulence, fold_uv + rotation * vec2(-0.075, -0.105)).r;
    float relief = (fold - toward_light) * 0.57 + (fine - 0.5) * 0.05;
    float shade = clamp(0.44 + dot(uv / radius, vec2(-0.24, -0.39)) + thickness * 0.17 + relief, 0.0, 1.0);
    vec3 color = mix(col_rim, col_dark, smoothstep(0.0, 0.40, shade));
    color = mix(color, col_mid, smoothstep(0.26, 0.66, shade));
    color = mix(color, col_light, smoothstep(0.50, 0.96, shade));
    // Young smoke is lit from inside by the fireball: the glow covers the whole puff and cools with age.
    color += under_col * pow(1.0 - life, 2.2) * mix(0.45, 1.0, smoothstep(0.08, 0.79, uv.y)) * density * 0.40;

    float depth = texture(scene_depth, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    depth = depth * 2.0 - 1.0;
#endif
    vec4 occluder = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
    float separation = VERTEX.z - occluder.z / occluder.w;
    float intersection = smoothstep(0.0, max(0.001, soft_distance * particle_scale), separation);
    ALBEDO = color;
    ALPHA = opacity * edge * dissipation * intersection * smoothstep(0.05, 0.40, -VERTEX.z) * 0.76;
}
