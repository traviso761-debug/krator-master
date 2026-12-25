# Automated Headless Verification Suite for Character Creator, Preset Store, Gallery Selector,
# 3rd-Person Exploration WalkerAvatarRig, and Kenshi+ Sparring Preset Integration.
#
# Run headless:
#   "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot -s res://tests/character_creator_test.gd
extends SceneTree

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const TEST_STORE_PATH := "user://character_creator_test_store.json"

const BANNED_IDS := [
	"sasquatch", "khaayken", "coyote_men", "lizardmen", "frogmen", "hykkousoi",
	"giants", "free_giants", "mpfb_giant", "dalabites", "extraplanar",
	"screamers", "valley_mutants", "cyber_liches", "cyberliches", "ancients_valley",
	"bandits", "captives_and_arena", "hazmat_and_trades", "painted_men",
]

var fails := 0
var _frame := 0
var _saved_custom_id := "preset_custom_test_wayfarer"
var _active_scene_node: Node = null


func ok(label: String, cond: bool, detail: String = "") -> void:
	if not cond:
		fails += 1
	print(("PASS  " if cond else "FAIL  ") + label + ("  (" + detail + ")" if detail != "" else ""))


func _cleanup_test_store_file() -> void:
	var abs_p := ProjectSettings.globalize_path(TEST_STORE_PATH)
	if FileAccess.file_exists(abs_p):
		DirAccess.remove_absolute(abs_p)


func _count_visible_meshes(fig: KCharFigure) -> int:
	if fig == null or fig.skeleton == null:
		return 0
	var n := 0
	for ch in fig.skeleton.get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).visible and (ch as MeshInstance3D).mesh != null:
			n += 1
	return n


func _initialize() -> void:
	_cleanup_test_store_file()
	PlayerAvatar.set_store_path_override(TEST_STORE_PATH)

	_test_0_stored_pcs_match_their_specs()
	_cleanup_test_store_file()
	_test_1_allowed_human_cultures()
	_test_2_all_cultures_male_and_female_kchar_apply()
	_test_3_preset_persistence_roundtrip()
	_test_4_walker_avatar_rig_visibility_and_locomotion()
	_test_5_all_modified_scripts_compile_cleanly()


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 1:
		_mount_scene("res://character_creator.tscn")
		return false
	if _frame == 3:
		_verify_character_creator_scene()
		_unmount_scene()
		_mount_scene("res://gallery.tscn")
		return false
	if _frame == 5:
		_verify_gallery_scene()
		_unmount_scene()
		KratorGalleryNav.pending_entry = {
			"scene": "res://character_lab.tscn",
			"mode": "combat",
			"preset": "player_preset_duel",
			"user_preset_id": _saved_custom_id,
		}
		_mount_scene("res://character_lab.tscn")
		return false
	if _frame == 7:
		_verify_character_lab_sparring_scene()
		_unmount_scene()
		KratorGalleryNav.pending_entry = {}
		PlayerAvatar.set_store_path_override("")
		_cleanup_test_store_file()
		print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _mount_scene(scene_path: String) -> void:
	var packed := load(scene_path) as PackedScene
	ok("Load PackedScene " + scene_path, packed != null)
	if packed != null:
		_active_scene_node = packed.instantiate()
		root.add_child(_active_scene_node)


func _unmount_scene() -> void:
	if _active_scene_node != null and is_instance_valid(_active_scene_node):
		root.remove_child(_active_scene_node)
		_active_scene_node.queue_free()
		_active_scene_node = null


# A Recruitable PC's saved copy must draw as its spec says (2026-12-07: Coyote, the Toad-Lake Pathfinder and the
# Hoar-Table Hunter were saved while their culture was unknown, fell to jimjam and drew as plain humans in the creator).
# 1. every spec survives sanitize_preset with its identity whole (culture, tier, gender, kind, hold, outfit): a people
#    the creator does not list must still be kept for a PC, never turned to jimjam;
# 2. a saved copy older than its spec's "rev" (here: culture spoiled, rev taken away) is replaced by the spec on load;
# 3. the owner's own store (user://character_presets.json, read only) is scanned: a PC copy at its spec's rev that
#    differs in culture or tier will never be replaced, so its spec wants a higher rev. Reported as WARN, not failed:
#    it is this machine's state, not the code's.
const PC_IDENTITY_KEYS := ["culture", "tier", "gender", "preset_kind", "hold", "outfit"]


