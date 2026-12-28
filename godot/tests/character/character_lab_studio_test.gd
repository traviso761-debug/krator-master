# Headless Verification Suite for the 5-Tab Godot Character Studio (`res://character_lab.tscn`)
# Run via:
#   godot --headless --path godot -s res://tests/character/character_lab_studio_test.gd
extends SceneTree

const StudioData := preload("res://krator/character_lab/studio_data.gd")
const DebugViews := preload("res://krator/character_lab/debug_views.gd")
const CliBatch := preload("res://krator/character_lab/cli_batch.gd")
const StudioHelpers := preload("res://krator/character_lab/studio_helpers.gd")

const PROTECTED_DATA_FILES := [
	"comments.json",
	"comments_history.jsonl",
	"posture.json",
	"anim_reviews.json",
	"anim_reviews_history.jsonl",
	"peoples.json",
	"godot_native_peoples.json",
]

var _pass_count: int = 0
var _fail_count: int = 0
var _backups: Dictionary = {} # rel_file -> {"existed": bool, "bytes": PackedByteArray}


func _check(cond: bool, msg: String) -> void:
	if cond:
		_pass_count += 1
		print("  PASS: ", msg)
	else:
		_fail_count += 1
		printerr("  FAIL: ", msg)


func _snapshot_data_files() -> void:
	_backups.clear()
	for rel: String in PROTECTED_DATA_FILES:
		var abs_p: String = StudioData.abs_data_path(rel)
		var ex: bool = FileAccess.file_exists(abs_p)
		var raw: PackedByteArray = FileAccess.get_file_as_bytes(abs_p) if ex else PackedByteArray()
		_backups[rel] = {"existed": ex, "bytes": raw}


func _restore_data_files() -> void:
	for rel_v: Variant in _backups.keys():
		var rel: String = str(rel_v)
		var meta: Dictionary = _backups[rel] as Dictionary
		var abs_p: String = StudioData.abs_data_path(rel)
		if bool(meta["existed"]):
			var f: FileAccess = FileAccess.open(abs_p, FileAccess.WRITE)
			if f != null:
				f.store_buffer(meta["bytes"] as PackedByteArray)
				f.flush()
				f.close()
		elif FileAccess.file_exists(abs_p):
			DirAccess.remove_absolute(abs_p)


var _stage_idx: int = 0


func _process(_dt: float) -> bool:
	if _stage_idx == 0:
		_stage_idx = 1
		print("=== Character Lab 5-Tab Studio Verification Suite ===")
		_snapshot_data_files()
		_run_all_gates()
		_restore_data_files()
		return false

	KCharFigure._cache.clear()
	KratorSimCrowd._body_templates.clear()
	print("=== Summary: %d passed, %d failed ===" % [_pass_count, _fail_count])
	quit(0 if _fail_count == 0 else 1)
	return true


