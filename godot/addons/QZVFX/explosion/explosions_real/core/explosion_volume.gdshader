shader_type spatial;
render_mode unshaded, cull_front, depth_test_disabled, depth_draw_never, fog_disabled;

uniform sampler3D turbulence_volume : filter_linear, repeat_enable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 col_core : source_color = vec3(1.0, 0.98, 0.85);
uniform vec3 col_yellow : source_color = vec3(1.0, 0.88, 0.35);
uniform vec3 col_orange : source_color = vec3(1.0, 0.55, 0.15);
uniform vec3 col_red : source_color = vec3(0.78, 0.20, 0.12);
uniform vec3 col_deep : source_color = vec3(0.28, 0.10, 0.10);
uniform vec3 under_col : source_color = vec3(1.0, 0.47, 0.14);
uniform vec3 ash_dark : source_color = vec3(0.035, 0.027, 0.025);
uniform vec3 ash_light : source_color = vec3(0.40, 0.357, 0.315);
uniform int profile : hint_enum("Fireball", "Cluster", "Fire plume", "Smoke plume") = 0;
uniform float growth_share : hint_range(0.1, 0.9) = 0.36;
uniform int march_samples : hint_range(8, 20) = 14;
uniform float heat_bias = 0.48;
uniform float breakup = 0.28;
uniform float phase = 0.0;

instance uniform float progress = 0.0;
instance uniform float fade = 0.0;

varying flat mat4 view_to_local;

void vertex() {
    view_to_local = inverse(MODEL_MATRIX) * INV_VIEW_MATRIX;
}

float rising_plume(vec3 position, float age, float height, float reach, float tail, bool smoke_only) {
    float along = height / reach;
    float roll = along * 7.4 - age * 8.5 + phase;
    float lean = smoothstep(0.0, 0.94, along) * mix(0.09, 0.26, age);
    vec2 bend = vec2(sin(roll * 0.59), cos(roll * 0.72 + 1.0)) * lean;
    vec2 transverse = position.xz - bend;
    float taper = mix(0.57, smoke_only ? 0.31 : 0.17, smoothstep(0.12, 1.01, along));
    float rolling_width = taper * (0.82 + 0.17 * sin(roll) + 0.10 * cos(roll * 1.76));
    float core = 0.64 - length(transverse * vec2(1.0, 0.90)) / max(rolling_width, 0.11);

    float burst_phase = smoothstep(0.10, 0.81, age);
    vec2 throw_side = vec2(cos(phase + age * 2.5), sin(phase + age * 2.5));
    vec2 first = transverse - throw_side * mix(0.14, 0.39, burst_phase);
    vec2 second = transverse + vec2(throw_side.y, -throw_side.x) * mix(0.14, 0.33, burst_phase);
    vec3 lower_fold = vec3(first / vec2(0.42, 0.35), (along - mix(0.31, 0.68, burst_phase)) / 0.35);
    vec3 upper_fold = vec3(second / vec2(0.32, 0.39), (along - mix(0.57, 0.87, burst_phase)) / 0.31);
    float lobes = max(0.66 - length(lower_fold), 0.61 - length(upper_fold));
    float field = max(core, lobes);
    field -= max(0.0, height - reach + 0.025) * 10.5;
    field -= max(0.0, tail - height) * 8.0;
    return field;
}

float rolling_fire(vec3 p, float age) {
    float roll = smoothstep(0.05, 0.82, age);
    float core = 0.91 - length(p * vec3(1.09, 1.03, 1.14));
    float west = 0.68 - length((p - vec3(-0.34 - roll * 0.10, 0.19 + roll * 0.11, 0.12)) * vec3(1.11, 1.06, 1.08));
    float east = 0.65 - length((p - vec3(0.39 + roll * 0.09, 0.12, -0.17)) * vec3(1.08, 1.04, 1.10));
    float crest = 0.59 - length((p - vec3(0.07, 0.42 + roll * 0.12, 0.10)) * vec3(1.20, 0.95, 1.17));
    float wake = 0.52 - length((p - vec3(-0.08, -0.33, -0.22)) * vec3(1.20, 1.18, 1.10));
    return max(max(core, max(west, east)), max(crest, wake));
}

float rolling_cluster(vec3 p, float age) {
    float lift = smoothstep(0.06, 0.84, age);
    float first = 0.67 - length((p - vec3(-0.34, -0.04, 0.12)) * vec3(1.20, 0.99, 1.04));
    float second = 0.61 - length((p - vec3(0.39, 0.14 + lift * 0.17, 0.13)) * vec3(1.10, 1.12, 1.03));
    float third = 0.59 - length((p - vec3(-0.04, 0.29 + lift * 0.12, -0.34)) * vec3(1.24, 1.04, 1.00));
    float front = 0.57 - length((p - vec3(0.10, -0.21, 0.34)) * vec3(1.10, 1.30, 1.08));
    return max(max(first, second), max(third, front));
}

vec3 thermal_color(float heat) {
    vec3 color = mix(col_deep, col_red, smoothstep(0.01, 0.31, heat));
    color = mix(color, col_orange, smoothstep(0.23, 0.59, heat));
    color = mix(color, col_yellow, smoothstep(0.48, 0.80, heat));
    color = mix(color, col_core, smoothstep(0.73, 0.99, heat));
    return color * (0.60 + 3.25 * pow(smoothstep(0.45, 0.99, heat), 1.55));
}

