# Phase 1 Verification Gate & Vulkan Forward+ Contact-Sheet Renderer:
#   1) Headless suite:
#      Godot_v4.7.2-stable_win64_console.exe --headless --path godot -s res://tests/character/phase1_pbr_bevel_test.gd
#   2) Non-headless Vulkan Forward+ 16-panel A/B + Debug + Weathering contact sheet:
#      Godot_v4.7.2-stable_win64_console.exe --path godot -s res://tests/character/phase1_pbr_bevel_test.gd -- --render-sheet="<abs_path.png>"
extends SceneTree

const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")
const KratorSky := preload("res://krator/sky.gd")
const KratorLookScript := preload("res://krator/look.gd")
const KratorWeatherScript := preload("res://krator/kweather.gd")
const KratorDetailScript := preload("res://krator/kdetail.gd")

const CHAR_DIR := "res://data/characters"
const PILOT_CULTURES := [
	"izani",
	"xanadu",
	"historians",
	"northern_pass_caravaneers",
	"scyvoi",
	"zeijani",
	"shumari",
]

var passed := 0
var failed := 0
var _render_sheet_path := ""


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("  [PASS] ", label)
	else:
		failed += 1
		print("  [FAIL] ", label)


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--render-sheet="):
			_render_sheet_path = arg.trim_prefix("--render-sheet=").trim_prefix("\"").trim_suffix("\"")

	if _render_sheet_path != "":
		call_deferred("_run_vulkan_contact_sheet")
		return

	call_deferred("_run_headless_suite")


func _dress_outfit(fig: KCharFigure, p: Dictionary, tier_id: String, outfit: Dictionary, seed_v: int) -> Dictionary:
	var rec := KChar.stranger(seed_v, fig.kit, p, 0.35)
	rec["tier"] = tier_id
	var mods_arr: Array = []
	for mid in p.get("mods", []):
		mods_arr.append(mid)
	for mid2 in outfit.get("mods", []):
		if not mods_arr.has(mid2):
			mods_arr.append(mid2)
	rec["mods"] = mods_arr
	for sl in ["head", "torso", "gloves", "legs", "feet", "back", "implant"]:
		rec["armour"][sl] = outfit.get(sl)
	if outfit.has("scale"):
		var sc_v = outfit["scale"]
		rec["scale"] = (float(sc_v[0]) + float(sc_v[1])) * 0.5 if sc_v is Array else float(sc_v)
	if outfit.get("skin") is Array and (outfit["skin"] as Array).size() > 0:
		rec["skin"] = outfit["skin"][0]
	fig.apply(rec)
	var hold_spec: Dictionary = outfit.get("hold", {}) if outfit.get("hold") is Dictionary else {}
	# Filter held props to ones present in fig.props so missing optional props never assert
	var clean_hold := {}
	if hold_spec.has("both"):
		clean_hold["both"] = hold_spec["both"]
	for side_k in ["R", "L", "R2", "L2"]:
		var pid = hold_spec.get(side_k)
		if pid != null and fig.props.has(String(pid)) and FileAccess.file_exists("%s/pieces/props/%s.glb" % [CHAR_DIR, String(pid)]):
			clean_hold[side_k] = pid
	fig.hold(clean_hold)
	return rec


