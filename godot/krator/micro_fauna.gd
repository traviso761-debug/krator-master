extends Node3D
## GPU-Animated Ambient Jungle & Dense-Air Biome Micro-Fauna (`godot/krator/micro_fauna.gd`).
## Zero per-frame CPU iteration: orbital/figure-8 trajectories and hinged wing-flapping run 100% in vertex shaders.
## Supports 4 guilds:
##   1. `MicroButterflies`  — iridescent morpho, emerald swallowtail & heliconia butterflies around blooms & sun-gaps
##   2. `MicroDragonflies`  — rapid-wing river skimmers & dense-air canopy darts hovering over streams, pools & clearings
##   3. `MicroFireflies`    — bioluminescent dusk/night/eclipse lantern-beetles pulsing in damp glades
##   4. `CanopySkyRays`     — high-altitude 1.9 atm aero-manta sky-rays wheeling in banked flocks above emergent crowns.

var butterfly_mmi: MultiMeshInstance3D = null
var dragonfly_mmi: MultiMeshInstance3D = null
var firefly_mmi: MultiMeshInstance3D = null
var skyray_mmi: MultiMeshInstance3D = null

var _butterfly_mat: ShaderMaterial = null
var _dragonfly_mat: ShaderMaterial = null
var _firefly_mat: ShaderMaterial = null
var _skyray_mat: ShaderMaterial = null

var counts: Dictionary = {
	"butterflies": 0,
	"dragonflies": 0,
	"fireflies": 0,
	"skyrays": 0,
}


