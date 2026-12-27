# Debug Views, RGB Layer-Segmentation Audit, Weather Presets & KratorLook Stage Controller
# (`res://krator/character_lab/debug_views.gd`).
# Calls `fig.set_debug_mode(mode)` automatically when Phase 1 exposes it, and provides a 100% physically faithful
# fallback material-override helper (`hide_tex` skin region discard + `kc_push` capsule garment push) otherwise.
class_name KratorCharDebugViews
extends RefCounted

enum DebugMode {
	PBR = 0,
	RGB_AUDIT = 1,
	NORMALS = 2,
	ORM = 3,
	BEVEL = 4,
	WIREFRAME = 5,
}

const DEBUG_MODE_LABELS := [
	"PBR (Forward+)",
	"RGB Layer Audit",
	"Normals",
	"ORM (AO/Rough/Metal)",
	"Edge Bevel",
	"Wireframe",
]

const WEATHER_PRESETS := [
	{"id": "clean", "label": "Clean Showroom", "weather": 0.0, "wet": 0.0, "aridity": 0.0, "wind_angle": 0.0},
	{"id": "rain", "label": "Temperate Rain", "weather": 1.0, "wet": 0.85, "aridity": 0.0, "wind_angle": 0.35},
	{"id": "dust", "label": "Arid Dust", "weather": 1.0, "wet": 0.0, "aridity": 0.92, "wind_angle": 0.80},
	{"id": "mire", "label": "Alpine Mire", "weather": 1.0, "wet": 0.55, "aridity": 0.15, "wind_angle": -0.45},
]

const LIGHTING_PRESETS := [
	{
		"id": "studio_warm",
		"label": "Studio Warm",
		"look_tier": "high",
		"sky_top": Color(0.18, 0.22, 0.31),
		"sky_hor": Color(0.50, 0.44, 0.37),
		"gnd_hor": Color(0.28, 0.25, 0.22),
		"amb_e": 0.78,
		"key_rot": Vector3(-38.0, 34.0, 0.0),
		"key_col": Color(1.0, 0.96, 0.89),
		"key_e": 1.65,
		"rim_rot": Vector3(-22.0, -155.0, 0.0),
		"rim_col": Color(0.76, 0.86, 1.0),
		"rim_e": 0.62,
		"bounce_e": 0.45,
	},
	{
		"id": "high_noon",
		"label": "High Noon Sun",
		"look_tier": "high",
		"sky_top": Color(0.14, 0.34, 0.68),
		"sky_hor": Color(0.56, 0.70, 0.86),
		"gnd_hor": Color(0.34, 0.31, 0.26),
		"amb_e": 0.66,
		"key_rot": Vector3(-68.0, 18.0, 0.0),
		"key_col": Color(1.0, 0.98, 0.94),
		"key_e": 2.05,
		"rim_rot": Vector3(-18.0, -162.0, 0.0),
		"rim_col": Color(0.68, 0.82, 1.0),
		"rim_e": 0.38,
		"bounce_e": 0.28,
	},
	{
		"id": "golden_raking",
		"label": "Golden Hour Raking",
		"look_tier": "photo",
		"sky_top": Color(0.16, 0.20, 0.38),
		"sky_hor": Color(0.82, 0.48, 0.24),
		"gnd_hor": Color(0.26, 0.18, 0.14),
		"amb_e": 0.56,
		"key_rot": Vector3(-16.0, 58.0, 0.0),
		"key_col": Color(1.0, 0.78, 0.50),
		"key_e": 1.95,
		"rim_rot": Vector3(-24.0, -128.0, 0.0),
		"rim_col": Color(0.58, 0.74, 1.0),
		"rim_e": 0.68,
		"bounce_e": 0.32,
	},
	{
		"id": "overcast_audit",
		"label": "Overcast Audit",
		"look_tier": "high",
		"sky_top": Color(0.52, 0.56, 0.60),
		"sky_hor": Color(0.62, 0.64, 0.66),
		"gnd_hor": Color(0.38, 0.38, 0.39),
		"amb_e": 1.15,
		"key_rot": Vector3(-52.0, 25.0, 0.0),
		"key_col": Color(0.96, 0.97, 0.99),
		"key_e": 0.78,
		"rim_rot": Vector3(-30.0, -150.0, 0.0),
		"rim_col": Color(0.90, 0.93, 0.98),
		"rim_e": 0.48,
		"bounce_e": 0.35,
	},
]

