    // start of fragment(): finds the surface under this pixel.
    float ground_d = texture(ground_depth, SCREEN_UV).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
    ground_d = ground_d * 2.0 - 1.0;
#endif
    vec4 ground_view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, ground_d, 1.0);
    ground_view.xyz /= ground_view.w;
    vec3 ground_face = cross(dFdx(ground_view.xyz), dFdy(ground_view.xyz));  // taken before any discard
    vec3 ground_local = (ground_to_local * vec4(ground_view.xyz, 1.0)).xyz;
    float ground_len = length(ground_up);
    float ground_high = ground_local.y * ground_len;
    ground_face = normalize(dot(ground_face, ground_view.xyz) > 0.0 ? -ground_face : ground_face);
    float ground_surface = (1.0 - smoothstep(0.6, 1.0, abs(ground_high) / max(ground_high > 0.0 ? ground.x : ground.y, 0.001)))
            * (ground.z > -1.0 ? smoothstep(ground.z - 0.08, ground.z, dot(ground_face, ground_up / ground_len)) : 1.0);  // -1 = every surface
    vec2 ground_uv = ground_local.xz / ground_half * 0.5 + 0.5;
    if (ground_surface <= 0.0 || any(greaterThan(abs(ground_uv - 0.5), vec2(0.5)))) {
        discard;
    }