func _pc_identity_diff(a: Dictionary, b: Dictionary, keys: Array) -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in keys:
		if not b.has(k):
			continue
		var bv: Variant = b[k]
		var av: Variant = a.get(k)
		if bv is Dictionary:
			# key by key, over the spec's keys (sanitize adds defaults such as hold's "both", and may reorder)
			var ad: Dictionary = av if av is Dictionary else {}
			for kk: Variant in (bv as Dictionary):
				if str(ad.get(kk, "")) != str((bv as Dictionary)[kk]):
					out.append("%s.%s %s != %s" % [k, str(kk), str(ad.get(kk, "")), str((bv as Dictionary)[kk])])
		elif str(av if av != null else "") != str(bv):
			out.append("%s %s != %s" % [k, str(av), str(bv)])
	return out


func _test_0_stored_pcs_match_their_specs() -> void:
	var specs := PlayerAvatar.RECRUITABLE_PC_SPECS
	var bad := PackedStringArray()
	for spec: Dictionary in specs:
		var d := _pc_identity_diff(PlayerAvatar.sanitize_preset(spec), spec, PC_IDENTITY_KEYS)
		if not d.is_empty():
			bad.append("%s: %s" % [String(spec.get("id", "")), ", ".join(d)])
	ok("Every Recruitable PC spec keeps its culture, tier, gender, hold and outfit through sanitize_preset (%d specs)" % specs.size(),
		bad.is_empty(), "; ".join(bad))

	# a store of stale copies: each PC with a rev, saved with its culture spoiled and no rev
	var stale: Array = []
	var revised := {}
	for spec: Dictionary in specs:
		if int(spec.get("rev", 0)) <= 0:
			continue
		var cp := PlayerAvatar.sanitize_preset(spec)
		cp.erase("rev")
		cp["culture"] = "jimjam"
		stale.append(cp)
		revised[String(spec["id"])] = spec
	PlayerAvatar.save_store({"presets": stale, "selected_id": String(stale[0]["id"]) if not stale.is_empty() else ""})
	var loaded: Array = PlayerAvatar.load_store().get("presets", [])
	var not_replaced := PackedStringArray()
	for pv: Variant in loaded:
		if pv is Dictionary and revised.has(String((pv as Dictionary).get("id", ""))):
			var sp: Dictionary = revised[String(pv["id"])]
			if not _pc_identity_diff(pv, sp, ["culture", "tier"]).is_empty():
				not_replaced.append(String(pv["id"]))
	ok("A saved PC copy older than its spec's rev is replaced on load (%d revised PCs)" % revised.size(),
		not revised.is_empty() and not_replaced.is_empty(), "kept stale: " + ", ".join(not_replaced))

	# what the roster says of a body is what is drawn, a 0 too (2026-12-25: Kiri and Kamal, 0, stood at their outfits' weight);
	# and in a copy that lost its 0 it is 0 again: one saved before that day, or one whose slider the creator put back to 0
	var off := PackedStringArray()
	var off_copy := PackedStringArray()
	var at_stake := PackedStringArray()        # (a 0 of the roster's where the outfit has a value: without any, this checks nothing)
	for spec: Dictionary in specs:
		var kit := PlayerAvatar.get_kit_dict("mpfb_female" if String(spec["gender"]) == "female" else "mpfb_male")
		var says: Dictionary = spec["morph"]
		var drawn: Dictionary = PlayerAvatar.build_kchar_record(spec, kit)["morph"]
		var lost := spec.duplicate(true)
		lost["id"] = "a_copy"
		for k: String in says:
			if float(says[k]) == 0.0:
				(lost["morph"] as Dictionary).erase(k)
		(lost["morph"] as Dictionary).erase("weight")
		var drawn_copy: Dictionary = PlayerAvatar.build_kchar_record(lost, kit)["morph"]
		var own := KChar.blank(kit)
		KratorCharStudioData.apply_outfit_set_overrides(own, PlayerAvatar.get_people_dict(String(spec["culture"])), String(kit.get("body", "")), String(spec["tier"]))
		var own_m: Dictionary = own["morph"] if own.get("morph") is Dictionary else {}
		for k: String in says:
			var want := float(says[k])
			if not is_equal_approx(float(drawn.get(k, 0.0)), want):
				off.append("%s %s %.2f for %.2f" % [spec["id"], k, float(drawn.get(k, 0.0)), want])
			if k == "weight" or want == 0.0:
				if float(drawn_copy.get(k, 0.0)) != 0.0:
					off_copy.append("%s %s %.2f for 0" % [spec["id"], k, float(drawn_copy[k])])
				if want == 0.0 and float(own_m.get(k, 0.0)) != 0.0:
					at_stake.append("%s %s %.2f" % [spec["id"], k, float(own_m[k])])
	ok("Every Recruitable PC is drawn with the roster's own shape values, a 0 too (%s in the outfits)" % ", ".join(at_stake),
		off.is_empty() and not at_stake.is_empty(), "; ".join(off))
	ok("In a copy that lost a 0, or whose slider went back to 0, it is 0", off_copy.is_empty(), "; ".join(off_copy))

	# the owner's store, read only
	var own_path := ProjectSettings.globalize_path(PlayerAvatar.DEFAULT_STORE_PATH)
	if FileAccess.file_exists(own_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(own_path))
		var by_id := {}
		for spec: Dictionary in specs:
			by_id[String(spec["id"])] = spec
		var stuck := PackedStringArray()
		for pv: Variant in (parsed.get("presets", []) if parsed is Dictionary and parsed.get("presets") is Array else []):
			if not (pv is Dictionary) or not by_id.has(String((pv as Dictionary).get("id", ""))):
				continue
			var sp: Dictionary = by_id[String(pv["id"])]
			if int((pv as Dictionary).get("rev", 0)) >= int(sp.get("rev", 0)):
				var d := _pc_identity_diff(pv, sp, ["culture", "tier"])
				if not d.is_empty():
					stuck.append("%s (%s)" % [String(pv["id"]), ", ".join(d)])
		print(("WARN  " if not stuck.is_empty() else "PASS  ") + "The owner's saved PCs match their specs" +
			("  (raise the rev of: " + "; ".join(stuck) + ")" if not stuck.is_empty() else ""))