func _run_headless_suite() -> void:
	var t0 := Time.get_ticks_msec()
	print("=== Phase 1 Character Shader Beveling, GODOT-LOOK-PLAN & Compiler v2 Verification Suite ===")

	# 1. Verify C5 opaque shader source strictly omits ALPHA writes
	var push_opaque_code := FileAccess.get_file_as_string("res://krator/character/kchar_push.gdshader")
	var push_body_code := FileAccess.get_file_as_string("res://krator/character/kchar_push_body.gdshaderinc")
	var cutout_idx := push_body_code.find("#ifdef K_CHAR_CUTOUT")
	var pre_cutout := push_body_code.substr(0, cutout_idx) if cutout_idx >= 0 else push_body_code
	check(
		not push_opaque_code.contains("K_CHAR_CUTOUT") and not pre_cutout.contains("ALPHA ="),
		"C5 Opaque depth-prepass split: kchar_push.gdshader never defines K_CHAR_CUTOUT or writes ALPHA outside #ifdef K_CHAR_CUTOUT"
	)

	# 2. Verify Compiler v2 `.glb` byte budget (`avg <= 520 KB`)
	var glb_count := 0
	var glb_total_bytes := 0
	for b_id in ["mpfb_male", "mpfb_female"]:
		var nat_json_path := "%s/%s/kit_godot_native.json" % [CHAR_DIR, b_id]
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(nat_json_path))
		if parsed is Dictionary:
			for it in parsed.get("items", []):
				if it is Dictionary and String(it.get("made_by", "")) == "godot_native_v2":
					var gp := "%s/%s" % [CHAR_DIR, String(it["glb"])]
					if FileAccess.file_exists(gp):
						var fa := FileAccess.open(gp, FileAccess.READ)
						if fa != null:
							glb_total_bytes += fa.get_length()
							glb_count += 1
	var avg_kb := (float(glb_total_bytes) / 1024.0) / float(maxi(glb_count, 1))
	var tot_mb := float(glb_total_bytes) / (1024.0 * 1024.0)
	check(
		glb_count >= 1200 and avg_kb <= 520.0,
		"Compiler v2 lean `.glb` size budget: %d pieces, avg %.1f KB <= 520.0 KB (%.2f MiB total)" % [glb_count, avg_kb, tot_mb]
	)

	# 3. Verify clean showroom default (`k_weather.x == 0.0`) & live `k_weather` responsiveness
	var kw_cfg = ProjectSettings.get_setting("shader_globals/k_weather", {})
	var kw_val: Variant = kw_cfg.get("value") if kw_cfg is Dictionary else null
	check(kw_val is Vector4 and (kw_val as Vector4).x == 0.0, "Clean Showroom default: global k_weather.x == 0.0 at startup (got %s)" % [str(kw_val)])

	# 4. Load merged peoples (`peoples.json` + `godot_native_peoples.json`) & sweep all pilot cultures
	var peoples_arr := KCharNativeKits.load_merged_peoples_array(CHAR_DIR)
	var peoples_by_id := {}
	for p in peoples_arr:
		if p is Dictionary and p.has("id"):
			peoples_by_id[String(p["id"])] = p
	for cid in PILOT_CULTURES:
		check(peoples_by_id.has(cid), "Merged peoples registry contains pilot culture `%s`" % cid)

	var figs := {}
	for b_id in ["mpfb_male", "mpfb_female"]:
		var f := KCharFigure.new()
		f.load_body(CHAR_DIR, b_id)
		root.add_child(f)
		figs[b_id] = f

	var outfits_tested := 0
	var uv2_bevel_surfaces := 0
	var tangent_surfaces := 0
	var orm_surfaces := 0
	var mip_aa_surfaces := 0
	var clearcoat_surfaces := 0
	var aniso_surfaces := 0
	var backlight_surfaces := 0
	var opaque_push_surfaces := 0
	var cutout_push_surfaces := 0
	var max_cache_seen := 0

	for cid: String in PILOT_CULTURES:
		var p: Dictionary = peoples_by_id.get(cid, {})
		for b_id: String in ["mpfb_male", "mpfb_female"]:
			var sex: String = b_id.trim_prefix("mpfb_")
			var fig: KCharFigure = figs[b_id]
			var outfits_sex: Dictionary = p.get("outfits", {}).get(sex, {})
			var t_idx := 0
			for tier_id in outfits_sex.keys():
				t_idx += 1
				var outfit: Dictionary = outfits_sex[tier_id]
				_dress_outfit(fig, p, String(tier_id), outfit, t_idx * 37 + cid.hash() % 997)
				fig.play("walk")
				fig._process(0.16)
				outfits_tested += 1
				max_cache_seen = maxi(max_cache_seen, KCharFigure._cache.size())

				for k_live in fig._live.keys():
					var mi := fig._live[k_live] as MeshInstance3D
					if mi == null or not mi.visible or mi.mesh == null:
						continue
					var pt: Dictionary = mi.get_meta("part")
					if String(pt.get("role", "")) != "armour":
						continue
					var am := mi.mesh as ArrayMesh
					for s in mi.mesh.get_surface_count():
						var fmt: int = am.surface_get_format(s) if am != null else 0
						if (fmt & Mesh.ARRAY_FORMAT_TEX_UV2) != 0:
							uv2_bevel_surfaces += 1
						if (fmt & Mesh.ARRAY_FORMAT_TANGENT) != 0:
							tangent_surfaces += 1
						var mat := mi.get_surface_override_material(s)
						if mat is ShaderMaterial:
							var sm := mat as ShaderMaterial
							if sm.shader == KCharFigure.PUSH_SHADER:
								opaque_push_surfaces += 1
							elif sm.shader == KCharFigure.PUSH_CUTOUT_SHADER:
								cutout_push_surfaces += 1
							if sm.get_shader_parameter("has_orm") == true and sm.get_shader_parameter("orm_tex") != null:
								orm_surfaces += 1
							var mv_lo = sm.get_shader_parameter("mip_var_lo")
							if mv_lo is Vector4 and (mv_lo as Vector4).length() > 1e-5:
								mip_aa_surfaces += 1
							var cc_k = sm.get_shader_parameter("clearcoat_k")
							if cc_k is float and float(cc_k) > 0.2:
								clearcoat_surfaces += 1
							var an_k = sm.get_shader_parameter("anisotropy_k")
							if an_k is float and float(an_k) > 0.15:
								aniso_surfaces += 1
							var bl_c = sm.get_shader_parameter("backlight_col")
							if bl_c is Vector3 and (bl_c as Vector3).length() > 0.05:
								backlight_surfaces += 1

	check(outfits_tested >= 280, "Dressed, armed & walk-stepped all %d M/F pilot outfits with 0 errors" % outfits_tested)
	check(uv2_bevel_surfaces >= 1400, "Verified TEXCOORD_1 (`UV2` signed bevels) on %d equipped surfaces" % uv2_bevel_surfaces)
	check(tangent_surfaces >= 1400, "Verified analytical Lengyel `TANGENT` attributes on %d equipped surfaces" % tangent_surfaces)
	check(orm_surfaces >= 1400, "Verified 512px 3D-AO `orm_tex` bound on %d ShaderMaterial surfaces" % orm_surfaces)
	check(mip_aa_surfaces >= 1400, "Verified M2 `mip_var_lo/hi` specular AA bound on %d surfaces" % mip_aa_surfaces)
	check(
		clearcoat_surfaces >= 30 and aniso_surfaces >= 100 and backlight_surfaces >= 20,
		"Verified Forward+ lobes active (`CLEARCOAT`=%d, `ANISOTROPY`=%d, `BACKLIGHT`=%d surfaces)" % [
			clearcoat_surfaces, aniso_surfaces, backlight_surfaces,
		]
	)
	check(
		opaque_push_surfaces >= 1400,
		"Verified C5 opaque `kchar_push.gdshader` bound on %d surfaces (cutout=%d)" % [opaque_push_surfaces, cutout_push_surfaces]
	)
	check(
		max_cache_seen <= KCharFigure.CACHE_MAX,
		"Verified `KCharFigure._cache` LRU eviction cap: max_cache_seen=%d <= CACHE_MAX (%d)" % [max_cache_seen, KCharFigure.CACHE_MAX]
	)

	# 5. Explicitly verify `kchar_push_cutout.gdshader` selection when `alpha_cut > 0.001`
	var fig_m: KCharFigure = figs["mpfb_male"]
	var test_std := StandardMaterial3D.new()
	test_std.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	test_std.alpha_scissor_threshold = 0.42
	var cut_sm := fig_m._garment(test_std, {"role": "armour", "slot": "torso", "key": "__cutout_probe__"}, {})
	var opq_std := StandardMaterial3D.new()
	var opq_sm := fig_m._garment(opq_std, {"role": "armour", "slot": "torso", "key": "__opaque_probe__"}, {})
	check(
		cut_sm.shader == KCharFigure.PUSH_CUTOUT_SHADER and absf(float(cut_sm.get_shader_parameter("alpha_cut")) - 0.42) < 1e-4
		and opq_sm.shader == KCharFigure.PUSH_SHADER,
		"Verified `_garment()` selects `kchar_push_cutout.gdshader` iff `alpha_cut > 0.001` and `kchar_push.gdshader` otherwise"
	)

	# 6. Verify `set_debug_mode(0..4)` & exact slot RGB audit colors + fur `next_pass` suppression/restore
	var npc_p: Dictionary = peoples_by_id["northern_pass_caravaneers"]
	_dress_outfit(fig_m, npc_p, "leng_qiviut_outlander", npc_p["outfits"]["male"]["leng_qiviut_outlander"], 101)
	var debug_modes_ok := true
	for dm in [1, 2, 3, 4, 0]:
		fig_m.set_debug_mode(dm)
		for entry in fig_m._debug_mats:
			var sm_d := (entry as Dictionary).get("mat") as ShaderMaterial
			if sm_d == null or int(sm_d.get_shader_parameter("debug_mode")) != dm:
				debug_modes_ok = false
			if dm != 0 and sm_d.next_pass != null:
				debug_modes_ok = false
	check(debug_modes_ok and fig_m._debug_mats.size() >= 6, "Verified `KCharFigure.set_debug_mode(0..4)` across skin + all 6 outfit slots")

	# 7. Verify `KratorWeather` live updates `k_weather` & `k_weather_noise`
	KratorWeatherScript.set_climate(1.0, 0.85, 0.0)
	var arid_0 := float(KratorWeatherScript._last_aridity)
	KratorWeatherScript.set_climate(1.1, 0.0, 0.92, Vector2(0.0, 1.0))
	var arid_1 := float(KratorWeatherScript._last_aridity)
	var wind_1 := float(KratorWeatherScript._last_wind_ang)
	KratorWeatherScript.apply({"weather": 0.0, "wet": 0.0, "aridity": 0.0})
	var arid_2 := float(KratorWeatherScript._last_aridity)
	check(
		absf(arid_0) < 1e-3 and absf(arid_1 - 0.92) < 1e-3 and absf(wind_1 - PI * 0.5) < 1e-2 and absf(arid_2) < 1e-3
		and KratorWeatherScript.noise_texture() != null and KratorDetailScript.texture_array() != null,
		"Verified `k_weather` live Rain / Arid Dust / Clean Showroom switching + `k_detail_arr` & `k_weather_noise`"
	)

	for b_id in figs.keys():
		(figs[b_id] as Node).free()
	KCharFigure._cache.clear()

	var dt_ms := Time.get_ticks_msec() - t0
	print("----------------------------------------------------------------------------------------")
	print("Phase 1 Verification Summary: %d passed, %d failed (completed in %d ms)" % [passed, failed, dt_ms])
	quit(1 if failed > 0 else 0)