func setup_hyperjungle_valley(layout: RefCounted) -> void:
	_ensure_materials_and_meshes()

	var bf_xforms: Array[Transform3D] = []
	var bf_cols: Array[Color] = []
	var bf_cust: Array[Color] = []

	var df_xforms: Array[Transform3D] = []
	var df_cols: Array[Color] = []
	var df_cust: Array[Color] = []

	var ff_xforms: Array[Transform3D] = []
	var ff_cols: Array[Color] = []
	var ff_cust: Array[Color] = []

	var sr_xforms: Array[Transform3D] = []
	var sr_cols: Array[Color] = []
	var sr_cust: Array[Color] = []

	var rng := RandomNumberGenerator.new()
	rng.seed = 0x58FA01A

	var bf_palette: Array[Color] = [
		Color(0.14, 0.56, 0.98, 1.0), # Electric Morpho Blue
		Color(0.18, 0.88, 0.52, 1.0), # Quetzal Emerald Swallowtail
		Color(0.96, 0.42, 0.14, 1.0), # Heliconia Flame-Wing
		Color(0.96, 0.84, 0.20, 1.0), # Sun-Sulphur Gold
		Color(0.88, 0.26, 0.72, 1.0), # Orchid Magenta
	]

	for i: int in range(420):
		var ang: float = rng.randf() * TAU
		var rad: float = sqrt(rng.randf()) * 680.0
		var wx: float = cos(ang) * rad
		var wz: float = sin(ang) * rad
		var gy: float = float(layout.call("terrain_h", wx, wz))
		var wy: float = gy + rng.randf_range(1.1, 4.2)
		var plats_v: Variant = layout.get("plats")
		var plats: Array = plats_v as Array if plats_v is Array else []
		if i % 3 == 0 and not plats.is_empty():
			var pl: Dictionary = plats[i % plats.size()]
			var pr: float = float(pl.get("R", 14.0))
			var pa: float = rng.randf() * TAU
			wx = float(pl["x"]) + cos(pa) * (pr * rng.randf_range(0.55, 1.08))
			wz = float(pl["z"]) + sin(pa) * (pr * rng.randf_range(0.55, 1.08))
			wy = float(pl["y"]) + rng.randf_range(1.2, 3.8)
		var sc: float = rng.randf_range(0.26, 0.48)
		bf_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc, sc, sc)), Vector3(wx, wy, wz)))
		bf_cols.append(bf_palette[i % bf_palette.size()])
		bf_cust.append(Color(rng.randf(), rng.randf_range(1.6, 5.2), rng.randf_range(0.45, 1.15), rng.randf()))

	var r_len: float = float(layout.get("river_len"))
	for i: int in range(220):
		var s_riv: float = rng.randf_range(260.0, r_len - 260.0)
		var rp: Dictionary = layout.call("river_at", s_riv)
		var hw: float = float(layout.call("river_half_at", s_riv)) if layout.has_method("river_half_at") else 18.0
		var wl: float = float(layout.call("river_level", s_riv)) if layout.has_method("river_level") else 0.0
		var lat: float = rng.randf_range(-hw * 0.95, hw * 0.95)
		var nx: float = -float(rp.get("tz", 0.0))
		var nz: float = float(rp.get("tx", 1.0))
		var wx2: float = float(rp["x"]) + nx * lat
		var wz2: float = float(rp["z"]) + nz * lat
		var wy2: float = wl + rng.randf_range(0.55, 2.6)
		var sc2: float = rng.randf_range(0.32, 0.56)
		df_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc2, sc2, sc2)), Vector3(wx2, wy2, wz2)))
		var d_col := Color(0.12, 0.86, 0.88, 1.0) if (i % 2 == 0) else Color(0.92, 0.58, 0.18, 1.0)
		df_cols.append(d_col)
		df_cust.append(Color(rng.randf(), rng.randf_range(2.2, 6.8), rng.randf_range(0.8, 1.65), rng.randf()))

	for i: int in range(360):
		var ang3: float = rng.randf() * TAU
		var rad3: float = sqrt(rng.randf()) * 640.0
		var wx3: float = cos(ang3) * rad3
		var wz3: float = sin(ang3) * rad3
		var gy3: float = float(layout.call("terrain_h", wx3, wz3))
		var wy3: float = gy3 + rng.randf_range(0.8, 5.5)
		var sc3: float = rng.randf_range(0.10, 0.20)
		ff_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc3, sc3, sc3)), Vector3(wx3, wy3, wz3)))
		var f_col := Color(0.58, 1.0, 0.28, 1.0) if (i % 3 != 0) else Color(0.20, 0.96, 0.84, 1.0)
		ff_cols.append(f_col)
		ff_cust.append(Color(rng.randf(), rng.randf_range(1.2, 3.6), rng.randf_range(0.35, 0.85), rng.randf()))

	for fl: int in range(8):
		var fang: float = float(fl) / 8.0 * TAU + 0.35
		var frad: float = rng.randf_range(280.0, 780.0)
		var fcx: float = cos(fang) * frad
		var fcz: float = sin(fang) * frad
		var fcy: float = rng.randf_range(215.0, 295.0)
		var n_rays: int = rng.randi_range(6, 10)
		var dir_sgn: float = 1.0 if (fl % 2 == 0) else -1.0
		for k: int in range(n_rays):
			var sc4: float = rng.randf_range(5.8, 9.6)
			var ry_off: float = rng.randf_range(-12.0, 12.0)
			sr_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc4, sc4, sc4)), Vector3(fcx, fcy + ry_off, fcz)))
			var r_tint := Color(0.36, 0.44, 0.50, 1.0).lerp(Color(0.46, 0.42, 0.36, 1.0), rng.randf())
			sr_cols.append(r_tint)
			var orb_r: float = rng.randf_range(68.0, 145.0)
			var ang_spd: float = dir_sgn * rng.randf_range(0.085, 0.145)
			sr_cust.append(Color(rng.randf(), orb_r, ang_spd, rng.randf()))

	_populate_mmi(butterfly_mmi, bf_xforms, bf_cols, bf_cust)
	_populate_mmi(dragonfly_mmi, df_xforms, df_cols, df_cust)
	_populate_mmi(firefly_mmi, ff_xforms, ff_cols, ff_cust)
	_populate_mmi(skyray_mmi, sr_xforms, sr_cols, sr_cust)

	counts["butterflies"] = bf_xforms.size()
	counts["dragonflies"] = df_xforms.size()
	counts["fireflies"] = ff_xforms.size()
	counts["skyrays"] = sr_xforms.size()