# Distinct high-contrast RGB Layer-Segmentation Audit colors (#FF00FF Neon Magenta bare skin!)
const SLOT_AUDIT_COLORS := {
	"base": Color(1.0, 0.0, 1.0),       # #FF00FF Neon Magenta — bare skin (any speck inside closed garments = bleed!)
	"legs": Color(0.0, 0.88, 1.0),      # #00E0FF Cyan — trousers / skirts / kilts (under-layer)
	"torso": Color(0.12, 0.96, 0.28),   # #1FF547 Lime Green — tunic / coat / cuirass
	"feet": Color(1.0, 0.58, 0.04),     # #FF940A Orange — boots / sandals
	"head": Color(0.20, 0.42, 1.0),     # #336BFF Royal Blue — headgear / helmet
	"gloves": Color(1.0, 0.18, 0.18),   # #FF2E2E Crimson — gloves / vambraces
	"back": Color(1.0, 0.92, 0.08),     # #FFEB14 Gold Yellow — cape / backpack / dorsal rig
	"hair": Color(0.64, 0.28, 0.96),    # #A347F5 Violet — hair
	"beard": Color(0.82, 0.44, 0.98),   # #D170FA Lavender — beard
	"implant": Color(0.20, 1.0, 0.76),  # #33FFC2 Mint — implants
	"mods": Color(0.92, 0.08, 0.68),    # #EB14AD Deep Rose — beast/arm mods
	"prop": Color(0.92, 0.92, 0.92),    # Light Silver — held props
}

const PUSH_COPY_PARAMS := ["kcP", "kcPO", "kcSl", "kcK", "kcL", "kcT", "kcS", "kcSH", "kcHm", "kcEO"]

static var _skin_dbg_shader: Shader = null
static var _push_dbg_shader: Shader = null
static var _rigid_dbg_shader: Shader = null


static func apply_weather(preset_idx: int, intensity: float = 1.0) -> Vector4:
	var idx: int = clampi(preset_idx, 0, WEATHER_PRESETS.size() - 1)
	var pr: Dictionary = WEATHER_PRESETS[idx] as Dictionary
	var str_k: float = clampf(float(pr.get("weather", 0.0)) * clampf(intensity, 0.0, 1.5), 0.0, 1.5)
	if str_k <= 0.0001 or str(pr.get("id", "")) == "clean":
		KratorWeather.apply({"weather": 0.0, "wet": 0.0, "aridity": 0.0, "wind_angle": 0.0})
		RenderingServer.global_shader_parameter_set("k_weather", Vector4.ZERO)
		return Vector4.ZERO
	var wet_v: float = clampf(float(pr.get("wet", 0.0)) * clampf(intensity, 0.0, 1.2), 0.0, 1.0)
	var arid_v: float = clampf(float(pr.get("aridity", 0.0)), 0.0, 1.0)
	var wind_a: float = float(pr.get("wind_angle", 0.0))
	KratorWeather.apply({"weather": str_k, "wet": wet_v, "aridity": arid_v, "wind_angle": wind_a})
	var v4 := Vector4(str_k, wet_v, arid_v, wind_a)
	RenderingServer.global_shader_parameter_set("k_weather", v4)
	return v4


