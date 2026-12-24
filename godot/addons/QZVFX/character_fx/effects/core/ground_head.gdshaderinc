// Shared by the *_wrap versions of the flat ground shaders: the part is drawn as a box, and its picture is
// projected onto the surfaces inside it.
uniform sampler2D ground_depth : hint_depth_texture, repeat_disable, filter_nearest;
// Ground options: reach above (m), reach below (m), cosine of the steepest painted surface.
instance uniform vec3 ground = vec3(0.5, 1.0, 0.64);
varying mat4 ground_to_local;
varying vec3 ground_up;
varying vec2 ground_half;