func setup_for_biome_station(biome_id: String, sampler: RefCounted) -> void:
	_ensure_materials_and_meshes()
	var bid := biome_id.to_lower()
	var sid: String = str(sampler.get("station_id")).to_lower() if sampler != null else ""
	var stand: String = str(sampler.get("stand_mode")) if sampler != null else "open"
	var is_dense_ringsea := bid in [
		"savage-hyperjungle", "northern-hyperjungle", "nwbay", "k-guilin", "swbay", "ringisles", "hyperjungle"
	] or (bid == "throne" and sid not in ["caldera-rim", "ash-plume"]) or (bid == "geyser" and sid in ["steampits", "cove", "stills", "corona"]) or (bid == "korona" and sid in ["planthell", "hollow", "sima"]) or (bid == "clivobredos" and sid in ["bells", "tin-flume"])
	var is_lush := is_dense_ringsea or bid in [
		"eastabyss", "batteredisle", "catch", "oidong", "ehighlands", "xanadu", "rift", "bowl-sedesert"
	] or (bid == "opalvalley" and sid != "glacier") or (bid == "highrift" and sid in ["valley", "mirror"]) or (bid == "geyser" and sid == "basin") or (bid == "korona" and sid in ["basin", "summit", "silkhead"]) or (bid == "clivobredos" and sid in ["mouths", "mariobredos", "stair"])
	if not is_lush or (stand == "treeless" and bid not in ["korona", "clivobredos"]) or sid == "caldera-rim":
		_populate_mmi(butterfly_mmi, [], [], [])
		_populate_mmi(dragonfly_mmi, [], [], [])
		_populate_mmi(firefly_mmi, [], [], [])
		_populate_mmi(skyray_mmi, [], [], [])
		counts = {"butterflies": 0, "dragonflies": 0, "fireflies": 0, "skyrays": 0}
		return

	var cbox: Vector4 = sampler.get("core_box") if sampler != null else Vector4(-240.0, -240.0, 240.0, 240.0)
	var cx0: float = minf(cbox.x + 26.0, cbox.z - 26.0)
	var cx1: float = maxf(cbox.x + 26.0, cbox.z - 26.0)
	var cz0: float = minf(cbox.y + 26.0, cbox.w - 26.0)
	var cz1: float = maxf(cbox.y + 26.0, cbox.w - 26.0)
	var mid_x: float = 0.5 * (cx0 + cx1)
	var mid_z: float = 0.5 * (cz0 + cz1)

	var rng := RandomNumberGenerator.new()
	rng.seed = ((bid + ":" + sid).hash() & 0x7FFFFFFF) + 9103
	var bf_xforms: Array[Transform3D] = []
	var bf_cols: Array[Color] = []
	var bf_cust: Array[Color] = []
	var df_xforms: Array[Transform3D] = []
	var df_cols: Array[Color] = []
	var df_cust: Array[Color] = []
	var ff_xforms: Array[Transform3D] = []
	var ff_cols: Array[Color] = []
	var ff_cust: Array[Color] = []
	var sr_xforms: Array[Transform3D] = []
	var sr_cols: Array[Color] = []
	var sr_cust: Array[Color] = []

	var n_bf: int = 240 if is_dense_ringsea else (160 if bid in ["eastabyss", "batteredisle"] else 85)
	var bf_pal: Array[Color] = [
		Color(0.14, 0.56, 0.98),
		Color(0.18, 0.88, 0.52),
		Color(0.96, 0.44, 0.14),
		Color(0.95, 0.84, 0.22),
		Color(0.88, 0.26, 0.72),
	]
	if bid == "opalvalley":
		bf_pal = [
			Color(0.24, 0.90, 0.88),
			Color(0.68, 0.48, 0.96),
			Color(0.92, 0.96, 1.00),
			Color(0.22, 0.76, 0.96),
			Color(0.96, 0.62, 0.78),
		]
	elif bid == "oidong":
		bf_pal = [
			Color(0.98, 0.78, 0.86),
			Color(0.96, 0.95, 0.92),
			Color(0.56, 0.88, 0.78),
			Color(0.84, 0.76, 0.94),
			Color(0.96, 0.86, 0.62),
		]
	elif bid == "korona":
		bf_pal = [
			Color(0.18, 0.94, 0.86),
			Color(0.96, 0.24, 0.30),
			Color(0.98, 0.76, 0.16),
			Color(0.24, 0.88, 0.44),
			Color(0.82, 0.36, 0.94),
		]
	for i: int in range(n_bf):
		var wx: float = rng.randf_range(cx0, cx1)
		var wz: float = rng.randf_range(cz0, cz1)
		var gh: float = float(sampler.call("terrain_h", wx, wz))
		var wh: float = float(sampler.call("water_h", wx, wz))
		if wh > gh + 0.08:
			var sc_d: float = rng.randf_range(0.32, 0.58)
			df_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc_d, sc_d, sc_d)), Vector3(wx, wh + rng.randf_range(0.5, 2.2), wz)))
			df_cols.append(Color(0.14, 0.86, 0.88) if (i % 2 == 0) else Color(0.92, 0.58, 0.18))
			df_cust.append(Color(rng.randf(), rng.randf_range(2.0, 5.8), rng.randf_range(0.8, 1.55), rng.randf()))
			continue
		var sc_b: float = rng.randf_range(0.26, 0.48)
		bf_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc_b, sc_b, sc_b)), Vector3(wx, gh + rng.randf_range(1.0, 4.0), wz)))
		bf_cols.append(bf_pal[i % bf_pal.size()])
		bf_cust.append(Color(rng.randf(), rng.randf_range(1.5, 4.8), rng.randf_range(0.45, 1.10), rng.randf()))
		if is_dense_ringsea and i % 4 == 0:
			var sc_dc: float = rng.randf_range(0.34, 0.62)
			df_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc_dc, sc_dc, sc_dc)), Vector3(wx, gh + rng.randf_range(1.2, 3.4), wz)))
			df_cols.append(Color(0.14, 0.88, 0.82) if (i % 8 == 0) else Color(0.94, 0.62, 0.16))
			df_cust.append(Color(rng.randf(), rng.randf_range(2.2, 6.2), rng.randf_range(0.85, 1.60), rng.randf()))
		if i % 2 == 0 and bid != "clivobredos":
			# Clivobredos canon rule (owner, 2026-11-02): NOTHING GLOWS — zero bioluminescent fireflies!
			var sc_f: float = rng.randf_range(0.09, 0.18)
			ff_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc_f, sc_f, sc_f)), Vector3(wx, gh + rng.randf_range(0.8, 4.4), wz)))
			ff_cols.append(Color(0.56, 1.0, 0.30) if (i % 3 != 0) else Color(0.20, 0.96, 0.84))
			ff_cust.append(Color(rng.randf(), rng.randf_range(1.2, 3.4), rng.randf_range(0.35, 0.82), rng.randf()))

	var has_sky_rays := bid in [
		"savage-hyperjungle", "northern-hyperjungle", "nwbay", "k-guilin", "swbay", "ringisles", "hyperjungle"
	] or (bid == "throne" and sid in ["kipuka-frontier", "geyser-spice-isle", "elfin-cloud"]) or (bid == "geyser" and sid in ["steampits", "cove", "stills", "corona"])
	if has_sky_rays:
		var base_gy: float = maxf(float(sampler.call("terrain_h", mid_x, mid_z)), float(sampler.call("water_h", mid_x, mid_z)))
		for fl: int in range(4):
			var fcx: float = mid_x + cos(float(fl) * PI * 0.5 + 0.4) * 145.0
			var fcz: float = mid_z + sin(float(fl) * PI * 0.5 + 0.4) * 145.0
			for k: int in range(6):
				var sc_r: float = rng.randf_range(5.6, 9.2)
				var alt_y: float = base_gy + rng.randf_range(135.0, 215.0)
				sr_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(sc_r, sc_r, sc_r)), Vector3(fcx, alt_y, fcz)))
				sr_cols.append(Color(0.36, 0.45, 0.52).lerp(Color(0.46, 0.42, 0.38), rng.randf()))
				sr_cust.append(Color(rng.randf(), rng.randf_range(55.0, 115.0), (1.0 if fl % 2 == 0 else -1.0) * 0.11, rng.randf()))

	_populate_mmi(butterfly_mmi, bf_xforms, bf_cols, bf_cust)
	_populate_mmi(dragonfly_mmi, df_xforms, df_cols, df_cust)
	_populate_mmi(firefly_mmi, ff_xforms, ff_cols, ff_cust)
	_populate_mmi(skyray_mmi, sr_xforms, sr_cols, sr_cust)
	counts = {
		"butterflies": bf_xforms.size(),
		"dragonflies": df_xforms.size(),
		"fireflies": ff_xforms.size(),
		"skyrays": sr_xforms.size(),
	}