static func apply_lighting_preset(
	preset_idx: int,
	env: Environment,
	psm: ProceduralSkyMaterial,
	key_light: DirectionalLight3D,
	rim_light: DirectionalLight3D,
	bounce_light: OmniLight3D,
	vp: Viewport,
	current_weather_v4: Vector4
) -> void:
	var idx: int = clampi(preset_idx, 0, LIGHTING_PRESETS.size() - 1)
	var lp: Dictionary = LIGHTING_PRESETS[idx] as Dictionary
	if env != null and key_light != null:
		var look_spec: Dictionary = KratorLook.tier(str(lp.get("look_tier", "high")))
		look_spec["weather"] = current_weather_v4.x
		look_spec["wet"] = current_weather_v4.y
		look_spec["aridity"] = current_weather_v4.z
		look_spec["wind_angle"] = current_weather_v4.w
		look_spec["vfog"] = false
		look_spec["sdfgi"] = false
		look_spec["occlusion"] = false
		look_spec["scale"] = 1.0
		KratorLook.apply(look_spec, env, key_light, vp)
		if current_weather_v4 == Vector4.ZERO:
			RenderingServer.global_shader_parameter_set("k_weather", Vector4.ZERO)
		env.ambient_light_energy = float(lp["amb_e"])
	if psm != null:
		psm.sky_top_color = lp["sky_top"] as Color
		psm.sky_horizon_color = lp["sky_hor"] as Color
		psm.ground_horizon_color = lp["gnd_hor"] as Color
	if key_light != null:
		key_light.rotation_degrees = lp["key_rot"] as Vector3
		key_light.light_color = lp["key_col"] as Color
		key_light.light_energy = float(lp["key_e"])
	if rim_light != null:
		rim_light.rotation_degrees = lp["rim_rot"] as Vector3
		rim_light.light_color = lp["rim_col"] as Color
		rim_light.light_energy = float(lp["rim_e"])
	if bounce_light != null:
		bounce_light.light_energy = float(lp["bounce_e"])


# ---------------------------------------------------------------------------
# Fallback Shaders (Preserves `hide_tex` skin discard & `kc_push` capsule push!)
# ---------------------------------------------------------------------------