func _test_1_allowed_human_cultures() -> void:
	var allowed := PlayerAvatar.get_allowed_cultures()
	ok("KratorPlayerAvatar exposes 20 verified human cultures", allowed.size() == 20, "count=%d" % allowed.size())

	var leaked := PackedStringArray()
	var seen_ids := {}
	for c in allowed:
		var cid := String(c.get("id", ""))
		seen_ids[cid] = true
		if BANNED_IDS.has(cid):
			leaked.append(cid)
	for b in BANNED_IDS:
		if PlayerAvatar.is_allowed_culture(b):
			leaked.append(b)
	ok("Zero non-humans, monsters, or giants in allowed cultures", leaked.is_empty(), "leaked=%s" % str(leaked))

	var etn_p := PlayerAvatar.get_people_dict("eternian")
	var etn_skins: Array = etn_p.get("skin", [])
	ok("Eternian culture uses natural human skin palette", etn_skins.has("#f0d5be") and etn_skins.has("#9c6d4c"), str(etn_skins))


func _test_2_all_cultures_male_and_female_kchar_apply() -> void:
	ok("Character pieces exist on disk", KratorSimCrowd.has_character_pieces())
	if not KratorSimCrowd.has_character_pieces():
		return

	var fig_m := KratorSimCrowd.create_cached_figure("mpfb_male")
	var fig_f := KratorSimCrowd.create_cached_figure("mpfb_female")
	root.add_child(fig_m)
	root.add_child(fig_f)

	var allowed := PlayerAvatar.get_allowed_cultures()
	var missing_glbs := PackedStringArray()
	var zero_mesh_cases := PackedStringArray()
	var bad_combat_props := PackedStringArray()
	var total_checked := 0

	for c in allowed:
		var cid := String(c["id"])
		for gender in ["male", "female"]:
			total_checked += 1
			var fig_cur := fig_f if gender == "female" else fig_m
			var preset := PlayerAvatar.roll_random_preset(400 + total_checked * 13, cid, gender)
			preset["morph"]["ear-shape-pointed-triangle"] = 0.95 # verify non-human ear morph is stripped!
			var rec := PlayerAvatar.build_kchar_record(preset, fig_cur.kit)
			if (rec.get("morph", {}) as Dictionary).has("ear-shape-pointed-triangle"):
				missing_glbs.append("%s/%s:pointed-ears-not-stripped" % [cid, gender])

			var parts := KChar.parts(rec, fig_cur.kit)
			for pt in parts:
				var glb_p := "res://data/characters/pieces/%s.glb" % String(pt["key"])
				if not FileAccess.file_exists(glb_p):
					missing_glbs.append("%s/%s:%s" % [cid, gender, glb_p])

			fig_cur.apply(rec)
			fig_cur.play("idle")
			fig_cur._process(0.05)
			var vis_n := _count_visible_meshes(fig_cur)
			if vis_n < 2:
				zero_mesh_cases.append("%s/%s(vis=%d)" % [cid, gender, vis_n])

			# Also check headgear-off path
			var preset_no_hat := preset.duplicate(true)
			preset_no_hat["show_headgear"] = false
			var rec_no_hat := PlayerAvatar.build_kchar_record(preset_no_hat, fig_cur.kit)
			if rec_no_hat["armour"]["head"] != null:
				missing_glbs.append("%s/%s:headgear-not-hidden" % [cid, gender])

			# Check combat spec weapon prop paths
			var cspec := PlayerAvatar.build_combat_spec_from_preset(preset)
			var hold_d: Dictionary = cspec.get("hold", {})
			for side in ["R", "L"]:
				if hold_d.get(side) != null:
					var prop_p := "res://data/characters/pieces/props/%s.glb" % String(hold_d[side])
					if not FileAccess.file_exists(prop_p):
						bad_combat_props.append("%s:%s" % [cid, prop_p])

	root.remove_child(fig_m)
	root.remove_child(fig_f)

	var idle_list := PlayerAvatar.get_allowed_idle_clips()
	var missing_idles := PackedStringArray()
	for ic in idle_list:
		var cid_idle := String(ic.get("id", ""))
		if fig_m.player == null or not fig_m.player.has_animation(cid_idle):
			missing_idles.append("male:" + cid_idle)
		if fig_f.player == null or not fig_f.player.has_animation(cid_idle):
			missing_idles.append("female:" + cid_idle)
	ok("All %d selectable Default Idle clips exist on both male & female rigs" % idle_list.size(),
		idle_list.size() >= 20 and missing_idles.is_empty(),
		"count=%d, missing=%s" % [idle_list.size(), str(missing_idles)])

	fig_m.free()
	fig_f.free()

	ok("All 40 human culture x gender combinations have 0 missing .glb files",
		total_checked == 40 and missing_glbs.is_empty(),
		"checked=%d, issues=%s" % [total_checked, str(missing_glbs)])
	ok("All 40 human culture x gender combinations apply cleanly to KCharFigure with >= 2 visible meshes",
		zero_mesh_cases.is_empty(),
		"bad=%s" % str(zero_mesh_cases))
	ok("All 20 cultures resolve verified Sparring weapon props on disk",
		bad_combat_props.is_empty(),
		"bad=%s" % str(bad_combat_props))