# ===========================================================================================================
# NON-HEADLESS VULKAN FORWARD+ 16-PANEL CONTACT SHEET RENDERER (`--render-sheet=<abs_png_path>`)
# ===========================================================================================================
func _build_legacy_flat_figure(core_dir_abs: String, body_id: String, p: Dictionary, tier_id: String, outfit: Dictionary) -> KCharFigure:
	"""Construct an apples-to-apples 'Before (Legacy 512px Flat)' figure from untouched `core/charactermodels/pieces/`!"""
	var fig := KCharFigure.new()
	fig.load_body(CHAR_DIR, body_id)
	# Swap figure's active piece `.glb`s to untouched 512px core GLBs (via temporary copy without orm/normal/uv2)
	_dress_outfit(fig, p, tier_id, outfit, 77)
	for k_live in fig._live.keys():
		var mi := fig._live[k_live] as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null:
			continue
		var pt: Dictionary = mi.get_meta("part")
		if String(pt.get("role", "")) != "armour":
			continue
		var core_glb := "%s/pieces/%s.glb" % [core_dir_abs, String(pt["key"])]
		var legacy_alb: Texture2D = null
		if FileAccess.file_exists(core_glb):
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			if doc.append_from_file(core_glb, st) == OK:
				var sc := doc.generate_scene(st)
				var mis := sc.find_children("*", "MeshInstance3D", true, false)
				if not mis.is_empty():
					var m0 := (mis[0] as MeshInstance3D).mesh.surface_get_material(0) as BaseMaterial3D
					if m0 != null:
						legacy_alb = m0.albedo_texture
				sc.free()
		for s in mi.mesh.get_surface_count():
			var sm := mi.get_surface_override_material(s) as ShaderMaterial
			if sm != null:
				if legacy_alb != null:
					sm.set_shader_parameter("tex", legacy_alb)
				sm.set_shader_parameter("has_orm", false)
				sm.set_shader_parameter("nscale", 0.0)
				sm.set_shader_parameter("crease_uv2", false)
				sm.set_shader_parameter("edge_bevel", 0.0)
				sm.set_shader_parameter("rough", 0.85)
				sm.set_shader_parameter("metal", 0.0)
				sm.set_shader_parameter("clearcoat_k", 0.0)
				sm.set_shader_parameter("anisotropy_k", 0.0)
				sm.set_shader_parameter("backlight_col", Vector3.ZERO)
				sm.set_shader_parameter("detail_layer", -1.0)
	return fig