static func _ensure_fallback_shaders() -> void:
	if _skin_dbg_shader == null:
		_skin_dbg_shader = Shader.new()
		_skin_dbg_shader.code = """
shader_type spatial;
render_mode cull_back, unshaded;
uniform sampler2D hide_tex : filter_nearest;
uniform sampler2D ntex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float nscale = 0.0;
uniform float rough = 0.7;
uniform int dbg_mode = 1;
uniform vec3 slot_col : source_color = vec3(1.0, 0.0, 1.0);
varying flat float v_hidden;
varying vec3 v_wnrm;
void vertex() {
	v_hidden = texelFetch(hide_tex, ivec2(int(CUSTOM0.x + 0.5), 0), 0).r;
	v_wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	if (v_hidden > 0.5) { discard; }
	if (dbg_mode == 1) {
		float shade = 0.86 + 0.14 * clamp(v_wnrm.y * 0.5 + 0.5, 0.0, 1.0);
		ALBEDO = slot_col * shade;
	} else if (dbg_mode == 2) {
		ALBEDO = v_wnrm * 0.5 + 0.5;
	} else if (dbg_mode == 3) {
		ALBEDO = vec3(1.0, rough, 0.0);
	} else {
		float curv = clamp(length(dFdx(NORMAL)) + length(dFdy(NORMAL)), 0.0, 1.0);
		ALBEDO = mix(vec3(0.18, 0.20, 0.24), vec3(1.0, 0.82, 0.28), smoothstep(0.02, 0.35, curv));
	}
}
"""
	if _push_dbg_shader == null:
		_push_dbg_shader = Shader.new()
		_push_dbg_shader.code = """
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float alpha_cut = 0.0;
uniform sampler2D ntex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float nscale = 0.0;
uniform float rough = 0.85;
uniform float metal = 0.0;
uniform bool has_orm = false;
uniform sampler2D orm_tex : filter_linear_mipmap, repeat_enable;
uniform int dbg_mode = 1;
uniform vec3 slot_col : source_color = vec3(0.12, 0.96, 0.28);
#include "res://krator/character/kchar_push.gdshaderinc"
varying vec3 v_wnrm;
varying vec2 v_uv2;
void vertex() {
	kc_push(VERTEX, NORMAL, CUSTOM1.x, CUSTOM1.y);
	v_wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_uv2 = UV2;
}
void fragment() {
	vec4 c = texture(tex, UV);
	if (alpha_cut > 0.001 && c.a < alpha_cut) { discard; }
	if (dbg_mode == 1) {
		float shade = 0.82 + 0.18 * clamp(v_wnrm.y * 0.5 + 0.5, 0.0, 1.0);
		ALBEDO = slot_col * shade;
	} else if (dbg_mode == 2) {
		vec3 nm = texture(ntex, UV).rgb * 2.0 - 1.0;
		vec3 wn = normalize(v_wnrm + nm * (0.35 * nscale));
		ALBEDO = wn * 0.5 + 0.5;
	} else if (dbg_mode == 3) {
		vec3 orm = has_orm ? texture(orm_tex, UV).rgb : vec3(1.0, rough, metal);
		ALBEDO = vec3(orm.r, orm.g * rough, clamp(orm.b * metal, 0.0, 1.0));
	} else {
		float curv = clamp(length(dFdx(NORMAL)) + length(dFdy(NORMAL)) + length(v_uv2) * 0.35, 0.0, 1.0);
		ALBEDO = mix(vec3(0.16, 0.18, 0.22), vec3(0.35, 0.92, 1.0), smoothstep(0.02, 0.32, curv));
	}
	vec4 bc = PROJECTION_MATRIX * vec4(VERTEX.xy, VERTEX.z - BACK_DEPTH, 1.0);
	DEPTH = FRONT_FACING ? FRAGCOORD.z : bc.z / bc.w;
}
"""
	if _rigid_dbg_shader == null:
		_rigid_dbg_shader = Shader.new()
		_rigid_dbg_shader.code = """
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float alpha_cut = 0.0;
uniform float rough = 0.7;
uniform float metal = 0.0;
uniform bool has_orm = false;
uniform sampler2D orm_tex : filter_linear_mipmap, repeat_enable;
uniform int dbg_mode = 1;
uniform vec3 slot_col : source_color = vec3(0.20, 0.42, 1.0);
varying vec3 v_wnrm;
void vertex() {
	v_wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec4 c = texture(tex, UV);
	if (alpha_cut > 0.001 && c.a < alpha_cut) { discard; }
	if (dbg_mode == 1) {
		float shade = 0.82 + 0.18 * clamp(v_wnrm.y * 0.5 + 0.5, 0.0, 1.0);
		ALBEDO = slot_col * shade;
	} else if (dbg_mode == 2) {
		ALBEDO = v_wnrm * 0.5 + 0.5;
	} else if (dbg_mode == 3) {
		vec3 orm = has_orm ? texture(orm_tex, UV).rgb : vec3(1.0, rough, metal);
		ALBEDO = orm;
	} else {
		float curv = clamp(length(dFdx(NORMAL)) + length(dFdy(NORMAL)), 0.0, 1.0);
		ALBEDO = mix(vec3(0.16, 0.18, 0.22), vec3(1.0, 0.76, 0.28), smoothstep(0.02, 0.32, curv));
	}
}
"""


static func apply_debug_mode_to_viewport_and_figures(vp: Viewport, figs: Array, mode: int) -> void:
	if vp != null:
		vp.debug_draw = Viewport.DEBUG_DRAW_WIREFRAME if mode == DebugMode.WIREFRAME else Viewport.DEBUG_DRAW_DISABLED
	var shader_mode: int = DebugMode.PBR if mode == DebugMode.WIREFRAME else mode
	for fg_v: Variant in figs:
		var fg: KCharFigure = fg_v as KCharFigure
		if fg != null and is_instance_valid(fg):
			apply_debug_mode_to_figure(fg, shader_mode)