func _test_3_preset_persistence_roundtrip() -> void:
	var init_store := PlayerAvatar.load_store()
	var init_presets: Array = init_store.get("presets", [])
	var pc_ids_found := {}
	var pc_bad := PackedStringArray()
	for pv in init_presets:
		if pv is Dictionary:
			var pd: Dictionary = pv
			pc_ids_found[String(pd.get("id", ""))] = true
			if String(pd.get("preset_kind", "")) == "pc":
				var fg_pc := PlayerAvatar.spawn_figure_from_preset(pd, true, true)
				if fg_pc == null or _count_visible_meshes(fg_pc) < 3:
					pc_bad.append(String(pd.get("id", "")))
				if fg_pc != null:
					fg_pc.free()
	var has_new_pcs := (
		pc_ids_found.has("pc_ogadei")
		and pc_ids_found.has("pc_dawron")
		and pc_ids_found.has("pc_stefania")
		and pc_ids_found.has("pc_henrix")
		and pc_ids_found.has("pc_darmodhi")
		and pc_ids_found.has("pc_jaqaar")
		and pc_ids_found.has("pc_rorri")
		and pc_ids_found.has("pc_zeni")
		and pc_ids_found.has("pc_styv")
	)
	var exp_default := 3 + PlayerAvatar.RECRUITABLE_PC_SPECS.size()
	ok("Default preset store seeds %d presets (3 Wayfarers + %d Recruitable PCs) cleanly" % [exp_default, PlayerAvatar.RECRUITABLE_PC_SPECS.size()],
		init_presets.size() == exp_default and has_new_pcs and pc_bad.is_empty() and String(init_store.get("selected_id", "")) != "",
		"count=%d, has_new_pcs=%s, pc_bad=%s" % [init_presets.size(), str(has_new_pcs), str(pc_bad)])

	var custom := {
		"id": _saved_custom_id,
		"name": "Zahara Al-Rim",
		"culture": "dasri",
		"gender": "female",
		"show_headgear": false,
		"idle_clip": "ual_arms_folded",
		"skin": "#bb8d63",
		"hair": "braid01",
		"beard": "",
		"hair_color": "#1f1813",
		"eye_color": "#5a3a22",
		"ancestry": {"african": 0.22, "asian": 0.14, "caucasian": 0.64},
		"morph": {
			"height": 0.14,
			"muscle": 0.34,
			"weight": -0.08,
			"nose-scale-vert-decr-incr": 0.21,
			"cheek-bones-decr-incr": 0.28,
		},
		"seed": 777,
	}
	PlayerAvatar.upsert_preset(custom, true)

	# Reload fresh from disk and assert 100% round-trip fidelity
	var reloaded := PlayerAvatar.get_active_preset()
	var rmorph: Dictionary = reloaded.get("morph", {})
	var ranc: Dictionary = reloaded.get("ancestry", {})
	var fields_match := (
		String(reloaded.get("id", "")) == _saved_custom_id
		and String(reloaded.get("name", "")) == "Zahara Al-Rim"
		and String(reloaded.get("culture", "")) == "dasri"
		and String(reloaded.get("gender", "")) == "female"
		and bool(reloaded.get("show_headgear", true)) == false
		and String(reloaded.get("idle_clip", "")) == "ual_arms_folded"
		and String(reloaded.get("skin", "")) == "#bb8d63"
		and String(reloaded.get("hair", "")) == "braid01"
		and String(reloaded.get("hair_color", "")) == "#1f1813"
		and String(reloaded.get("eye_color", "")) == "#5a3a22"
		and absf(float(ranc.get("caucasian", 0.0)) - 0.64) < 0.005
		and absf(float(rmorph.get("height", 0.0)) - 0.14) < 0.005
		and absf(float(rmorph.get("muscle", 0.0)) - 0.34) < 0.005
		and absf(float(rmorph.get("cheek-bones-decr-incr", 0.0)) - 0.28) < 0.005
		and int(reloaded.get("seed", 0)) == 777
	)
	ok("Custom preset saves, reloads from disk, and activates with 100% field fidelity", fields_match, str(reloaded))


