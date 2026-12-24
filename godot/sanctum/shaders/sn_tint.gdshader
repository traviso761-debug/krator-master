shader_type spatial;
render_mode unshaded, blend_mul, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// COLOURED GLASS, as what it does and not as what it is: it takes from the light behind it. Drawn by multiplying what is already there, so
// a lit window seen through it is that window, coloured, and a dark wall stays dark. Seen along the glass it is thicker, and deeper.
uniform vec3 tint = vec3(0.95, 0.62, 0.18);   // what one thickness lets by
void fragment() {
	float c = max(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.30);
	ALBEDO = pow(tint, vec3(0.5 / c));      // (a bent band is met twice: half on each side)
}