static func apply_debug_mode_to_figure(fig: KCharFigure, mode: int) -> void:
	if fig == null or not is_instance_valid(fig):
		return
	# Phase 1 direct integration path:
	if fig.has_method("set_debug_mode"):
		_restore_fallback_materials(fig)
		fig.call("set_debug_mode", mode)
		return

	# Standalone fallback path (preserves `hide_tex` and `kc_push` capsules):
	_restore_fallback_materials(fig)
	if mode <= DebugMode.PBR:
		return

	_ensure_fallback_shaders()
	var saved_list: Array = []
	var added_push: Array = []

	for mi_n: Node in fig.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = mi_n as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null:
			continue
		var slot_key: String = "prop"
		if mi.has_meta("part") and mi.get_meta("part") is Dictionary:
			var pt: Dictionary = mi.get_meta("part") as Dictionary
			slot_key = str(pt.get("slot", pt.get("role", "torso")))
		var audit_col: Color = SLOT_AUDIT_COLORS.get(slot_key, SLOT_AUDIT_COLORS["torso"]) as Color

		for s: int in range(mi.mesh.get_surface_count()):
			var orig_mat: Material = mi.get_surface_override_material(s)
			var surf_mat: Material = orig_mat if orig_mat != null else mi.mesh.surface_get_material(s)
			if surf_mat == null:
				continue
			# Leave `_nothing_mat` hidden nipple/crest surfaces invisible!
			if surf_mat is ShaderMaterial:
				var sm0: ShaderMaterial = surf_mat as ShaderMaterial
				if sm0.shader != null and sm0.shader.resource_path == "" and sm0 != KCharFigure._nothing_mat:
					pass
				if sm0 == KCharFigure._nothing_mat:
					continue

			var dbg_sm: ShaderMaterial = _make_fallback_debug_mat(surf_mat, mode, audit_col, fig, added_push)
			if dbg_sm != null:
				saved_list.append({"mi": mi, "surf": s, "orig": orig_mat})
				mi.set_surface_override_material(s, dbg_sm)

	fig.set_meta("_studio_dbg_saved", saved_list)
	fig.set_meta("_studio_dbg_push", added_push)
	if not added_push.is_empty():
		fig._leg_caps()


static func _restore_fallback_materials(fig: KCharFigure) -> void:
	if fig.has_meta("_studio_dbg_push"):
		var added: Array = fig.get_meta("_studio_dbg_push") as Array
		for pm_v: Variant in added:
			fig._push_mats.erase(pm_v)
		fig.remove_meta("_studio_dbg_push")
	if fig.has_meta("_studio_dbg_saved"):
		var saved: Array = fig.get_meta("_studio_dbg_saved") as Array
		for rec_v: Variant in saved:
			var rec: Dictionary = rec_v as Dictionary
			var mi: MeshInstance3D = rec.get("mi") as MeshInstance3D
			var s_idx: int = int(rec.get("surf", 0))
			if mi != null and is_instance_valid(mi) and mi.mesh != null and s_idx < mi.mesh.get_surface_count():
				mi.set_surface_override_material(s_idx, rec.get("orig") as Material)
		fig.remove_meta("_studio_dbg_saved")


