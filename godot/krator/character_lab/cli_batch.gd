# Deterministic CLI Batch & RGB Layer-Segmentation Audit Harness (`res://krator/character_lab/cli_batch.gd`).
# Supports:
#   - `--tab=wardrobe|anim|arms|combat|trade`
#   - `--shot-batch=<abs_json_path>` (renders deterministic 30 Hz stepped panels into PNGs + optional stitched contact sheet)
#   - `--rgb-audit=<culture_id> --out=<json_and_png>` (renders Front/Side/Back in `Idle` & `Walk` with `RGB Layer Audit`
#     colors and counts anomalous `#FF00FF` bare-skin bleed inside closed garments; also runs fast structural stats headless!)
class_name KratorCharCliBatch
extends RefCounted

const StudioData := preload("res://krator/character_lab/studio_data.gd")
const DebugViews := preload("res://krator/character_lab/debug_views.gd")

var host: Node3D = null
var active: bool = false
var mode: String = ""                    # "" | "shot_batch" | "rgb_audit"

var batch_jobs: Array = []
var batch_contact_sheet: String = ""
var batch_cols: int = 3
var batch_idx: int = 0
var batch_phase: String = "apply"        # "apply" | "wait_gpu"
var batch_wait_frames: int = 0
var captured_images: Array[Image] = []

# RGB Audit runtime state
var audit_culture: String = ""
var audit_out_base: String = ""
var audit_views: Array[Dictionary] = []
var audit_results: Array[Dictionary] = []


func parse_and_prepare(p_host: Node3D, args: PackedStringArray) -> Dictionary:
	host = p_host
	var init_tab: String = ""
	var shot_batch_path: String = ""
	var rgb_cult: String = ""
	var out_arg: String = ""

	for raw: String in args:
		var a: String = raw.strip_edges()
		if a.begins_with("--tab="):
			init_tab = _clean_arg(a.trim_prefix("--tab=")).to_lower()
		elif a.begins_with("--shot-batch="):
			shot_batch_path = _clean_arg(a.trim_prefix("--shot-batch="))
		elif a.begins_with("--rgb-audit="):
			rgb_cult = _clean_arg(a.trim_prefix("--rgb-audit="))
		elif a.begins_with("--out="):
			out_arg = _clean_arg(a.trim_prefix("--out="))

	if shot_batch_path != "":
		_load_shot_batch(shot_batch_path)
	elif rgb_cult != "":
		_prepare_rgb_audit(rgb_cult, out_arg)

	return {"init_tab": init_tab, "active": active, "mode": mode}


static func _clean_arg(s: String) -> String:
	return s.strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")


func _load_shot_batch(path_str: String) -> void:
	var abs_p: String = ProjectSettings.globalize_path(path_str) if path_str.begins_with("res://") else path_str
	if not FileAccess.file_exists(abs_p):
		push_error("character_lab --shot-batch: file not found: " + abs_p)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(abs_p))
	if parsed is Array:
		batch_jobs = parsed as Array
	elif parsed is Dictionary:
		var pd: Dictionary = parsed as Dictionary
		batch_jobs = pd.get("jobs", []) as Array if pd.get("jobs") is Array else []
		batch_contact_sheet = str(pd.get("contact_sheet", ""))
		batch_cols = maxi(1, int(pd.get("cols", 3)))
	if not batch_jobs.is_empty():
		active = true
		mode = "shot_batch"
		batch_idx = 0
		batch_phase = "apply"
		batch_wait_frames = 0


func _prepare_rgb_audit(cult_id: String, out_arg: String) -> void:
	audit_culture = cult_id.strip_edges()
	if out_arg == "":
		audit_out_base = ProjectSettings.globalize_path("user://rgb_audit_" + audit_culture)
	else:
		var clean_o: String = ProjectSettings.globalize_path(out_arg) if out_arg.begins_with("res://") else out_arg
		if clean_o.ends_with(".json"):
			audit_out_base = clean_o.trim_suffix(".json")
		elif clean_o.ends_with(".png"):
			audit_out_base = clean_o.trim_suffix(".png")
		else:
			audit_out_base = clean_o

	active = true
	mode = "rgb_audit"
	batch_cols = 3
	batch_contact_sheet = audit_out_base + ".png"

	# Build 6 deterministic audit poses: Front/Side/Back x Idle/Walk
	batch_jobs.clear()
	var yaws := [
		{"name": "front", "yaw": 0.0},
		{"name": "side", "yaw": PI * 0.5},
		{"name": "back", "yaw": PI},
	]
	for clip_nm: String in ["idle", "walk"]:
		for y_spec: Dictionary in yaws:
			batch_jobs.append({
				"tab": "wardrobe",
				"people": audit_culture,
				"tier": "",
				"body": "mpfb_male",
				"clip": clip_nm,
				"debug_mode": DebugViews.DebugMode.RGB_AUDIT,
				"lighting": 3, # Overcast Audit
				"weather": 0,
				"hide_ui": true,
				"yaw": float(y_spec["yaw"]),
				"pitch": -0.06,
				"dist": 3.15,
				"steps": 12 if clip_nm == "walk" else 4,
				"audit_tag": "%s_%s" % [clip_nm, str(y_spec["name"])],
			})
	batch_idx = 0
	batch_phase = "apply"
	batch_wait_frames = 0


