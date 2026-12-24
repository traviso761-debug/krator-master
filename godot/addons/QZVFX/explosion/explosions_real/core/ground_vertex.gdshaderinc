    // end of vertex(): the box is exactly as tall as the reach
    ground_half = abs(VERTEX.xz);
    VERTEX.y = (VERTEX.y > 0.0 ? ground.x : -ground.y) / max(length(MODEL_MATRIX[1].xyz), 0.0001);
    ground_to_local = inverse(MODEL_MATRIX) * INV_VIEW_MATRIX;
    ground_up = (VIEW_MATRIX * vec4(MODEL_MATRIX[1].xyz, 0.0)).xyz;