func _test_4_walker_avatar_rig_visibility_and_locomotion() -> void:
	var walker_mock := Node3D.new()
	var walker_mesh := MeshInstance3D.new()
	walker_mesh.visible = true
	walker_mock.add_child(walker_mesh)
	root.add_child(walker_mock)

	var rig := PlayerAvatar.attach_to_walker(walker_mock, -0.90, walker_mesh)
	ok("WalkerAvatarRig spawns active KCharFigure at foot_offset_y", rig != null and rig.fig != null and absf(rig.position.y - (-0.90)) < 1e-4)

	# Case A: Free-fly mode (walk_mode == false) -> hidden!
	rig.sync_walker(0.016, false, false, Vector3.ZERO, 0.0, false)
	ok("WalkerAvatarRig hidden when walk_mode == false", rig.visible == false and walker_mesh.visible == false)

	# Case B: 1st-person walk (walk_mode == true, first_person == true) -> hidden!
	rig.sync_walker(0.016, true, true, Vector3(0.0, 0.0, -6.0), 0.0, false)
	ok("WalkerAvatarRig hidden in 1st-person walk mode", rig.visible == false and walker_mesh.visible == false)

	# Case C: 3rd-person walk (walk_mode == true, first_person == false) -> VISIBLE, placeholder hidden! At a walk's speed: the
	# clip goes by the speed over the ground (kchar_stride.gd), and the worlds' own 6 m/s is a run
	rig.sync_walker(0.016, true, false, Vector3(0.0, 0.0, -1.6), 0.0, false)
	for _i in 4:
		rig.sync_walker(0.033, true, false, Vector3(0.0, 0.0, -1.6), 0.0, false)
	var anim_pos := rig.fig.player.current_animation_position if rig.fig.player != null else 0.0
	var fwd_z := (Basis(Vector3.UP, rig.current_yaw) * Vector3(0.0, 0.0, 1.0)).z
	ok("WalkerAvatarRig visible in 3rd-person walk mode, placeholder hidden, faces forward (-Z) & advances walk clip",
		rig.visible == true and walker_mesh.visible == false and rig.current_clip == "walk" and anim_pos > 0.02 and fwd_z < -0.95,
		"vis=%s, clip=%s, t=%.3f, fwd_z=%.3f" % [str(rig.visible), rig.current_clip, anim_pos, fwd_z])

	rig.sync_walker(0.033, true, false, Vector3(0.0, 0.0, -6.0), 0.0, false)
	ok("WalkerAvatarRig runs at the worlds' own 6 m/s, sprint or not", rig.current_clip == "run", "clip=%s" % rig.current_clip)

	# Case D: Sprint -> transitions to "run"
	rig.sync_walker(0.033, true, false, Vector3(0.0, 0.0, -11.5), 0.0, true)
	ok("WalkerAvatarRig transitions to run clip when sprinting", rig.current_clip == "run", "clip=%s" % rig.current_clip)

	# Case E: Standing still -> transitions to preset's chosen Default Idle ("ual_arms_folded")
	rig.sync_walker(0.033, true, false, Vector3.ZERO, 0.0, false)
	ok("WalkerAvatarRig plays preset's chosen Default Idle when standing still",
		rig.current_clip == "ual_arms_folded" and rig.fig._clip == "ual_arms_folded",
		"clip=%s" % rig.current_clip)

	root.remove_child(walker_mock)
	walker_mock.queue_free()