void fragment() {
    // Undo the playback tween's ease-out so one clock drives every part of the density field.
    float age = clamp((1.0 - sqrt(max(1.0 - progress, 0.0))) * growth_share + fade * (1.0 - growth_share), 0.0, 1.0);
    bool orthographic = PROJECTION_MATRIX[3][3] > 0.5;
    vec3 camera_plane = orthographic ? vec3(VERTEX.xy, 0.0) : vec3(0.0);
    vec3 view_direction = orthographic ? vec3(0.0, 0.0, -1.0) : normalize(VERTEX);
    vec3 origin = (view_to_local * vec4(camera_plane, 1.0)).xyz;
    vec3 direction = normalize((view_to_local * vec4(view_direction, 0.0)).xyz);
    vec3 nonzero_direction = (step(vec3(0.0), direction) * 2.0 - 1.0) * max(abs(direction), vec3(0.00001));
    vec3 a = (-1.0 - origin) / nonzero_direction;
    vec3 b = (1.0 - origin) / nonzero_direction;
    vec3 inside = min(a, b);
    vec3 outside = max(a, b);
    float entry = max(0.0, max(inside.x, max(inside.y, inside.z)));
    float exit = min(outside.x, min(outside.y, outside.z));

    float depth = texture(scene_depth, SCREEN_UV).r;
    if (depth > 0.000001) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
        depth = depth * 2.0 - 1.0;
#endif
        vec4 scene_view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
        vec3 stop = (view_to_local * vec4(scene_view.xyz / scene_view.w, 1.0)).xyz;
        exit = min(exit, dot(stop - origin, direction));
    }
    if (exit <= entry + 0.0001) {
        discard;
    }

    bool plume = profile >= 2;
    bool smoke_only = profile == 3;
    float plume_reach = mix(0.13, 0.94, smoothstep(0.01, smoke_only ? 0.72 : 0.51, age));
    float plume_tail = mix(0.007, smoke_only ? 0.24 : 0.55, smoothstep(0.46, 1.0, age));
    float reach = mix(0.19, 0.83, 1.0 - pow(1.0 - clamp(age * 1.31, 0.0, 1.0), 3.0));
    vec3 lift = vec3(sin(phase) * age * 0.10, -0.16 + age * 0.34, cos(phase) * age * 0.073);
    vec3 flow = vec3(phase, phase * 0.69 - age * (plume ? 0.86 : 0.48), phase * 0.28 + age * 0.16);
    float pace = (exit - entry) / float(march_samples);
    float transmittance = 1.0;
    vec3 integrated = vec3(0.0);
    float dissolve = 1.0 - smoothstep(plume ? 0.48 : 0.35, 1.0, age);

    for (int i = 0; i < 20; i++) {
        if (i >= march_samples || transmittance < 0.035) {
            break;
        }
        vec3 position = origin + direction * (entry + (float(i) + 0.5) * pace);
        float height = (position.y + 1.0) * 0.5;
        vec3 q = plume ? vec3(position.x, height * 2.7, position.z) : (position - lift) / reach;
        float hull = plume ? rising_plume(position, age, height, plume_reach, plume_tail, smoke_only)
            : (profile == 1 ? rolling_cluster(q, age) : rolling_fire(q, age));
        if (hull < -0.25) {
            continue;
        }
        float billow = texture(turbulence_volume, q * vec3(0.49, 0.38, 0.49) + flow).r;
        float fold = texture(turbulence_volume, q * 0.92 + flow * 0.63 + (billow - 0.5) * 0.29).r;
        float filament = billow * 0.69 + fold * 0.31;
        float contour = hull + (filament - 0.50) * breakup * 1.64;
        float density = smoothstep(-0.10, 0.36, contour) * mix(0.34, 1.0, smoothstep(0.11, 0.68, filament));
        if (density < 0.004) {
            continue;
        }

        float shading_height = plume ? position.y : q.y;
        float edge_upper = clamp(0.50 + shading_height * 0.30 - q.x * 0.12 + q.z * 0.095, 0.0, 1.0);
        float outside_light = smoothstep(0.0, 0.89, edge_upper) * (0.74 + billow * 0.26);
        vec3 ash = mix(ash_dark, ash_light, outside_light);
        float heat;
        float vapor;
        if (smoke_only) {
            heat = 0.0;
            vapor = 1.0;
            ash += under_col * (1.0 - smoothstep(0.03, 0.37, age)) * (1.0 - height) * 0.08;
        } else if (plume) {
            float flame_ribbon = smoothstep(0.29, 0.71, filament);
            float fuel = 1.0 - smoothstep(0.14, 0.88, age);
            float tip_cooling = smoothstep(0.23, 0.96, height / plume_reach);
            heat = clamp((0.31 + flame_ribbon * 0.43 + (1.0 - tip_cooling) * 0.19
                + heat_bias * 0.17 + max(hull, 0.0) * 0.14) * fuel, 0.0, 1.0);
            vapor = smoothstep(0.28, 0.81, age + tip_cooling * 0.18 - flame_ribbon * 0.14);
            ash += under_col * pow(heat, 2.4) * 0.18;
        } else {
            float hot_fold = smoothstep(0.22, 0.68, filament);
            float fuel = 1.0 - smoothstep(0.04, 0.88, age);
            heat = clamp((0.31 + hot_fold * 0.54 + heat_bias * 0.27 + max(hull, 0.0) * 0.18) * fuel, 0.0, 1.0);
            vapor = smoothstep(0.29, 0.85, age + (1.0 - hot_fold) * 0.20 + max(q.y, 0.0) * 0.075);
            ash += under_col * pow(heat, 2.3) * 0.13;
        }
        vec3 color = mix(thermal_color(heat), ash, vapor);
        float absorbed = 1.0 - exp(-density * pace * (plume ? 5.2 : 5.6) * dissolve);
        integrated += color * absorbed * transmittance;
        transmittance *= 1.0 - absorbed;
    }
    float opacity = 1.0 - transmittance;
    ALBEDO = integrated / max(opacity, 0.0001);
    ALPHA = opacity;
}