func update_time_of_day(sun_alt_rad: float, eclipse_factor: float = 0.0, rain_factor: float = 0.0) -> void:
	var night_k: float = maxf(clampf((0.16 - sun_alt_rad) / 0.28, 0.0, 1.0), eclipse_factor * 0.90)
	var day_active: float = clampf(1.0 - night_k * 0.85 - rain_factor * 0.70, 0.08, 1.0)
	if _butterfly_mat != null:
		_butterfly_mat.set_shader_parameter("activity", day_active)
	if _dragonfly_mat != null:
		_dragonfly_mat.set_shader_parameter("activity", clampf(1.0 - night_k * 0.75 - rain_factor * 0.50, 0.12, 1.0))
	if _firefly_mat != null:
		_firefly_mat.set_shader_parameter("night_glow", clampf(night_k * 1.15, 0.0, 1.0))
	if firefly_mmi != null:
		firefly_mmi.visible = night_k > 0.04 and counts.get("fireflies", 0) > 0


static func _populate_mmi(mmi: MultiMeshInstance3D, xforms: Array[Transform3D], cols: Array[Color], cust: Array[Color]) -> void:
	if mmi == null or mmi.multimesh == null:
		return
	var n: int = xforms.size()
	mmi.multimesh.instance_count = n
	mmi.visible = n > 0
	if n == 0:
		return
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	for i: int in range(n):
		mmi.multimesh.set_instance_transform(i, xforms[i])
		mmi.multimesh.set_instance_color(i, cols[i])
		mmi.multimesh.set_instance_custom_data(i, cust[i])
		var p: Vector3 = xforms[i].origin
		bmin = bmin.min(p)
		bmax = bmax.max(p)
	var pad := Vector3(180.0, 60.0, 180.0)
	mmi.custom_aabb = AABB(bmin - pad, (bmax - bmin) + pad * 2.0)