func _test_5_all_modified_scripts_compile_cleanly() -> void:
	var scripts := [
		"res://krator/player_avatar.gd",
		"res://character_creator.gd",
		"res://gallery.gd",
		"res://krator/gallery_nav.gd",
		"res://demo_launcher.gd",
		"res://character_lab.gd",
		"res://krator/world_walk.gd",
		"res://kits_inspector.gd",
		"res://vehicles_inspector.gd",
		"res://biome_testbed.gd",
		"res://krator/catch_bowl.gd",
	]
	var bad := PackedStringArray()
	for sp in scripts:
		var scr := load(sp) as Script
		if scr == null or not scr.can_instantiate():
			bad.append(sp)
	ok("All 11 owned GDScript files parse and compile cleanly", bad.is_empty(), "bad=%s" % str(bad))


func _verify_character_creator_scene() -> void:
	ok("character_creator.tscn instantiated cleanly", _active_scene_node != null)
	if _active_scene_node == null:
		return
	var c_fig := _active_scene_node.get("fig") as KCharFigure
	var c_opt := _active_scene_node.get("_culture_opt") as OptionButton
	var p_opt := _active_scene_node.get("_preset_opt") as OptionButton
	var i_opt := _active_scene_node.get("_idle_opt") as OptionButton
	var tab_grid := _active_scene_node.get("_preset_tab_grid") as GridContainer
	var cur_pose := String(_active_scene_node.get("_current_pose_clip"))
	var exp_total := 4 + PlayerAvatar.RECRUITABLE_PC_SPECS.size()
	ok("Character Creator has live KCharFigure, %d cultures, %d presets, and medium-thumbnail + name preset cards" % [PlayerAvatar.ALLOWED_CULTURES.size(), exp_total],
		c_fig != null and c_opt != null and c_opt.item_count == PlayerAvatar.ALLOWED_CULTURES.size() and p_opt != null and p_opt.item_count == exp_total and tab_grid != null and tab_grid.get_child_count() == exp_total,
		"cultures=%d, presets=%d, cards=%d" % [c_opt.item_count if c_opt != null else -1, p_opt.item_count if p_opt != null else -1, tab_grid.get_child_count() if tab_grid != null else -1])
	var first_card := tab_grid.get_child(0) if (tab_grid != null and tab_grid.get_child_count() > 0) else null
	var thumb_node := first_card.find_child("PresetThumb", true, false) as TextureRect if first_card != null else null
	var name_node := first_card.find_child("PresetName", true, false) as Label if first_card != null else null
	ok("Character preset cards render medium-size thumbnail (>= 160x200) and character name",
		thumb_node != null and thumb_node.texture != null and thumb_node.custom_minimum_size.x >= 160.0 and name_node != null and name_node.text != "",
		"thumb=%s, name=%s" % [str(thumb_node.custom_minimum_size if thumb_node != null else Vector2.ZERO), name_node.text if name_node != null else ""])
	ok("Character Creator defaults to A-Pose on open and syncs preset's Default Idle dropdown",
		cur_pose == "a_pose" and c_fig != null and c_fig._clip == "" and i_opt != null and i_opt.item_count >= 20,
		"pose=%s, fig_clip='%s', idles=%d" % [cur_pose, c_fig._clip if c_fig != null else "null", i_opt.item_count if i_opt != null else -1])
	_active_scene_node.call("_step_idle_clip", 1)
	var after_pose := String(_active_scene_node.get("_current_pose_clip"))
	var after_preset: Dictionary = _active_scene_node.get("current_preset")
	var after_idle := String(after_preset.get("idle_clip", ""))
	ok("Cycling Default Idle updates current_preset.idle_clip and previews it live on turntable",
		after_pose == "idle" and after_idle == "stretch" and c_fig != null and c_fig._clip == "stretch",
		"pose=%s, idle_clip=%s, fig_clip=%s" % [after_pose, after_idle, c_fig._clip if c_fig != null else "null"])