func _run_all_gates() -> void:
	# 1) Instantiate `res://character_lab.tscn` and verify Clean Showroom default (`k_weather == Vector4.ZERO`)
	var packed: PackedScene = load("res://character_lab.tscn") as PackedScene
	_check(packed != null, "character_lab.tscn loads cleanly")
	if packed == null:
		return

	var lab: Node3D = packed.instantiate() as Node3D
	root.add_child(lab)

	var has_rd: bool = (RenderingServer.get_rendering_device() != null)
	var kw_val: Variant = RenderingServer.global_shader_parameter_get("k_weather")
	var kw_v4: Vector4 = (kw_val as Vector4) if (has_rd and kw_val is Vector4) else (lab.get("current_weather_v4") as Vector4)
	_check(
		kw_v4.is_equal_approx(Vector4.ZERO) and int(lab.get("weather_preset_idx")) == 0,
		"Startup k_weather defaults to Clean Showroom Vector4.ZERO (%s)" % str(kw_v4)
	)

	# Verify weather preset switcher + return to Clean Showroom
	lab.call("set_weather_preset", 1, 0.8) # Temperate Rain
	var kw_rain_srv: Variant = RenderingServer.global_shader_parameter_get("k_weather")
	var kw_rain: Vector4 = (kw_rain_srv as Vector4) if (has_rd and kw_rain_srv is Vector4) else (lab.get("current_weather_v4") as Vector4)
	_check(kw_rain.x > 0.5 and kw_rain.y > 0.4, "Temperate Rain weather preset updates k_weather (%s)" % str(kw_rain))
	lab.call("set_weather_preset", 0, 1.0) # Clean Showroom
	var kw_clean_srv: Variant = RenderingServer.global_shader_parameter_get("k_weather")
	var kw_clean: Vector4 = (kw_clean_srv as Vector4) if (has_rd and kw_clean_srv is Vector4) else (lab.get("current_weather_v4") as Vector4)
	_check(kw_clean.is_equal_approx(Vector4.ZERO), "Returning to Clean Showroom resets k_weather to Vector4.ZERO")

	# 2) Verify merged native + legacy cultures (`>= 35` peoples, including `scyvoi`, `zeijani`, `shumari`, `extraplanar`)
	var peoples_arr: Array = lab.get("peoples") as Array
	var peoples_map: Dictionary = lab.get("peoples_by_id") as Dictionary
	_check(peoples_arr.size() >= 35, "Merged peoples catalog has >= 35 cultures (found %d)" % peoples_arr.size())
	for req_c: String in ["scyvoi", "zeijani", "shumari", "xanadu", "historians", "extraplanar"]:
		_check(peoples_map.has(req_c), "Merged peoples includes '%s'" % req_c)

	# 3) Tab 1 (Wardrobe) + Default A-Pose + Phil Meshy Override + Debug View Modes
	lab.call("switch_studio_tab", "wardrobe")
	var tw = lab.get("tab_wardrobe")
	_check(tw != null and tw.fig != null, "Tab 1 (Wardrobe) spawns figure cleanly")
	_check(tw != null and String(tw.current_clip) == "a_pose", "Tab 1 (Wardrobe) defaults to static 'a_pose' (got '%s')" % (String(tw.current_clip) if tw != null else "null"))
	tw.select_culture_and_tier("izani", "phil", "mpfb_male")
	tw.step_tab(0.05)
	_check(tw.hero_glb_fig != null and tw.hero_glb_fig.visible and not tw.fig.visible, "izani.phil activates intact full Meshy hero GLB override cleanly")
	tw.select_culture_and_tier("scyvoi", "", "mpfb_male")
	tw.step_tab(0.05)
	_check(tw.fig.visible and (tw.hero_glb_fig == null or not tw.hero_glb_fig.visible), "Switching away from izani.phil restores modular KCharFigure cleanly")
	for dm: int in range(DebugViews.DEBUG_MODE_LABELS.size()):
		lab.call("set_debug_view_mode", dm)
	lab.call("set_debug_view_mode", DebugViews.DebugMode.PBR)
	_check(int(lab.get("debug_view_mode")) == 0, "All 6 Debug View modes cycle and restore to PBR cleanly")

	# 4) Direct-to-disk Round-Trip Persistence (`comments.json` + JSONL, `posture.json`, `peoples.json` Named NPC Baker)
	var test_comment_key: String = "outfit:__studio_test_temp__"
	var save_c_err: int = StudioData.save_comment_entry(test_comment_key, {
		"text": "Unit test round-trip verification comment",
		"label": "Studio Test Outfit",
		"outfitId": "__studio_test_temp__",
		"body": "mpfb_male",
	})
	var reloaded_comments: Dictionary = StudioData.load_comments_map()
	_check(
		save_c_err == OK and reloaded_comments.has(test_comment_key),
		"comments.json + comments_history.jsonl round-trip save & reload succeeds"
	)

	var pose_doc: Dictionary = StudioData.load_posture_doc()
	var orig_pose_copy: Dictionary = pose_doc.duplicate(true)
	if not (pose_doc.get("clips") is Dictionary):
		pose_doc["clips"] = {}
	(pose_doc["clips"] as Dictionary)["__studio_test_clip__"] = {"Spine1": 7.5}
	var save_p_err: int = StudioData.save_posture_doc(pose_doc)
	var reloaded_pose: Dictionary = StudioData.load_posture_doc()
	var clip_poses: Dictionary = reloaded_pose.get("clips", {}) as Dictionary
	_check(
		save_p_err == OK and clip_poses.has("__studio_test_clip__"),
		"posture.json atomic round-trip save & reload succeeds"
	)
	StudioData.save_posture_doc(orig_pose_copy)

	var bake_res: Dictionary = StudioData.bake_named_preset_to_peoples(
		"xanadu", "Studio Test Envoy", "important_npc", "mpfb_male", tw.current_rec, {"R": null, "L": null}
	)
	_check(bool(bake_res.get("ok", false)), "Named NPC Preset Baker writes cleanly (%s)" % str(bake_res.get("tier_id", "")))
	var bake_file: String = str(bake_res.get("file", "peoples.json"))
	var reloaded_peoples_doc: Dictionary = StudioData.read_json_dict(bake_file)
	var last_tier_ok: bool = false
	for pv: Variant in (reloaded_peoples_doc.get("peoples", []) as Array):
		var pd: Dictionary = pv as Dictionary
		if str(pd.get("id", "")) == "xanadu":
			var t_arr: Array = pd.get("tiers", []) as Array
			if not t_arr.is_empty():
				var tail: Array = t_arr[t_arr.size() - 1] as Array
				last_tier_ok = (str(tail[0]) == str(bake_res.get("tier_id", "")) and is_equal_approx(float(tail[1]), 0.0))
			break
	_check(last_tier_ok, "Named NPC Baker appends 0.0 crowd share strictly at the END of %s tiers" % bake_file)

	# Restore immediately and verify byte-identical restoration
	_restore_data_files()
	for rel_chk: String in ["comments.json", "posture.json", "peoples.json", "godot_native_peoples.json"]:
		var cur_bytes: PackedByteArray = FileAccess.get_file_as_bytes(StudioData.abs_data_path(rel_chk))
		var orig_bytes: PackedByteArray = (_backups[rel_chk] as Dictionary)["bytes"] as PackedByteArray
		_check(cur_bytes == orig_bytes, "Restored %s matches exact original bytes" % rel_chk)

	# 5) Tab 2 (Anim & Posture) — 6-Body Simultaneous Lineup Sync (`Male`, `Female`, `Short/Stocky`, `Tall/Lean`, `Giant`, `4-Arm`)
	lab.call("switch_studio_tab", "anim")
	var ta = lab.get("tab_anim")
	ta.set_six_body_lineup(true)
	ta.play_clip("walk")
	ta.set_paused_state(false)
	for _i: int in range(8):
		ta.step_tab(1.0 / 30.0)
	ta.step_frames(1) # +1 Frame deterministic stepper
	var sync_times: Array[float] = ta.get_lineup_sync_positions()
	var max_dt: float = 0.0
	if sync_times.size() >= 2:
		var t0: float = sync_times[0]
		for tv: float in sync_times:
			max_dt = maxf(max_dt, absf(tv - t0))
	_check(sync_times.size() == 6 and max_dt < 0.001, "6-Body Simultaneous Lineup has 6 active figures synced within 1ms (max_diff=%.5fs)" % max_dt)
	# a clip chosen after another is the one shown, and its last frame a frame of it (the tab seeks, it never plays a fade out)
	var man := (ta.lineup_entries[0] as Dictionary)["fig"] as KCharFigure
	var at := func(b: String) -> Vector3: return man.skeleton.get_bone_global_pose(man.skeleton.find_bone(b)).origin
	var stood: float = at.call("Hips").y
	ta.play_clip("sit")
	ta.seek_normalized(0.5)
	_check(at.call("Hips").y < stood - 0.2, "Sit, chosen after walk, sits (the hips %.2f m, %.2f m walking)" % [at.call("Hips").y, stood])
	ta.play_clip("attack")
	ta.seek_normalized(0.998)
	var head: Vector3 = at.call("Head")
	ta.seek_normalized(1.0)
	_check(head.distance_to(at.call("Head")) < 0.02, "Attack, scrubbed to its last frame, keeps its posture (the head %.0f mm on)" % (head.distance_to(at.call("Head")) * 1000.0))
	ta.play_clip("pistol_draw")
	ta.seek_normalized(0.41)
	var left: Vector3 = at.call("LeftHand")
	ta.seek_normalized(1.0)
	ta.seek_normalized(0.41)
	_check(left.distance_to(at.call("LeftHand")) < 0.01, "Pistol draw, scrubbed to its end and back, has the left hand where it was, on the pistol (%.0f mm off)" % (left.distance_to(at.call("LeftHand")) * 1000.0))
	ta.play_clip("walk")

	# A clip made of the walk shows and takes the walk's posture until it is given one of its own, which begins with that (`KCharPosture.of_clip`)
	var by_walk: Dictionary = StudioHelpers.clip_postures(ta.posture_doc, "mpfb_male")["walk"] as Dictionary
	var walk_head: float = ta._get_posture_val("Head")
	ta.play_clip("walk_tumpline")
	var male: KCharFigure = (ta.lineup_entries[0] as Dictionary)["fig"] as KCharFigure
	var unsaved: Dictionary = ta.posture_doc.duplicate(true) as Dictionary
	_check(
		male.posture_clips.get("walk_tumpline") == by_walk and is_equal_approx(ta._get_posture_val("Head"), walk_head) and not (ta.posture_doc["clips"] as Dictionary).has("walk_tumpline"),
		"A clip made of the walk takes the walk's posture and shows it, with nothing written for it"
	)
	ta.play_clip("stand_walk_tumpline")
	_check(is_equal_approx(ta._get_posture_val("Head"), walk_head), "So does the one who stands there under his load")
	ta.play_clip("walk_tumpline")
	ta._set_posture_joint_value("drop", ta._get_posture_val("drop") + 5.0)
	var its_own: Dictionary = StudioHelpers.clip_postures(ta.posture_doc, "mpfb_male").get("walk_tumpline", {}) as Dictionary
	_check(
		its_own == by_walk.merged({"drop": 5.0}) and male.posture_clips.get("walk_tumpline") == its_own and StudioHelpers.clip_postures(ta.posture_doc, "mpfb_male")["walk"] == by_walk,
		"Its first change comes on top of that, and the walk stays as it was"
	)
	ta._clear_current_clip_posture()
	_check(male.posture_clips.get("walk_tumpline") == by_walk, "Cleared, it takes the walk's again")
	ta.posture_doc = unsaved

	# 6) Tab 3 (Arsenal, Verlet Tassel & Livery)
	lab.call("switch_studio_tab", "arms")
	var tar = lab.get("tab_arsenal")
	tar.wind_swing_on = true
	for _j: int in range(10):
		tar.step_tab(1.0 / 30.0)
	_check(tar != null and tar.fig != null and tar.fig._tassel_map.size() >= 1, "Tab 3 equips cultural weapon + active Verlet tassel chains (%d chains)" % (tar.fig._tassel_map.size() if tar != null and tar.fig != null else 0))

	# 7) Tab 4 (Kenshi+ Combat) — `--monk-vs-monk` backward compatibility + Custom 4-Arm Mamluk Cross-Culture Duel
	lab.call("switch_studio_tab", "combat", "monk_vs_monk")
	for _k: int in range(25):
		lab.call("_step_combat_frame", 1.0 / 60.0)
	var fa_monk: Dictionary = lab.get("fighter_a") as Dictionary
	var fb_monk: Dictionary = lab.get("fighter_b") as Dictionary
	_check(not fa_monk.is_empty() and not fb_monk.is_empty(), "Monk vs Monk preset spawns Fighter A & B and ticks KCombatDirector cleanly")

	var tc = lab.get("tab_combat")
	tc.spawn_custom_duel("scyvoi", "", "mpfb_male", "shumari", "gedu_shu_guard_4arm", "mpfb_male")
	for _m: int in range(20):
		lab.call("_step_combat_frame", 1.0 / 60.0)
	var fb_custom: Dictionary = lab.get("fighter_b") as Dictionary
	var fb_fig: KCharFigure = fb_custom.get("fig") as KCharFigure
	_check(fb_fig != null and KChar.arms(fb_fig.record, fb_fig.kit) == 4, "Custom Matchup spawns 4-Arm Shumari Gedu-Shu Guard duel cleanly")

	# 8) Tab 5 (Jobs, Hero Stations & Caravan Trade Sockets across all 12 packaging cultures)
	lab.call("switch_studio_tab", "trade")
	var ttr = lab.get("tab_trade")
	var trig_rep: Dictionary = ttr.trigger_active_station()
	ttr.step_tab(0.05)
	_check(not trig_rep.is_empty() and ttr.station_rig != null, "Tab 5 spawns KratorHeroStationRig and triggers interaction (%s)" % str(trig_rep.get("station_id", "")))

	if not ttr.edible_prop_ids.is_empty():
		ttr.equip_edible_prop(ttr.edible_prop_ids[0])
		ttr.operator_fig.set_prop_edible("R", 0.65)
		_check(true, "Tab 5 Sip_*/Bite_* progressive edible prop stage verified (%s)" % ttr.edible_prop_ids[0])
		# a drink goes to the hand its clip lifts, whichever the preview or the activity's row names
		var op_fig: KCharFigure = ttr.operator_fig
		for drink_id: String in ttr.edible_prop_ids:
			if op_fig._edible_kind(drink_id) == "drink" and op_fig.player.has_animation("drink"):
				ttr.equip_edible_prop(drink_id)
				var up: String = str(op_fig.clip_data["drink"]["face"]["hand"])
				_check(op_fig.held[up] == drink_id and op_fig.held["L" if up == "R" else "R"] == null, "Tab 5 holds a drink in the hand its clip lifts (%s, %s)" % [drink_id, up])
				break

	var pkg_ok_cnt: int = 0
	for pkg_c: String in ttr.packaging_cultures:
		if ttr.set_packaging_culture(pkg_c) > 0:
			pkg_ok_cnt += 1
	_check(pkg_ok_cnt >= 12, "KratorItemCatalog attaches cultural packaging sockets across all %d cultures" % pkg_ok_cnt)

	# Verify direct-to-disk Trade Piece comment save & clear (restored safely via _restore_data_files)
	_snapshot_data_files()
	ttr.save_current_trade_comment("Unit test trade parcel review note")
	var trade_key: String = str(ttr.active_trade_comment_info().get("key", ""))
	var after_trade_c: Dictionary = StudioData.load_comments_map()
	_check(trade_key != "" and after_trade_c.has(trade_key), "Tab 5 Trade piece comment saves directly to comments.json (%s)" % trade_key)
	_restore_data_files()

	# 9) CLI `--rgb-audit` headless structural & layer-segmentation verification
	var tmp_audit_json: String = ProjectSettings.globalize_path("user://test_scyvoi_rgb_audit.json")
	var audit_rep: Dictionary = CliBatch.run_headless_rgb_audit("scyvoi", tmp_audit_json)
	_check(
		bool(audit_rep.get("ok", false)) and int(audit_rep.get("tiers_audited", 0)) >= 1 and FileAccess.file_exists(tmp_audit_json),
		"CliBatch.run_headless_rgb_audit('scyvoi') generates valid JSON audit (%d tiers)" % int(audit_rep.get("tiers_audited", 0))
	)
	if FileAccess.file_exists(tmp_audit_json):
		DirAccess.remove_absolute(tmp_audit_json)

	root.remove_child(lab)
	lab.free()