func _ensure_materials_and_meshes() -> void:
	if butterfly_mmi != null:
		return

	var wing_tex: ImageTexture = _build_butterfly_wing_tex()

	# 1. Butterfly Flit + Hinged Wing Shader
	var bf_sh := Shader.new()
	bf_sh.code = """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

uniform sampler2D wing_tex : source_color, filter_linear_mipmap;
uniform float activity = 1.0;

varying vec3 v_col;

void vertex() {
	v_col = COLOR.rgb;
	float ph = INSTANCE_CUSTOM.x * 6.2831853;
	float rad = INSTANCE_CUSTOM.y * activity;
	float spd = INSTANCE_CUSTOM.z;
	float t = TIME * spd + ph;

	float span = abs(VERTEX.x);
	if (span > 0.03) {
		float flap = sin(TIME * (11.5 + INSTANCE_CUSTOM.w * 4.5) + ph * 3.0) * 0.95;
		float sgn = sign(VERTEX.x);
		float ca = cos(flap);
		float sa = sin(flap);
		vec2 xy = vec2(sgn * span * ca, VERTEX.y + span * sa);
		VERTEX.x = xy.x;
		VERTEX.y = xy.y;
	}

	vec3 local_p = VERTEX;
	vec3 offset = vec3(cos(t) * rad, sin(t * 2.3 + ph) * (0.45 * activity), sin(t * 1.5) * rad * 0.82);
	vec3 vel = vec3(-sin(t) * rad, 0.0, 1.5 * cos(t * 1.5) * rad * 0.82);
	float hd = atan(vel.x, vel.z);
	float ch = cos(hd);
	float sh = sin(hd);
	vec3 rot_p = vec3(local_p.x * ch + local_p.z * sh, local_p.y, -local_p.x * sh + local_p.z * ch);
	float cam_d = length((MODEL_MATRIX * vec4(offset, 1.0)).xyz - CAMERA_POSITION_WORLD);
	VERTEX = rot_p * smoothstep(3.2, 6.8, cam_d) + offset;
}

void fragment() {
	vec4 wt = texture(wing_tex, UV);
	ALPHA = wt.a;
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	float irid = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.0) * 0.35;
	ALBEDO = v_col * wt.rgb + v_col * irid;
	ROUGHNESS = 0.36;
	SPECULAR = 0.62;
	BACKLIGHT = v_col * 0.55;
}
"""
	_butterfly_mat = ShaderMaterial.new()
	_butterfly_mat.shader = bf_sh
	_butterfly_mat.set_shader_parameter("wing_tex", wing_tex)

	# 2. Dragonfly Rapid-Buzz Skimmer Shader
	var df_sh := Shader.new()
	df_sh.code = """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

uniform float activity = 1.0;
varying vec3 v_col;
varying float v_is_wing;

void vertex() {
	v_col = COLOR.rgb;
	v_is_wing = UV.y;
	float ph = INSTANCE_CUSTOM.x * 6.2831853;
	float rad = INSTANCE_CUSTOM.y * activity;
	float spd = INSTANCE_CUSTOM.z;
	float t = TIME * spd + ph;

	float span = abs(VERTEX.x);
	if (span > 0.025) {
		float flap = sin(TIME * 34.0 + ph * 5.0 + VERTEX.z * 8.0) * 0.42;
		VERTEX.y += span * sin(flap);
		VERTEX.x = sign(VERTEX.x) * span * cos(flap);
	}

	float dart_t = t + 0.38 * sin(t * 2.0);
	vec3 offset = vec3(cos(dart_t) * rad, sin(t * 3.1) * 0.18, sin(dart_t * 1.25) * rad);
	vec3 vel = vec3(-sin(dart_t), 0.0, 1.25 * cos(dart_t * 1.25));
	float hd = atan(vel.x, vel.z);
	float ch = cos(hd);
	float sh = sin(hd);
	vec3 lp = VERTEX;
	vec3 rot_d = vec3(lp.x * ch + lp.z * sh, lp.y, -lp.x * sh + lp.z * ch);
	float cam_dd = length((MODEL_MATRIX * vec4(offset, 1.0)).xyz - CAMERA_POSITION_WORLD);
	VERTEX = rot_d * smoothstep(3.0, 6.2, cam_dd) + offset;
}

void fragment() {
	ALBEDO = mix(v_col, vec3(0.82, 0.94, 0.98), v_is_wing * 0.65);
	ROUGHNESS = mix(0.22, 0.12, v_is_wing);
	METALLIC = mix(0.55, 0.15, v_is_wing);
	SPECULAR = 0.75;
}
"""
	_dragonfly_mat = ShaderMaterial.new()
	_dragonfly_mat.shader = df_sh

	# 3. Bioluminescent Firefly / Lantern-Gnat Shader
	var ff_sh := Shader.new()
	ff_sh.code = """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform float night_glow = 0.0;
varying vec3 v_col;
varying float v_pulse;

void vertex() {
	v_col = COLOR.rgb;
	float ph = INSTANCE_CUSTOM.x * 6.2831853;
	float rad = INSTANCE_CUSTOM.y;
	float spd = INSTANCE_CUSTOM.z;
	float t = TIME * spd + ph;
	v_pulse = (0.35 + 0.65 * max(0.0, sin(TIME * (2.2 + INSTANCE_CUSTOM.w * 2.4) + ph * 4.0))) * night_glow;

	vec3 center_w = (MODEL_MATRIX * vec4(vec3(cos(t) * rad, sin(t * 1.7 + ph) * 0.85, sin(t * 1.3) * rad), 1.0)).xyz;
	vec3 cam_r = INV_VIEW_MATRIX[0].xyz;
	vec3 cam_u = INV_VIEW_MATRIX[1].xyz;
	float sc = length(MODEL_MATRIX[0].xyz);
	vec3 wp = center_w + (cam_r * VERTEX.x + cam_u * VERTEX.y) * sc;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}

void fragment() {
	float d = length(UV * 2.0 - 1.0);
	float glow = smoothstep(1.0, 0.08, d);
	ALBEDO = v_col * glow * glow * v_pulse * 2.4;
	ALPHA = glow * v_pulse;
}
"""
	_firefly_mat = ShaderMaterial.new()
	_firefly_mat.shader = ff_sh

	# 4. High-Canopy Manta Sky-Ray Orbital Flock Shader (`58-biome-hyperjungle-fauna.js` twin)
	var sr_sh := Shader.new()
	sr_sh.code = """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

varying vec3 v_col;
varying float v_belly;

void vertex() {
	v_col = COLOR.rgb;
	v_belly = clamp(-NORMAL.y * 0.5 + 0.5, 0.0, 1.0);
	float ph = INSTANCE_CUSTOM.x * 6.2831853;
	float orb_r = INSTANCE_CUSTOM.y;
	float w_spd = INSTANCE_CUSTOM.z;
	float t = TIME * w_spd + ph;

	float span = abs(VERTEX.x);
	if (span > 0.08) {
		float wave = sin(TIME * 2.35 + ph * 3.0 - span * 1.8 + VERTEX.z * 1.2) * 0.16 * span;
		VERTEX.y += wave;
	}

	float inv_sc = 1.0 / max(length(MODEL_MATRIX[0].xyz), 0.01);
	vec3 orb_off = vec3(cos(t) * orb_r, sin(t * 2.0 + ph) * 6.5, sin(t) * orb_r * 0.84) * inv_sc;
	vec3 tan_dir = normalize(vec3(-sin(t) * sign(w_spd), 0.0, cos(t) * 0.84 * sign(w_spd)));
	float bank = -0.24 * sign(w_spd);
	float cb = cos(bank);
	float sb = sin(bank);
	vec3 banked = vec3(VERTEX.x * cb - VERTEX.y * sb, VERTEX.x * sb + VERTEX.y * cb, VERTEX.z);
	float hd = atan(tan_dir.x, tan_dir.z);
	float ch = cos(hd);
	float sh = sin(hd);
	VERTEX = vec3(banked.x * ch + banked.z * sh, banked.y, -banked.x * sh + banked.z * ch) + orb_off;
}

void fragment() {
	ALBEDO = mix(v_col * 0.78, mix(v_col * 1.35, vec3(0.76, 0.80, 0.78), 0.45), v_belly);
	ROUGHNESS = 0.52;
	SPECULAR = 0.42;
}
"""
	_skyray_mat = ShaderMaterial.new()
	_skyray_mat.shader = sr_sh

	butterfly_mmi = _create_mmi("MicroButterflies", _build_butterfly_mesh(), _butterfly_mat, 210.0)
	dragonfly_mmi = _create_mmi("MicroDragonflies", _build_dragonfly_mesh(), _dragonfly_mat, 195.0)
	firefly_mmi = _create_mmi("MicroFireflies", _build_firefly_mesh(), _firefly_mat, 220.0)
	skyray_mmi = _create_mmi("CanopySkyRays", _build_skyray_mesh(), _skyray_mat, 1850.0)
	firefly_mmi.visible = false