func tick_batch() -> void:
	if not active or host == null:
		return

	# Headless fast path for `--rgb-audit` (no Vulkan swapchain image in dummy renderer)
	if mode == "rgb_audit" and DisplayServer.get_name() == "headless":
		var rep: Dictionary = run_headless_rgb_audit(audit_culture, audit_out_base + ".json")
		print("character_lab --rgb-audit (headless): ", JSON.stringify(rep))
		active = false
		host.get_tree().quit(0)
		return

	if batch_idx >= batch_jobs.size():
		_finalize_batch()
		return

	var job: Dictionary = batch_jobs[batch_idx] as Dictionary
	if batch_phase == "apply":
		_apply_job_state(job)
		batch_phase = "wait_gpu"
		batch_wait_frames = 0
		return

	batch_wait_frames += 1
	var need_wait: int = maxi(5, int(job.get("wait_frames", 7)))
	if batch_wait_frames < need_wait:
		return

	var vp: Viewport = host.get_viewport()
	if vp != null and vp.get_texture() != null:
		var img: Image = vp.get_texture().get_image()
		if img != null and not img.is_empty():
			captured_images.append(img)
			var out_p: String = str(job.get("out", ""))
			if out_p != "":
				var abs_out: String = ProjectSettings.globalize_path(out_p) if out_p.begins_with("res://") else out_p
				DirAccess.make_dir_recursive_absolute(abs_out.get_base_dir())
				img.save_png(abs_out)
				print("character_lab batch [%d/%d]: saved %s (%dx%d)" % [
					batch_idx + 1, batch_jobs.size(), abs_out, img.get_width(), img.get_height()
				])
			if mode == "rgb_audit":
				var px_stats: Dictionary = DebugViews.analyze_rgb_audit_image(img, true)
				px_stats["pose"] = str(job.get("audit_tag", "view_%d" % batch_idx))
				px_stats["clip"] = str(job.get("clip", "idle"))
				audit_results.append(px_stats)

	batch_idx += 1
	batch_phase = "apply"


