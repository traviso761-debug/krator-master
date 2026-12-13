// Prototype 1A: Single-Texture Raycast Interior Mapping Shader for Godot 4.7.2 (`godot/shaders/proto/interior_mapping.gdshader`).
// Raycasts through virtual 3D rooms behind a single opaque window quad (2 triangles per window, 0 interior geometry):
//   - Strict C5 Opaque Depth-Prepass Compliance: never writes ALPHA.
//   - Intersects virtual room ceiling, floor, back wall, left/right side walls, and a mid-room furniture/bookcase plane.
//   - Samples a 2x2 Longsong PBR room atlas (`room_atlas_tex`: plaster walls, coffered timber ceiling, bordered rug floor,
//     bookshelves) with per-room deterministic hash (warm oil-lamp glow, curtain draw, warm/cool depth tint).
//   - Integrates physical glass Fresnel sky/horizon reflection, sun specular glint, and normal-mapped timber muntin mullions.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"

uniform sampler2D room_atlas_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D frame_albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D frame_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 room_grid = vec2(3.0, 2.0);          // rooms across UV (columns, storeys)
uniform float room_depth : hint_range(0.4, 3.0) = 1.35;
uniform vec2 muntin_subdiv = vec2(2.0, 3.0);      // panes per window cell
uniform float frame_width : hint_range(0.0, 0.25) = 0.075;
uniform float muntin_width : hint_range(0.0, 0.12) = 0.024;
uniform float lamp_warmth : hint_range(0.0, 2.0) = 0.54;   // AgX-calibrated pre-industrial oil-lamp glow (~0.45..0.60)
uniform float lit_fraction : hint_range(0.0, 1.0) = 0.72;
uniform float glass_reflect : hint_range(0.0, 1.0) = 0.38;
uniform float seed_offset = 0.0;
uniform bool flat_baseline = false;               // true -> flat dark baseline window (for A/B comparison)

varying vec3 v_obj_p;
varying vec3 v_obj_cam;
varying vec3 v_world_p;
varying vec3 v_world_n;
varying vec3 v_obj_t;
varying vec3 v_obj_b;
varying vec3 v_obj_n;

float im_hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Sample one sub-tile (col 0..1, row 0..1) of the 2x2 room atlas with safe mip inset so neighbours never bleed
vec3 im_sample_tile(int tile_idx, vec2 uv01) {
	vec2 clamped = clamp(uv01, vec2(0.025), vec2(0.975));
	vec2 tile_origin = vec2(float(tile_idx & 1), float((tile_idx >> 1) & 1)) * 0.5;
	return texture(room_atlas_tex, tile_origin + clamped * 0.5).rgb;
}

void vertex() {
	v_obj_p = VERTEX;
	v_obj_cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	v_world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	v_obj_n = normalize(NORMAL);
	vec3 up_ref = abs(v_obj_n.y) < 0.92 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	v_obj_t = normalize(cross(up_ref, v_obj_n));
	v_obj_b = normalize(cross(v_obj_n, v_obj_t));
}