func _create_mmi(nm: String, mesh: Mesh, mat: Material, vis_end: float) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = vis_end
	mmi.visibility_range_end_margin = 25.0
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(mmi)
	return mmi


static func _build_butterfly_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: float in [-1.0, 1.0]:
		var p0 := Vector3(0.0, 0.0, -0.36)
		var p1 := Vector3(side * 0.52, 0.02, -0.42)
		var p2 := Vector3(side * 0.48, 0.02, 0.38)
		var p3 := Vector3(0.0, 0.0, 0.32)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(0.02, 0.10)); st.add_vertex(p0)
		st.set_uv(Vector2(0.98, 0.04)); st.add_vertex(p1 if side > 0.0 else p3)
		st.set_uv(Vector2(0.94, 0.96)); st.add_vertex(p2)
		st.set_uv(Vector2(0.02, 0.10)); st.add_vertex(p0)
		st.set_uv(Vector2(0.94, 0.96)); st.add_vertex(p2)
		st.set_uv(Vector2(0.02, 0.90)); st.add_vertex(p3 if side > 0.0 else p1)
	return st.commit()


static func _build_dragonfly_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bw: float = 0.022
	st.set_normal(Vector3.UP)
	st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(Vector3(-bw, 0.0, -0.48))
	st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(Vector3(bw, 0.0, -0.48))
	st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(Vector3(0.0, 0.015, 0.46))
	for wz_off: float in [0.16, 0.02]:
		var span: float = 0.56 if wz_off > 0.1 else 0.48
		for side: float in [-1.0, 1.0]:
			var a := Vector3(0.0, 0.01, wz_off - 0.05)
			var b := Vector3(side * span, 0.02, wz_off + 0.04)
			var c := Vector3(side * span * 0.92, 0.02, wz_off - 0.09)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(a)
			st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(b)
			st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(c)
	return st.commit()


