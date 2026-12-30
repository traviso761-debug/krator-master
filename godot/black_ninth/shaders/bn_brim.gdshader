shader_type spatial;
render_mode cull_back, blend_mix, depth_draw_never, diffuse_burley, specular_schlick_ggx;
// WHAT THE NINTH VAT IS FULL OF (bn_z_deep.gd, _way_in): a skin of black at the height of the floor, with the lamps in it, as every other vat has one of its colour. From
// five metres it is full to the brim. It is not there: when one stands at the gap and looks down through it there is a stair, and somebody has left a light on.
//   far, near: metres from one's eye, from the last place where it is full to where it is gone · steep: ... and only as far as one looks down into it, not along it
uniform vec3 col = vec3(0.0012, 0.0012, 0.0018);
uniform float far = 4.3;
uniform float near = 2.0;
uniform vec2 steep = vec2(0.24, 0.52);
uniform float least = 0.10;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 d = CAMERA_POSITION_WORLD - wp;
	float l = max(length(d), 1e-4);
	float c = (1.0 - smoothstep(near, far, l)) * smoothstep(steep.x, steep.y, d.y / l);
	ALBEDO = col;
	ROUGHNESS = 0.05;
	ALPHA = 1.0 - (1.0 - least) * c;
	SPECULAR = 0.42 * smoothstep(0.62, 0.97, ALPHA);      // (the lamps stand in it where it is full; where one sees the stair through it they were pale smears on the treads)
}