void fragment() {
	// Normalize UV across custom quad or Godot 3x2 BoxMesh faces
	vec2 guv = UV * room_grid;
	vec2 cell_id = floor(guv);
	vec2 cell_uv = fract(guv); // 0..1 inside one window/room bay

	float h0 = im_hash21(cell_id + vec2(seed_offset, seed_offset * 1.37));
	float h1 = im_hash21(cell_id + vec2(17.1 + seed_offset, 41.7));
	float h2 = im_hash21(cell_id + vec2(83.3, 12.9 + seed_offset));

	// Sash border & timber muntin grid
	vec2 edge_d = min(cell_uv, 1.0 - cell_uv);
	float is_sash = 1.0 - step(frame_width, min(edge_d.x, edge_d.y * 0.85));
	vec2 pane_uv = clamp((cell_uv - vec2(frame_width, frame_width * 0.85)) / max(vec2(1.0 - 2.0 * frame_width, 1.0 - 1.7 * frame_width), vec2(0.05)), vec2(0.0), vec2(1.0));
	vec2 m_grid = abs(fract(pane_uv * muntin_subdiv) - 0.5);
	float is_muntin = (1.0 - is_sash) * step(0.5 - muntin_width * muntin_subdiv.x, max(m_grid.x, m_grid.y));
	float frame_mask = clamp(is_sash + is_muntin, 0.0, 1.0);

	if (frame_mask > 0.5) {
		// Carved dark teak/rosewood window frame & muntin bars (real PBR wood map + normal)
		vec3 wood_tx = k_tex(texture(frame_albedo_tex, cell_uv * vec2(1.6, 2.2)).rgb);
		vec3 wood_lin = wood_tx * vec3(0.16, 0.065, 0.026);
		vec3 wn_ts = texture(frame_normal_tex, cell_uv * vec2(1.6, 2.2)).rgb * 2.0 - 1.0;
		ALBEDO = k_albedo(wood_lin);
		ROUGHNESS = 0.54;
		METALLIC = 0.0;
		SPECULAR = 0.35;
		EMISSION = vec3(0.0);
		NORMAL = normalize(NORMAL + TANGENT * (wn_ts.x * 0.55) - BINORMAL * (wn_ts.y * 0.55));
	} else if (flat_baseline) {
		// Baseline flat opaque window card (no 3D interior parallax)
		bool room_lit_b = h0 < lit_fraction;
		vec3 flat_col = room_lit_b ? vec3(0.24, 0.14, 0.06) : vec3(0.035, 0.042, 0.052);
		ALBEDO = k_albedo(flat_col);
		ROUGHNESS = 0.22;
		METALLIC = 0.0;
		SPECULAR = 0.55;
		EMISSION = room_lit_b ? vec3(0.46, 0.27, 0.10) * (lamp_warmth * 0.72) : vec3(0.0);
	} else {
		// Tangent-box ray from camera into the virtual room [0..1] x [0..1] x [0..room_depth]
		vec3 view_obj = v_obj_p - v_obj_cam;
		// Project view ray onto window's local right (T), up (B), and inward depth (-N)
		vec3 ray = vec3(
			dot(view_obj, v_obj_t),
			dot(view_obj, v_obj_b),
			max(dot(view_obj, -v_obj_n), 0.04)
		);
		ray /= ray.z; // normalized so dz = 1 per unit inward depth

		// Entry point on window plane in room coordinates p0 in [0..1]^2 (y=0 floor, y=1 ceiling), z = 0
		vec2 p0 = vec2(pane_uv.x, 1.0 - pane_uv.y);

		// Curtain / shutter drape near left/right edges (varies per room via h1)
		float drape_open = mix(0.08, 0.26, h1);
		float side_x = abs(p0.x - 0.5);
		float curtain_arch = drape_open + 0.10 * p0.y * p0.y;
		bool hit_curtain = side_x > (0.5 - curtain_arch * 0.48);

		// Intersect 5 room planes: x=0 (left), x=1 (right), y=0 (floor), y=1 (ceiling), z=room_depth (back wall)
		float tx = ray.x > 1e-4 ? (1.0 - p0.x) / ray.x : (ray.x < -1e-4 ? -p0.x / ray.x : 1e5);
		float ty = ray.y > 1e-4 ? (1.0 - p0.y) / ray.y : (ray.y < -1e-4 ? -p0.y / ray.y : 1e5);
		float tz = room_depth;
		float t_hit = min(min(tx, ty), tz);
		vec3 hit = vec3(p0, 0.0) + ray * t_hit;

		// Optional mid-room furniture/bookcase silhouette plane at z = room_depth * 0.58
		float t_mid = room_depth * (0.52 + 0.16 * h2);
		bool hit_furn = false;
		vec2 furn_uv = vec2(0.0);
		if (t_mid < t_hit && h2 > 0.25) {
			vec2 mp = p0 + ray.xy * t_mid;
			// Reading table / low credenza or side bookcase silhouette
			bool is_table = (mp.x > 0.22 && mp.x < 0.78 && mp.y < 0.34);
			bool is_shelf = (h2 > 0.58) && ((mp.x < 0.20 || mp.x > 0.80) && mp.y < 0.82);
			if (is_table || is_shelf) {
				hit_furn = true;
				t_hit = t_mid;
				hit = vec3(mp, t_mid);
				furn_uv = vec2(fract(mp.x * 2.0), clamp(mp.y / 0.82, 0.0, 1.0));
			}
		}

		// Atlas layout:
		//   Tile 0 (0,0): Plaster + wainscot + hanging tapestry/mandala (back & side walls)
		//   Tile 1 (1,0): Longsong bookcase wall & carved timber furniture
		//   Tile 2 (0,1): Coffered dark rosewood/teak ceiling beams
		//   Tile 3 (1,1): Bordered woven carpet over stone/timber floor
		vec3 room_srgb;
		float surf_ao = 1.0;
		if (hit_curtain) {
			float fold = 0.78 + 0.22 * sin(p0.x * 46.0 + h1 * 6.28);
			vec3 cloth_base = mix(vec3(0.48, 0.16, 0.11), vec3(0.68, 0.54, 0.34), step(0.5, h2));
			room_srgb = cloth_base * fold;
			surf_ao = 0.82;
		} else if (hit_furn) {
			room_srgb = im_sample_tile(1, furn_uv) * 0.86;
			surf_ao = 0.78;
		} else if (abs(t_hit - tz) < 1e-3) {
			// Back wall: alternate library bookshelves (Tile 1) vs plaster+tapestry wall (Tile 0)
			int back_tile = h1 > 0.46 ? 1 : 0;
			room_srgb = im_sample_tile(back_tile, vec2(hit.x, 1.0 - hit.y));
		} else if (abs(t_hit - tx) < 1e-3) {
			// Left or right side wall
			float u_side = hit.z / max(room_depth, 0.05);
			int side_tile = (h2 > 0.52 && ray.x > 0.0) ? 1 : 0;
			room_srgb = im_sample_tile(side_tile, vec2(u_side, 1.0 - hit.y)) * 0.88;
		} else if (ray.y > 0.0) {
			// Coffered ceiling (Tile 2)
			room_srgb = im_sample_tile(2, vec2(hit.x, hit.z / max(room_depth, 0.05))) * 0.80;
		} else {
			// Carpeted / flagged floor (Tile 3)
			room_srgb = im_sample_tile(3, vec2(hit.x, hit.z / max(room_depth, 0.05)));
		}

		// Corner & depth ambient occlusion inside the room box
		float cx = min(hit.x, 1.0 - hit.x);
		float cy = min(hit.y, 1.0 - hit.y);
		float cz = clamp(1.0 - (hit.z / max(room_depth, 0.05)) * 0.42, 0.45, 1.0);
		float box_ao = smoothstep(0.0, 0.16, cx) * smoothstep(0.0, 0.16, cy) * cz * surf_ao;
		box_ao = mix(0.32, 1.0, box_ao);

		vec3 room_lin = k_tex(room_srgb) * box_ao;

		// Interior lighting: warm ceiling/table oil lamp pool + daylight bounce through the window
		bool is_lit = h0 < lit_fraction;
		vec3 lamp_pos = vec3(0.5 + (h1 - 0.5) * 0.24, 0.74, room_depth * 0.48);
		float d_lamp = length(hit - lamp_pos);
		float lamp_atten = 1.0 / (0.38 + 2.4 * d_lamp * d_lamp);
		vec3 lamp_tint = mix(vec3(1.0, 0.56, 0.20), vec3(1.0, 0.68, 0.30), h2);
		float day_in = clamp(1.0 - hit.z / max(room_depth * 1.25, 0.1), 0.15, 1.0) * clamp(atm_light, 0.12, 1.0);

		vec3 interior_radiance = room_lin * (day_in * 0.98);
		vec3 emit_radiance = vec3(0.0);
		if (is_lit && !hit_curtain) {
			float flicker = 0.95 + 0.05 * sin(atm_time * 3.4 + h0 * 31.0);
			emit_radiance = room_lin * lamp_tint * (lamp_warmth * 2.25 * lamp_atten * flicker);
			// Soft warm lamp core halo near ceiling fixture when ray passes close to lamp_pos
			float bulb_d = length(cross(normalize(vec3(ray.xy, 1.0)), lamp_pos - vec3(p0, 0.0)));
			emit_radiance += lamp_tint * (smoothstep(0.09, 0.015, bulb_d) * step(lamp_pos.z, t_hit) * lamp_warmth * 0.72 * flicker);
		}

		// Exterior glass Fresnel reflection (sky gradient + warm horizon)
		vec3 V_w = normalize(CAMERA_POSITION_WORLD - v_world_p);
		vec3 N_w = normalize(v_world_n);
		// Subtle hand-blown pane ripple
		vec2 pane_local = fract(pane_uv * muntin_subdiv) - 0.5;
		N_w = normalize(N_w + vec3(pane_local.x, pane_local.y, 0.0) * 0.035);
		float ndv = clamp(dot(N_w, V_w), 0.0, 1.0);
		float om = 1.0 - ndv;
		float om2 = om * om;
		float fresnel = clamp(0.04 + 0.96 * (om2 * om2 * om), 0.04, 0.92) * glass_reflect;

		vec3 R_w = reflect(-V_w, N_w);
		float sky_up = clamp(R_w.y * 0.5 + 0.5, 0.0, 1.0);
		vec3 sky_refl = mix(vec3(0.30, 0.25, 0.20), vec3(0.22, 0.38, 0.64), sky_up) * clamp(atm_light, 0.08, 1.15);

		ALBEDO = k_albedo(mix(interior_radiance, sky_refl, fresnel));
		EMISSION = emit_radiance * (1.0 - fresnel * 0.65);
		ROUGHNESS = 0.07;
		METALLIC = 0.0;
		SPECULAR = 0.65;
	}
}