static func _build_firefly_mesh() -> QuadMesh:
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	return q


static func _build_skyray_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nose := Vector3(0.0, 0.02, 0.48)
	var tail_base := Vector3(0.0, 0.0, -0.44)
	var tail_tip := Vector3(0.0, 0.01, -1.15)
	var spine_top := Vector3(0.0, 0.09, 0.04)
	var spine_bot := Vector3(0.0, -0.06, 0.04)
	for side: float in [-1.0, 1.0]:
		var w_tip := Vector3(side * 1.05, 0.0, -0.06)
		var horn := Vector3(side * 0.16, 0.01, 0.60)
		if side > 0.0:
			st.add_vertex(nose); st.add_vertex(w_tip); st.add_vertex(spine_top)
			st.add_vertex(spine_top); st.add_vertex(w_tip); st.add_vertex(tail_base)
			st.add_vertex(nose); st.add_vertex(horn); st.add_vertex(spine_top)
			st.add_vertex(nose); st.add_vertex(spine_bot); st.add_vertex(w_tip)
			st.add_vertex(spine_bot); st.add_vertex(tail_base); st.add_vertex(w_tip)
		else:
			st.add_vertex(nose); st.add_vertex(spine_top); st.add_vertex(w_tip)
			st.add_vertex(spine_top); st.add_vertex(tail_base); st.add_vertex(w_tip)
			st.add_vertex(nose); st.add_vertex(spine_top); st.add_vertex(horn)
			st.add_vertex(nose); st.add_vertex(w_tip); st.add_vertex(spine_bot)
			st.add_vertex(spine_bot); st.add_vertex(w_tip); st.add_vertex(tail_base)
	st.add_vertex(tail_base + Vector3(-0.03, 0.0, 0.0))
	st.add_vertex(tail_base + Vector3(0.03, 0.0, 0.0))
	st.add_vertex(tail_tip)
	st.generate_normals()
	return st.commit()