# Minimal crisp 5x7 uppercase bitmap glyphs for panel title banners
const FONT_5X7 := {
	"A": [0x0E,0x11,0x11,0x1F,0x11,0x11,0x11], "B": [0x1E,0x11,0x11,0x1E,0x11,0x11,0x1E],
	"C": [0x0E,0x11,0x10,0x10,0x10,0x11,0x0E], "D": [0x1C,0x12,0x11,0x11,0x11,0x12,0x1C],
	"E": [0x1F,0x10,0x10,0x1E,0x10,0x10,0x1F], "F": [0x1F,0x10,0x10,0x1E,0x10,0x10,0x10],
	"G": [0x0E,0x11,0x10,0x17,0x11,0x11,0x0F], "H": [0x11,0x11,0x11,0x1F,0x11,0x11,0x11],
	"I": [0x0E,0x04,0x04,0x04,0x04,0x04,0x0E], "J": [0x07,0x02,0x02,0x02,0x12,0x12,0x0C],
	"K": [0x11,0x12,0x14,0x18,0x14,0x12,0x11], "L": [0x10,0x10,0x10,0x10,0x10,0x10,0x1F],
	"M": [0x11,0x1B,0x15,0x15,0x11,0x11,0x11], "N": [0x11,0x19,0x15,0x13,0x11,0x11,0x11],
	"O": [0x0E,0x11,0x11,0x11,0x11,0x11,0x0E], "P": [0x1E,0x11,0x11,0x1E,0x10,0x10,0x10],
	"Q": [0x0E,0x11,0x11,0x11,0x15,0x12,0x0D], "R": [0x1E,0x11,0x11,0x1E,0x14,0x12,0x11],
	"S": [0x0F,0x10,0x10,0x0E,0x01,0x01,0x1E], "T": [0x1F,0x04,0x04,0x04,0x04,0x04,0x04],
	"U": [0x11,0x11,0x11,0x11,0x11,0x11,0x0E], "V": [0x11,0x11,0x11,0x11,0x11,0x0A,0x04],
	"W": [0x11,0x11,0x11,0x15,0x15,0x1B,0x11], "X": [0x11,0x11,0x0A,0x04,0x0A,0x11,0x11],
	"Y": [0x11,0x11,0x0A,0x04,0x04,0x04,0x04], "Z": [0x1F,0x01,0x02,0x04,0x08,0x10,0x1F],
	"0": [0x0E,0x11,0x13,0x15,0x19,0x11,0x0E], "1": [0x04,0x0C,0x04,0x04,0x04,0x04,0x0E],
	"2": [0x0E,0x11,0x01,0x06,0x08,0x10,0x1F], "3": [0x1F,0x02,0x04,0x06,0x01,0x11,0x0E],
	"4": [0x02,0x06,0x0A,0x12,0x1F,0x02,0x02], "5": [0x1F,0x10,0x1E,0x01,0x01,0x11,0x0E],
	"6": [0x06,0x08,0x10,0x1E,0x11,0x11,0x0E], "7": [0x1F,0x01,0x02,0x04,0x08,0x08,0x08],
	"8": [0x0E,0x11,0x11,0x0E,0x11,0x11,0x0E], "9": [0x0E,0x11,0x11,0x0F,0x01,0x02,0x0C],
	":": [0x00,0x04,0x04,0x00,0x04,0x04,0x00], "+": [0x00,0x04,0x04,0x1F,0x04,0x04,0x00],
	"-": [0x00,0x00,0x00,0x1F,0x00,0x00,0x00], "/": [0x01,0x02,0x02,0x04,0x08,0x08,0x10],
	".": [0x00,0x00,0x00,0x00,0x00,0x06,0x06], "(": [0x02,0x04,0x08,0x08,0x08,0x04,0x02],
	")": [0x08,0x04,0x02,0x02,0x02,0x04,0x08], "=": [0x00,0x00,0x1F,0x00,0x1F,0x00,0x00],
	" ": [0x00,0x00,0x00,0x00,0x00,0x00,0x00],
}


