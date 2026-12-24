// The glass Fresnel rim (lib/glass: the twin of MAT.glass's hook, core/materials/22-materials.js "GLASS FRESNEL"), drawn as a
// next pass over a transparent pane (krator/multikit_city.gd's near kit glass, krator/kdoor.gd's transparent kinds): glass
// turns pale and reflective at grazing angles, so this pass lays a cool sheen over the pane whose opacity rises with the
// cubed Fresnel term (glass_alpha's rise, fr * 0.42) and adds glass_rim's light. Face-on it draws nothing. The far panes
// draw on window_interior_map, which has its own Fresnel. SHADER-PARITY.md row 8.
shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/lib/glass.gdshaderinc"

const vec3 GLASS_SHEEN = vec3(0.52, 0.60, 0.68);   // a pale sky in the pane at grazing angles (linear)

void fragment() {
	float fr = glass_fresnel(NORMAL, VIEW);
	float lit = clamp(atm_light, 0.08, 1.0);
	ALBEDO = (GLASS_SHEEN + glass_rim(fr)) * lit;
	ALPHA = glass_alpha(0.0, fr);
}