func _verify_gallery_scene() -> void:
	ok("gallery.tscn instantiated cleanly", _active_scene_node != null)
	if _active_scene_node == null:
		return
	var av_opt = _active_scene_node.get("avatar_opt") as OptionButton
	var entries_arr: Array = _active_scene_node.get("entries")
	var has_creator_entry := false
	for e in entries_arr:
		if e is Dictionary and String((e as Dictionary).get("id", "")) == "lab:character_creator":
			has_creator_entry = true
			break
	var exp_gal_total := 4 + PlayerAvatar.RECRUITABLE_PC_SPECS.size()
	ok("Main Gallery includes Character Creator card and Active Avatar selector with %d presets" % exp_gal_total,
		has_creator_entry and av_opt != null and av_opt.item_count == exp_gal_total,
		"has_card=%s, presets=%d" % [str(has_creator_entry), av_opt.item_count if av_opt != null else -1])


func _verify_character_lab_sparring_scene() -> void:
	ok("character_lab.tscn instantiated cleanly", _active_scene_node != null)
	if _active_scene_node == null:
		return
	var mode_s := String(_active_scene_node.get("_mode"))
	var act_pr := String(_active_scene_node.get("_active_preset"))
	var fa: Dictionary = _active_scene_node.get("fighter_a")
	var fb: Dictionary = _active_scene_node.get("fighter_b")
	var fa_fig := fa.get("fig") as KCharFigure
	var fb_fig := fb.get("fig") as KCharFigure
	var fa_spec: Dictionary = fa.get("spec", {})
	var fa_rec: Dictionary = fa_fig.record if fa_fig != null else {}
	var fa_morph: Dictionary = fa_rec.get("morph", {}) if fa_rec.get("morph") is Dictionary else {}

	ok("Sparring Test Mode launches player_preset_duel with saved custom preset as Fighter A",
		mode_s == "combat"
		and act_pr == "player_preset_duel"
		and fa_fig != null
		and fb_fig != null
		and String(fa_spec.get("name", "")) == "Zahara Al-Rim"
		and String(fa_rec.get("skin", "")) == "#bb8d63"
		and absf(float(fa_morph.get("cheek-bones-decr-incr", 0.0)) - 0.28) < 0.005,
		"mode=%s, preset=%s, fighter_a=%s, skin=%s" % [mode_s, act_pr, String(fa_spec.get("name", "")), String(fa_rec.get("skin", ""))])