static func _build_butterfly_wing_tex() -> ImageTexture:
	var sz: int = 128
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for py: int in range(sz):
		var v: float = float(py) / float(sz - 1)
		for px: int in range(sz):
			var u: float = float(px) / float(sz - 1)
			var lobe_fore: float = exp(-pow((v - 0.30) / 0.28, 2.0)) * 0.96
			var lobe_hind: float = exp(-pow((v - 0.74) / 0.24, 2.0)) * 0.82
			var max_u: float = maxf(lobe_fore, lobe_hind) + 0.03 * sin(v * 28.0)
			if u > max_u or v < 0.04 or v > 0.96:
				img.set_pixel(px, py, Color(0.0, 0.0, 0.0, 0.0))
				continue
			var edge_d: float = max_u - u
			var rim_dark: float = smoothstep(0.0, 0.09, edge_d)
			var vein: float = absf(sin((v - 0.48) * 18.0 - u * 4.5))
			var vein_k: float = lerpf(0.42, 1.0, smoothstep(0.0, 0.18, vein))
			var eye_d: float = Vector2(u - 0.64, v - 0.30).length()
			var shade: float = lerpf(0.18, 1.0, rim_dark) * vein_k
			if eye_d < 0.085:
				shade = 1.25 if eye_d < 0.038 else 0.22
			img.set_pixel(px, py, Color(shade, shade, shade, 1.0))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Spawns a Phase 6 `#version 450` Vulkan `RenderingDevice` GLSL compute-shader 3D boids flock/school (`KratorFaunaLod.GpuBoidsFlock`)
## under this `MicroFauna` node (with deterministic CPU fallback when headless).
func spawn_gpu_boids_flock(p_count := 128, p_anchor := Vector3(0.0, 24.0, 0.0), p_radius := 22.0, opts := {}) -> Node3D:
	var flock := KratorFaunaLod.create_boids_flock(self, p_count, p_anchor, p_radius, opts)
	counts["gpu_boids"] = int(counts.get("gpu_boids", 0)) + flock.count
	return flock