func _apply_job_state(job: Dictionary) -> void:
	var tab_nm: String = str(job.get("tab", "wardrobe")).to_lower()
	host.call("switch_studio_tab", tab_nm)

	if job.has("weather"):
		host.call("set_weather_preset", int(job["weather"]), float(job.get("weather_intensity", 1.0)))
	if job.has("lighting"):
		host.call("set_lighting_preset", int(job["lighting"]))
	if job.has("hide_ui"):
		host.call("set_studio_chrome_visible", not bool(job["hide_ui"]))

	var dt_fixed: float = 1.0 / 30.0
	var steps_n: int = maxi(1, int(job.get("steps", 16)))

	match tab_nm:
		"wardrobe":
			var tw = host.get("tab_wardrobe")
			if tw != null:
				var body_s: String = str(job.get("body", "mpfb_male"))
				var ppl_s: String = str(job.get("people", "scyvoi"))
				var tier_s: String = str(job.get("tier", ""))
				if tier_s == "":
					var p_d: Dictionary = (tw.peoples_by_id as Dictionary).get(ppl_s, {}) as Dictionary
					var t_arr: Array = p_d.get("tiers", []) as Array if p_d.get("tiers") is Array else []
					if not t_arr.is_empty() and t_arr[0] is Array:
						tier_s = str((t_arr[0] as Array)[0])
				tw.current_clip = str(job.get("clip", "idle"))
				tw.select_culture_and_tier(ppl_s, tier_s, body_s)
				if job.has("hold") and job["hold"] is Dictionary and tw.fig != null:
					tw.fig.hold(job["hold"] as Dictionary)
				for _s: int in range(steps_n):
					tw.step_tab(dt_fixed)

		"anim":
			var ta = host.get("tab_anim")
			if ta != null:
				ta.set_six_body_lineup(bool(job.get("lineup_6", true)))
				ta.play_clip(str(job.get("clip", "walk")))
				if job.has("time_u"):
					ta.set_paused_state(true)
					ta.seek_normalized(float(job["time_u"]))
				else:
					ta.set_paused_state(false)
					for _s2: int in range(steps_n):
						ta.step_tab(dt_fixed)
					ta.set_paused_state(true)

		"arms":
			var tar = host.get("tab_arsenal")
			if tar != null:
				if job.has("people"):
					tar.current_livery_people = str(job["people"])
					tar._populate_livery_tiers(tar.current_livery_people)
				if job.has("tier"):
					tar.current_livery_tier = str(job["tier"])
				tar._apply_livery_outfit()
				if job.has("prop_r"):
					tar.held_spec["R"] = str(job["prop_r"])
					tar.inspected_prop_id = str(job["prop_r"])
				if job.has("prop_l"):
					tar.held_spec["L"] = str(job["prop_l"])
				tar.wind_swing_on = bool(job.get("wind", true))
				tar._refresh_equipped_props()
				tar._sync_tuner_from_prop()
				for _s3: int in range(steps_n):
					tar.step_tab(dt_fixed)

		"combat":
			if job.get("custom_duel") is Dictionary:
				var cd: Dictionary = job["custom_duel"] as Dictionary
				var tc = host.get("tab_combat")
				if tc != null:
					tc.spawn_custom_duel(
						str(cd.get("cult_a", "scyvoi")), str(cd.get("tier_a", "")), str(cd.get("body_a", "mpfb_male")),
						str(cd.get("cult_b", "shumari")), str(cd.get("tier_b", "gedu_shu_guard_4arm")), str(cd.get("body_b", "mpfb_male"))
					)
			elif job.has("preset"):
				host.call("_apply_combat_preset", str(job["preset"]))
			host.set("_auto_bout", true)
			for _s4: int in range(maxi(steps_n, 48)):
				host.call("_step_combat_frame", 1.0 / 60.0)
			host.call("_sync_combat_hud")

		"trade":
			var ttr = host.get("tab_trade")
			if ttr != null:
				if job.has("station"):
					ttr.select_hero_station(str(job["station"]))
				if job.has("pkg_culture"):
					ttr.set_packaging_culture(str(job["pkg_culture"]))
				if job.has("parcel"):
					ttr.current_parcel_id = str(job["parcel"])
					ttr._rebuild_cargo_display()
				if job.has("edible"):
					ttr.equip_edible_prop(str(job["edible"]))
				if bool(job.get("trigger_station", true)):
					ttr.trigger_active_station()
				for _s5: int in range(steps_n):
					ttr.step_tab(dt_fixed)

	var dbg_m: int = int(job.get("debug_mode", DebugViews.DebugMode.PBR))
	host.call("set_debug_view_mode", dbg_m)

	if job.has("yaw") or job.has("pitch") or job.has("dist") or job.has("target"):
		var cur_t: Vector3 = host.get("_target") as Vector3
		if job.get("target") is Array and (job["target"] as Array).size() >= 3:
			var ta_arr: Array = job["target"] as Array
			cur_t = Vector3(float(ta_arr[0]), float(ta_arr[1]), float(ta_arr[2]))
		var d_use: float = float(job.get("dist", host.get("_dist")))
		var y_use: float = float(job.get("yaw", host.get("_yaw")))
		var p_use: float = float(job.get("pitch", host.get("_pitch")))
		host.call("set_studio_camera", cur_t, d_use, y_use, p_use)


func _finalize_batch() -> void:
	active = false
	host.call("set_studio_chrome_visible", true)

	if batch_contact_sheet != "" and not captured_images.is_empty():
		var abs_sheet: String = ProjectSettings.globalize_path(batch_contact_sheet) if batch_contact_sheet.begins_with("res://") else batch_contact_sheet
		DirAccess.make_dir_recursive_absolute(abs_sheet.get_base_dir())
		var stitched: Image = stitch_contact_sheet(captured_images, batch_cols)
		if stitched != null:
			var err_s: int = stitched.save_png(abs_sheet)
			print("character_lab: saved contact sheet (%dx%d, err=%d) -> %s" % [
				stitched.get_width(), stitched.get_height(), err_s, abs_sheet
			])

	if mode == "rgb_audit":
		var max_bleed: int = 0
		var total_bleed: int = 0
		for r: Dictionary in audit_results:
			var b_px: int = int(r.get("torso_skin_bleed_px", 0))
			max_bleed = maxi(max_bleed, b_px)
			total_bleed += b_px
		var report := {
			"culture": audit_culture,
			"renderer": DisplayServer.get_name(),
			"views_rendered": audit_results.size(),
			"contact_sheet": batch_contact_sheet,
			"max_torso_skin_bleed_px": max_bleed,
			"total_torso_skin_bleed_px": total_bleed,
			"views": audit_results,
		}
		var json_p: String = audit_out_base + ".json"
		DirAccess.make_dir_recursive_absolute(json_p.get_base_dir())
		var jf := FileAccess.open(json_p, FileAccess.WRITE)
		if jf != null:
			jf.store_string(JSON.stringify(report, "  ") + "\n")
			jf.close()
		print("character_lab --rgb-audit report saved -> ", json_p)

	host.get_tree().quit(0)