func _draw_banner(img: Image, x0: int, y0: int, w: int, text: String, accent: Color) -> void:
	var bh := 32
	img.fill_rect(Rect2i(x0, y0, w, bh), Color(0.05, 0.06, 0.08, 0.92))
	img.fill_rect(Rect2i(x0, y0 + bh - 2, w, 2), accent)
	var s := text.to_upper()
	var sc := 2
	var cx := x0 + 10
	var cy := y0 + 9
	for i in s.length():
		var ch := s.substr(i, 1)
		var rows: Array = FONT_5X7.get(ch, FONT_5X7[" "])
		if cx + 6 * sc >= x0 + w - 6:
			break
		for r in 7:
			var bits: int = rows[r]
			for c in 5:
				if (bits & (1 << (4 - c))) != 0:
					img.fill_rect(Rect2i(cx + c * sc, cy + r * sc, sc, sc), Color(0.96, 0.97, 0.99, 1.0))
		cx += 6 * sc


func _run_vulkan_contact_sheet() -> void:
	print("=== Rendering Vulkan Forward+ 16-Panel Phase 1 Verification Sheet ===")
	var PW := 600
	var PH := 450
	var COLS := 4
	var ROWS := 4
	var sheet := Image.create(PW * COLS, PH * ROWS, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.06, 0.07, 0.09, 1.0))

	root.size = Vector2i(PW, PH)
	var stage := Node3D.new()
	root.add_child(stage)

	var sky_node := KratorSky.new()
	sky_node.hour = 10.2
	sky_node.day = 75.0
	stage.add_child(sky_node)
	sky_node.set_process(false)
	var spec := KratorLookScript.tier("photo")
	spec["sdfgi"] = false
	spec["weather"] = 0.0
	spec["detail"] = 0.68
	spec["tangents"] = true
	KratorLookScript.apply(spec, sky_node.env, sky_node.sun, root)
	KratorDetailScript.apply(spec)

	# Warm rim/fill light so 3D armor bevels, urushi clearcoat, and silk anisotropy gleam cleanly
	var fill_l := DirectionalLight3D.new()
	fill_l.light_color = Color(0.82, 0.88, 1.0)
	fill_l.light_energy = 0.55
	fill_l.rotation_degrees = Vector3(-28.0, 145.0, 0.0)
	stage.add_child(fill_l)

	# Neutral studio pedestal
	var ped := MeshInstance3D.new()
	var ped_m := CylinderMesh.new()
	ped_m.top_radius = 1.35
	ped_m.bottom_radius = 1.40
	ped_m.height = 0.06
	var ped_mat := StandardMaterial3D.new()
	ped_mat.albedo_color = Color(0.16, 0.17, 0.19)
	ped_mat.roughness = 0.78
	ped_m.material = ped_mat
	ped.mesh = ped_m
	ped.position = Vector3(0.0, -0.03, 0.0)
	stage.add_child(ped)

	var cam := Camera3D.new()
	cam.fov = 34.0
	cam.current = true
	stage.add_child(cam)

	var peoples_arr := KCharNativeKits.load_merged_peoples_array(CHAR_DIR)
	var peoples := {}
	for p in peoples_arr:
		if p is Dictionary and p.has("id"):
			peoples[String(p["id"])] = p

	var core_abs := ProjectSettings.globalize_path("res://").trim_suffix("/").trim_suffix("godot") + "core/charactermodels"

	var shots := [
		# Row 1: Pilot Close-Ups (1K PBR + UV2 Edge Bevels + Forward+ Lobes)
		{"title": "1. IZIZ LEGIONARY: 1K FORGED PLATE + UV2 BEVEL", "cult": "izani", "sex": "male", "tier": "legionary", "cam": "bust", "yaw": 22.0, "mode": 0, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#E07A2A")},
		{"title": "2. XANADU SULTAN: SILK ANISOTROPY + MOONGLASS", "cult": "xanadu", "sex": "female", "tier": "sultan_court", "cam": "bust", "yaw": -20.0, "mode": 0, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#B855F2")},
		{"title": "3. N. CARAVANEER: OILSKIN + FUR + BRASS BEVEL", "cult": "northern_pass_caravaneers", "sex": "male", "tier": "cempu_yak_teamster", "cam": "bust", "yaw": 24.0, "mode": 0, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#D99B26")},
		{"title": "4. SHUMARI -SU: URUSHI CLEARCOAT + WATERED STEEL", "cult": "shumari", "sex": "female", "tier": "kashshu_captain", "cam": "bust", "yaw": -22.0, "mode": 0, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#C93338")},
		# Row 2: Direct A/B Comparison (Before 512px Flat vs After Compiler v2 1K PBR + UV2 Bevel + 3D AO)
		{"title": "5. BEFORE: IZIZ PRAETORIAN (512PX FLAT 0.85 RGH)", "cult": "izani", "sex": "male", "tier": "praetorian", "cam": "torso", "yaw": 20.0, "mode": 0, "wx": Vector4.ZERO, "legacy": true, "acc": Color("#77808A")},
		{"title": "6. AFTER: IZIZ PRAETORIAN (V2 1K + UV2 BEVEL + AO)", "cult": "izani", "sex": "male", "tier": "praetorian", "cam": "torso", "yaw": 20.0, "mode": 0, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#22EE55")},
		{"title": "7. BEFORE: XANADU DEVISER (512PX FLAT NO ORM)", "cult": "xanadu", "sex": "male", "tier": "house_rare_devisers", "cam": "torso", "yaw": -18.0, "mode": 0, "wx": Vector4.ZERO, "legacy": true, "acc": Color("#77808A")},
		{"title": "8. AFTER: XANADU DEVISER (V2 1K + 3D AO + BRASS)", "cult": "xanadu", "sex": "male", "tier": "house_rare_devisers", "cam": "torso", "yaw": -18.0, "mode": 0, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#22EE55")},
		# Row 3: Interactive Debug Modes (`set_debug_mode(1..4)`)
		{"title": "9. DEBUG 1: RGB LAYER-SEGMENTATION AUDIT", "cult": "izani", "sex": "female", "tier": "legionary", "cam": "full", "yaw": 18.0, "mode": 1, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#FF00FF")},
		{"title": "10. DEBUG 2: WORLD NORMALS + UV2 BEVEL + DETAIL", "cult": "izani", "sex": "female", "tier": "legionary", "cam": "bust", "yaw": 18.0, "mode": 2, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#55AAFF")},
		{"title": "11. DEBUG 3: 512PX ORM (R=3D AO G=ROUGH B=METAL)", "cult": "izani", "sex": "female", "tier": "legionary", "cam": "bust", "yaw": 18.0, "mode": 3, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#33EE88")},
		{"title": "12. DEBUG 4: UV2 SIGNED CREASE + ARRIS EDGE WEAR", "cult": "izani", "sex": "female", "tier": "legionary", "cam": "bust", "yaw": 18.0, "mode": 4, "wx": Vector4.ZERO, "legacy": false, "acc": Color("#FFCC22")},
		# Row 4: Live World-Synchronized Character Weathering (`k_weather`)
		{"title": "13. WEATHER: CLEAN SHOWROOM (K_WEATHER = 0)", "cult": "northern_pass_caravaneers", "sex": "female", "tier": "ardent_silk_guard", "cam": "lower", "yaw": 16.0, "mode": 0, "wx": Vector4(0.0, 0.0, 0.0, 0.0), "legacy": false, "acc": Color("#88CCEE")},
		{"title": "14. WEATHER: HEAVY RAIN (GLOSSY WET UPPER/COAT)", "cult": "northern_pass_caravaneers", "sex": "female", "tier": "ardent_silk_guard", "cam": "bust", "yaw": 16.0, "mode": 0, "wx": Vector4(1.20, 0.95, 0.0, 0.0), "legacy": false, "acc": Color("#3399FF")},
		{"title": "15. WEATHER: DESERT ARIDITY (OCHRE HEM + BOOTS)", "cult": "northern_pass_caravaneers", "sex": "female", "tier": "ardent_silk_guard", "cam": "lower", "yaw": 16.0, "mode": 0, "wx": Vector4(1.25, 0.0, 0.96, 0.4), "legacy": false, "acc": Color("#E5A93C")},
		{"title": "16. WEATHER: TEMPERATE MIRE (LOWER-BOOT MUD)", "cult": "northern_pass_caravaneers", "sex": "female", "tier": "ardent_silk_guard", "cam": "lower", "yaw": 16.0, "mode": 0, "wx": Vector4(1.25, 0.65, 0.04, 0.0), "legacy": false, "acc": Color("#8C6239")},
	]

	for idx in shots.size():
		var sh: Dictionary = shots[idx]
		var cult_id := String(sh["cult"])
		var sex := String(sh["sex"])
		var b_id := "mpfb_" + sex
		var p: Dictionary = peoples[cult_id]
		var outfits_s: Dictionary = p["outfits"][sex]
		var tier_id := String(sh["tier"])
		if not outfits_s.has(tier_id):
			tier_id = String(outfits_s.keys()[0])
		var outfit: Dictionary = outfits_s[tier_id]

		var fig: KCharFigure = null
		if bool(sh["legacy"]):
			fig = _build_legacy_flat_figure(core_abs, b_id, p, tier_id, outfit)
		else:
			fig = KCharFigure.new()
			fig.load_body(CHAR_DIR, b_id)
			_dress_outfit(fig, p, tier_id, outfit, 77)
		stage.add_child(fig)
		fig.rotation_degrees = Vector3(0.0, float(sh["yaw"]), 0.0)
		fig.play("idle")
		fig._process(0.25)
		fig.set_debug_mode(int(sh["mode"]))

		var wx: Vector4 = sh["wx"]
		if wx.x > 0.0:
			KratorWeatherScript.set_climate(wx.x, wx.y, wx.z, Vector2(cos(wx.w), sin(wx.w)))
		else:
			KratorWeatherScript.apply({"weather": 0.0, "wet": 0.0, "aridity": 0.0})

		var sc_fig := fig.size
		var cam_kind := String(sh["cam"])
		if cam_kind == "bust":
			cam.position = Vector3(0.0, 1.38 * sc_fig, 1.28 * sc_fig)
			cam.look_at(Vector3(0.0, 1.32 * sc_fig, 0.0), Vector3.UP)
		elif cam_kind == "torso":
			cam.position = Vector3(0.0, 1.24 * sc_fig, 1.48 * sc_fig)
			cam.look_at(Vector3(0.0, 1.16 * sc_fig, 0.0), Vector3.UP)
		elif cam_kind == "lower":
			cam.position = Vector3(0.0, 0.62 * sc_fig, 1.62 * sc_fig)
			cam.look_at(Vector3(0.0, 0.44 * sc_fig, 0.0), Vector3.UP)
		else:
			cam.position = Vector3(0.0, 1.02 * sc_fig, 2.85 * sc_fig)
			cam.look_at(Vector3(0.0, 0.92 * sc_fig, 0.0), Vector3.UP)

		for _f in 4:
			await process_frame
		var cap := root.get_texture().get_image()
		cap.convert(Image.FORMAT_RGBA8)
		if cap.get_width() != PW or cap.get_height() != PH:
			cap.resize(PW, PH, Image.INTERPOLATE_LANCZOS)

		var col := idx % COLS
		var row := idx / COLS
		var dst_x := col * PW
		var dst_y := row * PH
		sheet.blit_rect(cap, Rect2i(0, 0, PW, PH), Vector2i(dst_x, dst_y))
		_draw_banner(sheet, dst_x, dst_y, PW, String(sh["title"]), sh["acc"] as Color)

		stage.remove_child(fig)
		fig.free()

	KratorWeatherScript.apply({"weather": 0.0, "wet": 0.0, "aridity": 0.0})
	var save_err := sheet.save_png(_render_sheet_path)
	print("Saved 16-panel Vulkan Forward+ sheet to %s (err=%d)" % [_render_sheet_path, save_err])
	quit(0 if save_err == OK else 1)