static func _make_fallback_debug_mat(
	surf_mat: Material,
	mode: int,
	audit_col: Color,
	fig: KCharFigure,
	added_push: Array
) -> ShaderMaterial:
	if surf_mat is ShaderMaterial:
		var sm: ShaderMaterial = surf_mat as ShaderMaterial
		var sh_path: String = sm.shader.resource_path if sm.shader != null else ""
		if sh_path.ends_with("kchar_eye.gdshader"):
			var eye_m := ShaderMaterial.new()
			eye_m.shader = _rigid_dbg_shader
			eye_m.set_shader_parameter("dbg_mode", mode)
			eye_m.set_shader_parameter("slot_col", SLOT_AUDIT_COLORS["base"])
			return eye_m
		if sh_path.ends_with("kchar_skin.gdshader"):
			var sk_m := ShaderMaterial.new()
			sk_m.shader = _skin_dbg_shader
			sk_m.set_shader_parameter("dbg_mode", mode)
			sk_m.set_shader_parameter("slot_col", SLOT_AUDIT_COLORS["base"])
			sk_m.set_shader_parameter("hide_tex", sm.get_shader_parameter("hide_tex"))
			sk_m.set_shader_parameter("ntex", sm.get_shader_parameter("ntex"))
			sk_m.set_shader_parameter("nscale", sm.get_shader_parameter("nscale"))
			sk_m.set_shader_parameter("rough", sm.get_shader_parameter("rough"))
			return sk_m
		if sh_path.contains("kchar_push"):
			var ps_m := ShaderMaterial.new()
			ps_m.shader = _push_dbg_shader
			ps_m.set_shader_parameter("dbg_mode", mode)
			ps_m.set_shader_parameter("slot_col", audit_col)
			for pk: String in ["tex", "alpha_cut", "ntex", "nscale", "rough", "metal", "has_orm", "orm_tex"]:
				ps_m.set_shader_parameter(pk, sm.get_shader_parameter(pk))
			for cpk: String in PUSH_COPY_PARAMS:
				ps_m.set_shader_parameter(cpk, sm.get_shader_parameter(cpk))
			ps_m.set_meta("cloth", sm.get_meta("cloth", ""))
			fig._push_mats.append(ps_m)
			added_push.append(ps_m)
			return ps_m

	if surf_mat is BaseMaterial3D:
		var bm: BaseMaterial3D = surf_mat as BaseMaterial3D
		var rg_m := ShaderMaterial.new()
		rg_m.shader = _rigid_dbg_shader
		rg_m.set_shader_parameter("dbg_mode", mode)
		rg_m.set_shader_parameter("slot_col", audit_col)
		if bm.albedo_texture != null:
			rg_m.set_shader_parameter("tex", bm.albedo_texture)
		if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
			rg_m.set_shader_parameter("alpha_cut", bm.alpha_scissor_threshold)
		rg_m.set_shader_parameter("rough", bm.roughness)
		rg_m.set_shader_parameter("metal", bm.metallic)
		if bm.roughness_texture != null:
			rg_m.set_shader_parameter("has_orm", true)
			rg_m.set_shader_parameter("orm_tex", bm.roughness_texture)
		return rg_m

	var fb_m := ShaderMaterial.new()
	fb_m.shader = _rigid_dbg_shader
	fb_m.set_shader_parameter("dbg_mode", mode)
	fb_m.set_shader_parameter("slot_col", audit_col)
	return fb_m


# ---------------------------------------------------------------------------
# RGB Layer-Segmentation Pixel-Bleed Analyzer
# ---------------------------------------------------------------------------

static func analyze_rgb_audit_image(img: Image, crop_torso_band: bool = true) -> Dictionary:
	if img == null or img.is_empty():
		return {"total_px": 0, "skin_magenta_px": 0, "torso_skin_bleed_px": 0, "under_cyan_px": 0, "outer_lime_px": 0}
	var w: int = img.get_width()
	var h: int = img.get_height()
	var skin_px: int = 0
	var torso_bleed_px: int = 0
	var cyan_px: int = 0
	var lime_px: int = 0
	var fg_px: int = 0

	# Central trunk window (excludes head/face at top and hands/ankles at outer edges/bottom)
	var x0: int = int(float(w) * 0.38)
	var x1: int = int(float(w) * 0.62)
	var y0: int = int(float(h) * 0.30)
	var y1: int = int(float(h) * 0.62)

	for y: int in range(0, h, 2):
		for x: int in range(0, w, 2):
			var c: Color = img.get_pixel(x, y)
			var is_magenta: bool = c.r > 0.68 and c.b > 0.68 and c.g < 0.22
			var is_cyan: bool = c.b > 0.68 and c.g > 0.55 and c.r < 0.22
			var is_lime: bool = c.g > 0.68 and c.r < 0.32 and c.b < 0.42
			if is_magenta or is_cyan or is_lime or (c.r + c.g + c.b > 0.95):
				fg_px += 1
			if is_magenta:
				skin_px += 1
				if crop_torso_band and x >= x0 and x <= x1 and y >= y0 and y <= y1:
					torso_bleed_px += 1
			elif is_cyan:
				cyan_px += 1
			elif is_lime:
				lime_px += 1

	return {
		"width": w,
		"height": h,
		"sampled_fg_px": fg_px,
		"skin_magenta_px": skin_px,
		"torso_skin_bleed_px": torso_bleed_px,
		"under_cyan_px": cyan_px,
		"outer_lime_px": lime_px,
	}