static func stitch_contact_sheet(images: Array[Image], cols: int) -> Image:
	if images.is_empty():
		return null
	var cell_w: int = images[0].get_width()
	var cell_h: int = images[0].get_height()
	var c_cnt: int = maxi(1, cols)
	var r_cnt: int = int(ceil(float(images.size()) / float(c_cnt)))
	var pad: int = 6
	var total_w: int = c_cnt * cell_w + (c_cnt + 1) * pad
	var total_h: int = r_cnt * cell_h + (r_cnt + 1) * pad
	var sheet: Image = Image.create(total_w, total_h, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.055, 0.048, 0.038, 1.0))

	for i: int in range(images.size()):
		var im: Image = images[i]
		if im.get_format() != Image.FORMAT_RGBA8:
			im.convert(Image.FORMAT_RGBA8)
		if im.get_width() != cell_w or im.get_height() != cell_h:
			im.resize(cell_w, cell_h, Image.INTERPOLATE_BILINEAR)
		var gx: int = i % c_cnt
		var gy: int = i / c_cnt
		var dst := Vector2i(pad + gx * (cell_w + pad), pad + gy * (cell_h + pad))
		sheet.blit_rect(im, Rect2i(Vector2i.ZERO, Vector2i(cell_w, cell_h)), dst)
	return sheet


# Headless structural + RGB-audit material verification helper (callable from unit tests & headless CLI)
static func run_headless_rgb_audit(cult_id: String, json_out_path: String = "") -> Dictionary:
	var peoples_arr: Array = StudioData.load_merged_peoples()
	var by_id: Dictionary = StudioData.build_peoples_by_id(peoples_arr)
	var p: Dictionary = by_id.get(cult_id, {}) as Dictionary
	if p.is_empty():
		return {"ok": false, "culture": cult_id, "error": "unknown culture"}

	var fig := KratorSimCrowd.create_cached_figure("mpfb_male")
	var outfits_m: Dictionary = (p.get("outfits", {}) as Dictionary).get("male", {}) as Dictionary if p.get("outfits") is Dictionary else {}
	var tier_reports: Array = []
	for tk_v: Variant in outfits_m.keys():
		var tk: String = str(tk_v)
		var rec: Dictionary = KratorSimCrowd.build_cultural_record(77, fig.kit, cult_id, tk)
		fig.apply(rec)
		fig.play("walk")
		fig._process(0.15)
		DebugViews.apply_debug_mode_to_figure(fig, DebugViews.DebugMode.RGB_AUDIT)
		var hid_bits: PackedByteArray = KChar.hidden(rec, fig.kit)
		var hidden_tris: int = 0
		for b: int in hid_bits:
			hidden_tris += b
		var vis_meshes: int = 0
		for mn: Node in fig.find_children("*", "MeshInstance3D", true, false):
			if (mn as MeshInstance3D).visible:
				vis_meshes += 1
		DebugViews.apply_debug_mode_to_figure(fig, DebugViews.DebugMode.PBR)
		tier_reports.append({
			"tier": tk,
			"visible_meshes": vis_meshes,
			"hidden_skin_tris": hidden_tris,
		})
	fig.free()

	var report := {
		"ok": true,
		"culture": cult_id,
		"renderer": "headless",
		"tiers_audited": tier_reports.size(),
		"tiers": tier_reports,
	}
	if json_out_path != "":
		var abs_j: String = ProjectSettings.globalize_path(json_out_path) if json_out_path.begins_with("res://") else json_out_path
		DirAccess.make_dir_recursive_absolute(abs_j.get_base_dir())
		var f := FileAccess.open(abs_j, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(report, "  ") + "\n")
			f.close()
	return report
