# KratorNpcTalk: Godot 4 port of `archive/girder-hero/hero/89-talk.js`.
# Provides:
#   - Floating `.ktag.talk` overhead speech-bubble + speaker name pill over hovered / nearby talkable NPCs
#   - Bottom-centered `#talkBox` (`720x162`) with live 3D head-and-shoulders `#talkFace` portrait (`136x136`,
#     rendered at `272x272`, `fov = 28°` aimed at the speaker's `Head` bone), uppercase `#talkWho`,
#     multi-bubble `#talkSay` runner, and `#talkMore` (`click / E / Space to continue ▸` | `close ▸`)
#   - Triggered by pressing `E` when near an NPC OR double-clicking the NPC in 3D!
extends CanvasLayer

## a talk closed: its entry, and whether its last line had been shown (a host that moves a story on reads it)
signal closed(entry: Dictionary, heard_to_end: bool)

class BubbleIcon extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(16.0, 16.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var pts := PackedVector2Array([
			Vector2(2.5, 3.0),
			Vector2(13.5, 3.0),
			Vector2(13.5, 10.2),
			Vector2(6.8, 10.2),
			Vector2(3.8, 13.2),
			Vector2(3.8, 10.2),
			Vector2(2.5, 10.2),
		])
		draw_colored_polygon(pts, Color(0.847, 0.784, 0.604, 0.26))
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, Color(0.847, 0.784, 0.604, 0.96), 1.35, true)
		draw_line(Vector2(5.2, 5.6), Vector2(10.8, 5.6), Color(0.847, 0.784, 0.604, 0.95), 1.25, true)
		draw_line(Vector2(5.2, 7.9), Vector2(8.8, 7.9), Color(0.847, 0.784, 0.604, 0.95), 1.25, true)


var crowd: Node3D = null
var sim_layer: Node = null   # the host sim the talk window asks (Skywatch's, or KValleyTemper in walk.gd)
var extra_npcs: Array = []   # opt-in: talkable entries drawn outside the crowd's pool (a host's heroes on their own figures), same shape as crowd.npcs
var main_cam: Camera3D = null
var walker_hide_node: Node3D = null
var player_speaker: Node = null
var suppressed: bool = false

var _root_ctrl: Control = null
var _talk_tag: PanelContainer = null
var _talk_tag_lbl: Label = null

var _talk_box: PanelContainer = null
var _portrait_vp: SubViewport = null
var _talk_cam: Camera3D = null
var _face_tex: TextureRect = null
var _who_lbl: Label = null
var _role_badge: PanelContainer = null
var _role_lbl: Label = null
var _say_lbl: Label = null
var _more_lbl: Label = null
var _spar_btn: Button = null
var _chai_btn: Button = null
var _vouch_btn: Button = null
var _gossip_btn: Button = null
var _host_btns: Array = []    # the host sim's own talk actions (its get_talk_actions / do_talk_action): none for a host without them
var _portrait_light: OmniLight3D = null

var _open_npc: Dictionary = {}
var _step_idx: int = -1
var _saved_walker_vis: bool = false
var _walker_hidden_for_portrait: bool = false
var _hover_acc: float = 99.0
var _cached_hover_npc: Dictionary = {}


func _init() -> void:
	layer = 22
	name = "NpcTalkHUD"


func setup(p_crowd: Node3D, p_cam: Camera3D, p_walker_mesh: Node3D = null) -> void:
	crowd = p_crowd
	main_cam = p_cam
	walker_hide_node = p_walker_mesh
	if _portrait_light != null and _portrait_light.get_parent() == null and crowd != null:
		crowd.add_child(_portrait_light)


func _ready() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = "TalkRoot"
	_root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root_ctrl)

	# 1. Overhead `.ktag.talk` speech-bubble pill (`89-talk.js` lines 31-33, 50-53)
	_talk_tag = PanelContainer.new()
	_talk_tag.name = "TalkTag"
	_talk_tag.visible = false
	_talk_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag_sb := StyleBoxFlat.new()
	tag_sb.bg_color = Color(22.0 / 255.0, 20.0 / 255.0, 26.0 / 255.0, 0.82)
	tag_sb.border_color = Color(216.0 / 255.0, 200.0 / 255.0, 154.0 / 255.0, 0.58)
	tag_sb.set_border_width_all(1)
	tag_sb.set_corner_radius_all(12)
	tag_sb.content_margin_left = 7.0
	tag_sb.content_margin_right = 9.0
	tag_sb.content_margin_top = 4.0
	tag_sb.content_margin_bottom = 4.0
	_talk_tag.add_theme_stylebox_override("panel", tag_sb)
	_root_ctrl.add_child(_talk_tag)

	var tag_hb := HBoxContainer.new()
	tag_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	tag_hb.add_theme_constant_override("separation", 5)
	_talk_tag.add_child(tag_hb)
	tag_hb.add_child(BubbleIcon.new())

	_talk_tag_lbl = Label.new()
	_talk_tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_talk_tag_lbl.add_theme_font_size_override("font_size", 12)
	_talk_tag_lbl.add_theme_color_override("font_color", Color("#f2e6c4"))
	tag_hb.add_child(_talk_tag_lbl)

	# 2. Live 3D Head-and-Shoulders Portrait SubViewport (`272x272` -> `136x136`, `fov = 28°`)
	_portrait_vp = SubViewport.new()
	_portrait_vp.name = "TalkFaceViewport"
	_portrait_vp.size = Vector2i(272, 272)
	_portrait_vp.own_world_3d = false
	_portrait_vp.msaa_3d = Viewport.MSAA_2X
	_portrait_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_portrait_vp)

	_talk_cam = Camera3D.new()
	_talk_cam.name = "TalkPortraitCam"
	_talk_cam.fov = 28.0
	_talk_cam.near = 0.08
	_talk_cam.far = 28.0
	_talk_cam.current = true
	_portrait_vp.add_child(_talk_cam)

	_portrait_light = OmniLight3D.new()
	_portrait_light.name = "TalkPortraitFillLight"
	_portrait_light.visible = false
	_portrait_light.light_color = Color(1.0, 0.88, 0.70)
	_portrait_light.light_energy = 0.82
	_portrait_light.omni_range = 2.8
	_portrait_light.omni_attenuation = 1.35
	_portrait_light.shadow_enabled = false
	if crowd != null:
		crowd.add_child(_portrait_light)

	# 3. Bottom-centered `#talkBox` (`89-talk.js` lines 34-48)
	_talk_box = PanelContainer.new()
	_talk_box.name = "TalkBox"
	_talk_box.visible = false
	_talk_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_talk_box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_talk_box.anchor_left = 0.5
	_talk_box.anchor_right = 0.5
	_talk_box.anchor_top = 1.0
	_talk_box.anchor_bottom = 1.0
	_talk_box.offset_left = -360.0
	_talk_box.offset_right = 360.0
	_talk_box.offset_top = -188.0
	_talk_box.offset_bottom = -22.0
	_talk_box.custom_minimum_size = Vector2(720.0, 166.0)

	var box_sb := StyleBoxFlat.new()
	box_sb.bg_color = Color(20.0 / 255.0, 17.0 / 255.0, 22.0 / 255.0, 0.95)
	box_sb.border_color = Color(216.0 / 255.0, 200.0 / 255.0, 154.0 / 255.0, 0.62)
	box_sb.set_border_width_all(1)
	box_sb.set_corner_radius_all(6)
	box_sb.content_margin_left = 14.0
	box_sb.content_margin_right = 18.0
	box_sb.content_margin_top = 14.0
	box_sb.content_margin_bottom = 12.0
	box_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.58)
	box_sb.shadow_size = 14
	_talk_box.add_theme_stylebox_override("panel", box_sb)
	_talk_box.gui_input.connect(_on_box_gui_input)
	_root_ctrl.add_child(_talk_box)

	var box_hb := HBoxContainer.new()
	box_hb.mouse_filter = Control.MOUSE_FILTER_PASS
	box_hb.add_theme_constant_override("separation", 16)
	_talk_box.add_child(box_hb)

	var face_frame := PanelContainer.new()
	face_frame.name = "TalkFaceFrame"
	face_frame.mouse_filter = Control.MOUSE_FILTER_PASS
	face_frame.custom_minimum_size = Vector2(138.0, 138.0)
	face_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var face_sb := StyleBoxFlat.new()
	face_sb.bg_color = Color("#2a2018")
	face_sb.border_color = Color(216.0 / 255.0, 200.0 / 255.0, 154.0 / 255.0, 0.72)
	face_sb.set_border_width_all(1)
	face_sb.set_corner_radius_all(4)
	face_sb.content_margin_left = 1.0
	face_sb.content_margin_right = 1.0
	face_sb.content_margin_top = 1.0
	face_sb.content_margin_bottom = 1.0
	face_frame.add_theme_stylebox_override("panel", face_sb)
	box_hb.add_child(face_frame)

	_face_tex = TextureRect.new()
	_face_tex.name = "TalkFace"
	_face_tex.mouse_filter = Control.MOUSE_FILTER_PASS
	_face_tex.custom_minimum_size = Vector2(136.0, 136.0)
	_face_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_face_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_face_tex.texture = _portrait_vp.get_texture()
	face_frame.add_child(_face_tex)

	var right_vb := VBoxContainer.new()
	right_vb.mouse_filter = Control.MOUSE_FILTER_PASS
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vb.add_theme_constant_override("separation", 8)
	box_hb.add_child(right_vb)

	var who_hb := HBoxContainer.new()
	who_hb.name = "TalkHeaderRow"
	who_hb.mouse_filter = Control.MOUSE_FILTER_PASS
	who_hb.clip_contents = true
	who_hb.add_theme_constant_override("separation", 8)
	right_vb.add_child(who_hb)

	_who_lbl = Label.new()
	_who_lbl.name = "TalkWho"
	_who_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	_who_lbl.add_theme_font_size_override("font_size", 13)
	_who_lbl.add_theme_color_override("font_color", Color("#f2e2b6"))
	who_hb.add_child(_who_lbl)

	_role_badge = PanelContainer.new()
	_role_badge.name = "TalkRoleBadge"
	_role_badge.mouse_filter = Control.MOUSE_FILTER_PASS
	_role_badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_role_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var role_sb := StyleBoxFlat.new()
	role_sb.bg_color = Color(0.17, 0.13, 0.08, 0.92)
	role_sb.border_color = Color(0.68, 0.53, 0.26, 0.82)
	role_sb.set_border_width_all(1)
	role_sb.set_corner_radius_all(4)
	role_sb.content_margin_left = 7.0
	role_sb.content_margin_right = 7.0
	role_sb.content_margin_top = 1.0
	role_sb.content_margin_bottom = 1.0
	_role_badge.add_theme_stylebox_override("panel", role_sb)
	who_hb.add_child(_role_badge)

	_role_lbl = Label.new()
	_role_lbl.name = "TalkRole"
	_role_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	_role_lbl.add_theme_font_size_override("font_size", 11)
	_role_lbl.add_theme_color_override("font_color", Color("#e6c878"))
	_role_badge.add_child(_role_lbl)

	_say_lbl = Label.new()
	_say_lbl.name = "TalkSay"
	_say_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	_say_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_say_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_say_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_say_lbl.add_theme_font_size_override("font_size", 16)
	_say_lbl.add_theme_color_override("font_color", Color("#efe7d6"))
	right_vb.add_child(_say_lbl)

	var footer_hb := HBoxContainer.new()
	footer_hb.mouse_filter = Control.MOUSE_FILTER_PASS
	footer_hb.add_theme_constant_override("separation", 12)
	right_vb.add_child(footer_hb)

	_spar_btn = Button.new()
	_spar_btn.name = "TalkSparBtn"
	_spar_btn.visible = false
	_spar_btn.text = "[K] Spar in Kenshi+ Ring (Monk vs Monk)"
	_spar_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_spar_btn.add_theme_font_size_override("font_size", 12)
	_spar_btn.add_theme_color_override("font_color", Color("#ffe08a"))
	_spar_btn.add_theme_color_override("font_hover_color", Color("#fff6d6"))
	var spar_sb := StyleBoxFlat.new()
	spar_sb.bg_color = Color(0.24, 0.14, 0.08, 0.94)
	spar_sb.border_color = Color(0.94, 0.74, 0.34, 0.92)
	spar_sb.set_border_width_all(1)
	spar_sb.set_corner_radius_all(5)
	spar_sb.content_margin_left = 10.0
	spar_sb.content_margin_right = 10.0
	spar_sb.content_margin_top = 3.0
	spar_sb.content_margin_bottom = 3.0
	var spar_hover_sb := spar_sb.duplicate() as StyleBoxFlat
	spar_hover_sb.bg_color = Color(0.34, 0.20, 0.10, 0.98)
	_spar_btn.add_theme_stylebox_override("normal", spar_sb)
	_spar_btn.add_theme_stylebox_override("hover", spar_hover_sb)
	_spar_btn.add_theme_stylebox_override("pressed", spar_hover_sb)
	_spar_btn.pressed.connect(_launch_combat_invite)
	footer_hb.add_child(_spar_btn)

	_chai_btn = _make_action_btn("TalkChaiBtn", "☕ Share Chai", _on_share_chai_pressed, spar_sb, spar_hover_sb)
	footer_hb.add_child(_chai_btn)
	_vouch_btn = _make_action_btn("TalkVouchBtn", "🤝 Vouch", _on_vouch_pressed, spar_sb, spar_hover_sb)
	footer_hb.add_child(_vouch_btn)
	_gossip_btn = _make_action_btn("TalkGossipBtn", "💬 Family & Gossip", _on_gossip_pressed, spar_sb, spar_hover_sb)
	footer_hb.add_child(_gossip_btn)
	for hb_i: int in range(3):
		var hb: Button = _make_action_btn("TalkHostBtn%d" % hb_i, "", _on_host_action_pressed.bind(hb_i), spar_sb, spar_hover_sb)
		footer_hb.add_child(hb)
		_host_btns.append(hb)

	_more_lbl = Label.new()
	_more_lbl.name = "TalkMore"
	_more_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	_more_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_more_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_more_lbl.add_theme_font_size_override("font_size", 11)
	_more_lbl.add_theme_color_override("font_color", Color("#a89e8c"))
	footer_hb.add_child(_more_lbl)


func _on_box_gui_input(ev: InputEvent) -> void:
	if not is_open():
		return
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
			advance_or_close()
			get_viewport().set_input_as_handled()


func _input(ev: InputEvent) -> void:
	if not is_open():
		return
	if ev is InputEventKey:
		var ke := ev as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_SPACE or ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER or ke.keycode == KEY_E:
				advance_or_close()
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_K and String(_open_npc.get("combat_preset", "")) != "":
				_launch_combat_invite()
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_ESCAPE:
				close_talk()
				get_viewport().set_input_as_handled()


func is_open() -> bool:
	return not _open_npc.is_empty()


func get_npc_by_id(npc_id: String) -> Dictionary:
	var arr: Array = _all_npcs()
	for e_raw in arr:
		if e_raw is Dictionary:
			var e := e_raw as Dictionary
			if String(e.get("id", "")) == npc_id:
				return e
	return {}


## the crowd's entries and the host's extra ones
func _all_npcs() -> Array:
	var arr: Array = []
	if crowd != null and ("npcs" in crowd):
		arr = crowd.get("npcs")
	if extra_npcs.is_empty():
		return arr
	var out := arr.duplicate()
	out.append_array(extra_npcs)
	return out


func find_nearest_talkable(viewer_world_pos: Vector3, max_dist: float = 3.5, cam_fwd: Vector3 = Vector3.ZERO, min_dot: float = -2.0) -> Dictionary:
	if (crowd == null or not ("npcs" in crowd)) and extra_npcs.is_empty():
		return {}
	var use_cone := cam_fwd.length_squared() > 0.01 and min_dot > -1.5
	var fwd_xz := Vector2(cam_fwd.x, cam_fwd.z).normalized() if use_cone and Vector2(cam_fwd.x, cam_fwd.z).length_squared() > 1e-4 else Vector2.ZERO
	var best: Dictionary = {}
	var best_score: float = max_dist
	var arr: Array = _all_npcs()
	for e_raw in arr:
		if not (e_raw is Dictionary):
			continue
		var e := e_raw as Dictionary
		var lines: Array = e.get("talk_lines", [])
		if lines.is_empty():
			continue
		var actor := e.get("actor") as Node3D
		if actor == null or not is_instance_valid(actor) or not actor.visible:
			continue
		var ap := actor.global_position
		if absf(ap.y - viewer_world_pos.y) > 3.0:
			continue
		var to_xz := Vector2(ap.x - viewer_world_pos.x, ap.z - viewer_world_pos.z)
		var d := to_xz.length()
		if d >= max_dist:
			continue
		var dot_f := 1.0
		if use_cone and d > 0.45 and fwd_xz != Vector2.ZERO:
			dot_f = (to_xz / d).dot(fwd_xz)
			if dot_f < min_dot:
				continue
		var eff_score := d - (0.25 if bool(e.get("priority", false)) else 0.0) - (0.75 * maxf(0.0, dot_f) if use_cone else 0.0)
		if eff_score < best_score:
			best_score = eff_score
			best = e
	return best


func talk_to_nearest(viewer_world_pos: Vector3, max_dist: float = 3.5, cam_fwd: Vector3 = Vector3.ZERO, min_dot: float = -2.0) -> bool:
	var near := find_nearest_talkable(viewer_world_pos, max_dist, cam_fwd, min_dot)
	if near.is_empty():
		return false
	return _begin_talk(near, viewer_world_pos)


func talk_to_id(npc_id: String, viewer_world_pos: Vector3, snap_turn: bool = false) -> bool:
	var e := get_npc_by_id(npc_id)
	if e.is_empty():
		return false
	if crowd != null and crowd.has_method("refresh_npc_talk_lines"):
		crowd.call("refresh_npc_talk_lines", e)
	var lines: Array = e.get("talk_lines", [])
	if lines.is_empty():
		return false
	return _begin_talk(e, viewer_world_pos, snap_turn)


func _begin_talk(e: Dictionary, viewer_world_pos: Vector3, snap_turn: bool = false) -> bool:
	if crowd != null and crowd.has_method("refresh_npc_talk_lines"):
		crowd.call("refresh_npc_talk_lines", e)
	var lines: Array = e.get("talk_lines", [])
	if lines.is_empty():
		return false
	# what the host adds (its town's temper and news), on a copy: the crowd's own line sets are shared
	if sim_layer != null and sim_layer.has_method("talk_extra_lines") and sim_layer.has_method("talk_index_for"):
		var extra: Variant = sim_layer.call("talk_extra_lines", int(sim_layer.call("talk_index_for", String(e.get("id", "")))))
		if extra is Array and not (extra as Array).is_empty():
			lines = lines.duplicate()
			lines.append_array(extra as Array)
			e["talk_lines"] = lines
	if is_open() and String(_open_npc.get("id", "")) != String(e.get("id", "")):
		_stop_npc_speech(_open_npc)
		_open_npc["talking"] = false
		_open_npc["talk_timed"] = false
		_open_npc["talk_step_idx"] = 0

	_open_npc = e
	_step_idx = 0
	e["talking"] = true
	e["talk_timed"] = true
	e["talk_step_idx"] = 0
	e["moving"] = false
	_speak_player_line("Greetings.")
	var actor := e.get("actor") as Node3D
	if actor != null and is_instance_valid(actor):
		var dx := viewer_world_pos.x - actor.global_position.x
		var dz := viewer_world_pos.z - actor.global_position.z
		if dx * dx + dz * dz > 0.01:
			e["talk_face_yaw"] = atan2(dx, dz)
		else:
			e["talk_face_yaw"] = float(e.get("yaw", 0.0))
		if snap_turn:
			e["yaw"] = float(e["talk_face_yaw"])
			actor.rotation.y = float(e["yaw"])

	if _portrait_vp != null and get_viewport() != null:
		_portrait_vp.world_3d = get_viewport().world_3d
		_portrait_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if _portrait_light != null:
		if _portrait_light.get_parent() == null and crowd != null:
			crowd.add_child(_portrait_light)
		_portrait_light.visible = true

	_show_current_step()
	_talk_box.visible = true
	_talk_tag.visible = false
	_update_portrait_camera()
	return true


func advance_or_close() -> void:
	if not is_open():
		return
	var lines: Array = _open_npc.get("talk_lines", [])
	_step_idx += 1
	if _step_idx >= lines.size():
		close_talk()
		return
	_open_npc["talk_step_idx"] = _step_idx
	_show_current_step()


func _launch_combat_invite() -> void:
	if not is_open():
		return
	var preset_id := String(_open_npc.get("combat_preset", ""))
	if preset_id == "":
		return
	var tree := get_tree()
	close_talk()
	if tree != null:
		KratorGalleryNav.open_entry(tree, {
			"id": "lab:characters",
			"name": "Kenshi+ Tactical Combat — Monk vs Monk",
			"scene": "res://character_lab.tscn",
			"preset": preset_id,
		})


func close_talk() -> void:
	var was := _open_npc
	var heard := not was.is_empty() and _step_idx >= (was.get("talk_lines", []) as Array).size() - 1
	if not _open_npc.is_empty():
		_stop_npc_speech(_open_npc)
		_open_npc["talking"] = false
		_open_npc["talk_timed"] = false
		_open_npc["talk_step_idx"] = 0
		var scheds: Dictionary = _open_npc.get("schedules", {})
		var act_s := String(_open_npc.get("active_sched", "day"))
		var rt: Array = scheds.get(act_s, [])
		if rt.size() > 1:
			_open_npc["dwell"] = 0.25
		_open_npc = {}
	_step_idx = -1
	if _talk_box != null:
		_talk_box.visible = false
	if _spar_btn != null:
		_spar_btn.visible = false
	for abtn: Button in [_chai_btn, _vouch_btn, _gossip_btn]:
		if abtn != null:
			abtn.visible = false
	for hbtn: Variant in _host_btns:
		(hbtn as Button).visible = false
	if _portrait_vp != null:
		_portrait_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if _portrait_light != null:
		_portrait_light.visible = false
	if _walker_hidden_for_portrait and walker_hide_node != null and is_instance_valid(walker_hide_node):
		walker_hide_node.visible = _saved_walker_vis
	_walker_hidden_for_portrait = false
	if not was.is_empty():
		closed.emit(was, heard)


static func _speak_npc_line(e: Dictionary, line: String) -> void:
	var fig_v: Variant = e.get("fig", null)
	if fig_v is Node and is_instance_valid(fig_v) and (fig_v as Node).has_method("say"):
		(fig_v as Node).set("talking", false)
		(fig_v as Node).call("say", line)


static func _stop_npc_speech(e: Dictionary) -> void:
	var fig_v: Variant = e.get("fig", null)
	if fig_v is Node and is_instance_valid(fig_v):
		if (fig_v as Node).has_method("stop_say"):
			(fig_v as Node).call("stop_say")
		if "talking" in (fig_v as Node):
			(fig_v as Node).set("talking", false)


func _resolve_player_speaker() -> Node:
	if player_speaker != null and is_instance_valid(player_speaker):
		return player_speaker
	if walker_hide_node != null and is_instance_valid(walker_hide_node):
		if walker_hide_node.has_method("say"):
			return walker_hide_node
		var f_v: Variant = walker_hide_node.get("fig")
		if f_v is Node and is_instance_valid(f_v) and (f_v as Node).has_method("say"):
			return f_v as Node
		for ch in walker_hide_node.get_children():
			if ch is KCharFigure:
				return ch
	return null


func _speak_player_line(line: String) -> void:
	var sp := _resolve_player_speaker()
	if sp != null and sp.has_method("say"):
		sp.call("say", line)


static func _resolve_speaker_name_and_role(e: Dictionary) -> Array[String]:
	var who_name := String(e.get("talk_name", e.get("label", "Traveler"))).strip_edges()
	var role_str := String(e.get("talk_role", e.get("role", ""))).strip_edges()
	for sep: String in [" · ", " — ", " - "]:
		if who_name.contains(sep):
			var idx_s := who_name.find(sep)
			var left_s := who_name.substr(0, idx_s).strip_edges()
			var right_s := who_name.substr(idx_s + sep.length()).strip_edges()
			if role_str == "" or role_str == who_name:
				role_str = right_s
			who_name = left_s
			break
	if role_str == "":
		role_str = String(e.get("label", "")).strip_edges()
	for sep2: String in [" · ", " — ", " - "]:
		if role_str.begins_with(who_name + sep2):
			role_str = role_str.substr((who_name + sep2).length()).strip_edges()
	if role_str.to_lower() == who_name.to_lower():
		role_str = String(e.get("tier_label", "")).strip_edges()
		if role_str.to_lower() == who_name.to_lower():
			role_str = ""
	return [who_name, role_str]


func _show_current_step() -> void:
	var lines: Array = _open_npc.get("talk_lines", [])
	if _step_idx < 0 or _step_idx >= lines.size():
		return
	var nr := _resolve_speaker_name_and_role(_open_npc)
	var who_name := nr[0]
	var role_title := nr[1]
	var sched_badge := ""
	if not bool(_open_npc.get("priority", false)):
		var act_s := String(_open_npc.get("active_sched", ""))
		if act_s == "night":
			sched_badge = " · Night Watch"
		elif act_s == "midday":
			sched_badge = " · Midday Bell"
	_who_lbl.text = who_name.to_upper()
	if _role_lbl != null and _role_badge != null:
		var full_role := (role_title + sched_badge).strip_edges()
		if full_role.begins_with("· "):
			full_role = full_role.substr(2).strip_edges()
		_role_lbl.text = full_role
		_role_badge.visible = full_role != ""
	var step_line := String(lines[_step_idx])
	_say_lbl.text = step_line
	_speak_npc_line(_open_npc, step_line)
	if _spar_btn != null:
		var c_preset := String(_open_npc.get("combat_preset", ""))
		_spar_btn.visible = c_preset != ""
	var cit_idx_open: int = _resolve_open_citizen_idx()
	var has_sim_social: bool = (cit_idx_open >= 0 and sim_layer != null and sim_layer.has_method("player_share_chai_with_citizen"))
	for abtn2: Button in [_chai_btn, _vouch_btn, _gossip_btn]:
		if abtn2 != null:
			abtn2.visible = has_sim_social
	_refresh_host_actions()
	var is_last := (_step_idx >= lines.size() - 1)
	if is_last:
		_more_lbl.text = "click / E / Space to close ▸"
		_more_lbl.add_theme_color_override("font_color", Color("#a89e8c"))
	else:
		_more_lbl.text = "click / E / Space to continue (%d/%d) ▸" % [_step_idx + 1, lines.size()]
		_more_lbl.add_theme_color_override("font_color", Color("#d8c89a"))


static func _npc_head_world_pos(e: Dictionary) -> Vector3:
	var actor := e.get("actor") as Node3D
	if actor == null or not is_instance_valid(actor):
		return Vector3.ZERO
	var fig: Object = e.get("fig", null)
	if fig != null and "skeleton" in fig and "_head" in fig:
		var skel := fig.get("skeleton") as Skeleton3D
		var hb := int(fig.get("_head"))
		if skel != null and is_instance_valid(skel) and hb >= 0 and hb < skel.get_bone_count():
			var lift := float(fig.get("portrait_head_lift")) if "portrait_head_lift" in fig else 0.0
			return (skel.global_transform * skel.get_bone_global_pose(hb).origin) + Vector3(0.0, lift, 0.0)
	return actor.global_position + Vector3(0.0, 1.62, 0.0)


func _update_portrait_camera() -> void:
	if not is_open() or _talk_cam == null:
		return
	var actor := _open_npc.get("actor") as Node3D
	if actor == null or not is_instance_valid(actor):
		close_talk()
		return
	if main_cam != null and main_cam.attributes != null and _talk_cam.attributes != main_cam.attributes:
		_talk_cam.attributes = main_cam.attributes

	var head := _npc_head_world_pos(_open_npc)
	var yaw_v := actor.global_rotation.y
	var fx := sin(yaw_v)
	var fz := cos(yaw_v)
	var cam_p := Vector3(head.x + fx * 1.38 + fz * 0.14, head.y + 0.10, head.z + fz * 1.38 - fx * 0.14)
	_talk_cam.global_position = cam_p
	_talk_cam.look_at(Vector3(head.x, head.y - 0.04, head.z), Vector3.UP)

	if _portrait_light != null and is_instance_valid(_portrait_light):
		_portrait_light.global_position = cam_p + Vector3(0.0, 0.28, 0.0)

	# Just like `89-talk.js` line 218: hide the player capsule if standing right between portrait cam and speaker
	if walker_hide_node != null and is_instance_valid(walker_hide_node):
		var d_xz := Vector2(walker_hide_node.global_position.x - cam_p.x, walker_hide_node.global_position.z - cam_p.z).length()
		if d_xz < 0.95:
			if not _walker_hidden_for_portrait:
				_saved_walker_vis = walker_hide_node.visible
				_walker_hidden_for_portrait = true
			walker_hide_node.visible = false
		elif _walker_hidden_for_portrait:
			walker_hide_node.visible = _saved_walker_vis
			_walker_hidden_for_portrait = false


func _pick_hovered_talk_npc() -> Dictionary:
	if main_cam == null or not main_cam.is_inside_tree() or get_viewport() == null:
		return {}
	var w3d := main_cam.get_world_3d()
	if w3d == null:
		return {}
	var mpos := get_viewport().get_mouse_position()
	var ro := main_cam.project_ray_origin(mpos)
	var rd := main_cam.project_ray_normal(mpos)
	var q := PhysicsRayQueryParameters3D.create(ro, ro + rd * 42.0)
	var hit := w3d.direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return {}
	var col: Object = hit.get("collider", null)
	if col is Node and (col as Node).has_meta("krator_talk_npc"):
		return get_npc_by_id(String((col as Node).get_meta("krator_talk_npc")))
	return {}


func _process(dt: float) -> void:
	if is_open():
		_talk_tag.visible = false
		var actor_o := _open_npc.get("actor") as Node3D
		if actor_o != null and is_instance_valid(actor_o) and main_cam != null and main_cam.is_inside_tree():
			var ref_p := walker_hide_node.global_position if (walker_hide_node != null and is_instance_valid(walker_hide_node)) else main_cam.global_position
			var dx_o := ref_p.x - actor_o.global_position.x
			var dz_o := ref_p.z - actor_o.global_position.z
			var dist_sq := dx_o * dx_o + dz_o * dz_o
			if dist_sq > 81.0:
				close_talk()
				return
			if dist_sq > 0.04:
				_open_npc["talk_face_yaw"] = atan2(dx_o, dz_o)
		_update_portrait_camera()
		return

	if suppressed or main_cam == null or not main_cam.is_inside_tree() or crowd == null:
		if _talk_tag != null:
			_talk_tag.visible = false
		return

	# Show `.ktag.talk` overhead pill on hovered NPC (up to 42 m, raycast throttled to 12 Hz) or closest nearby talkable NPC (within 22 m)
	_hover_acc += dt
	if _hover_acc >= 0.085:
		_hover_acc = 0.0
		_cached_hover_npc = _pick_hovered_talk_npc()
	var target_e := _cached_hover_npc
	if target_e.is_empty():
		var ref_tag_p := walker_hide_node.global_position if (walker_hide_node != null and is_instance_valid(walker_hide_node)) else main_cam.global_position
		target_e = find_nearest_talkable(ref_tag_p, 22.0)
	if target_e.is_empty():
		_talk_tag.visible = false
		return

	var hp := _npc_head_world_pos(target_e) + Vector3(0.0, 0.42, 0.0)
	if main_cam.is_position_behind(hp):
		_talk_tag.visible = false
		return
	var sp := main_cam.unproject_position(hp)
	var vp_sz := get_viewport().get_visible_rect().size
	if sp.x < -80.0 or sp.x > vp_sz.x + 80.0 or sp.y < -40.0 or sp.y > vp_sz.y + 40.0:
		_talk_tag.visible = false
		return

	_talk_tag_lbl.text = String(target_e.get("talk_name", target_e.get("label", "Talk")))
	_talk_tag.visible = true
	var tsz := _talk_tag.get_combined_minimum_size()
	_talk_tag.position = Vector2(sp.x - tsz.x * 0.5, sp.y - tsz.y)


static func _make_action_btn(nm: String, txt: String, cb: Callable, sb_norm: StyleBoxFlat, sb_hov: StyleBoxFlat) -> Button:
	var b := Button.new()
	b.name = nm
	b.visible = false
	b.focus_mode = Control.FOCUS_NONE
	b.text = txt
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_color_override("font_color", Color("#ffe08a"))
	b.add_theme_color_override("font_hover_color", Color("#fff6d6"))
	b.add_theme_stylebox_override("normal", sb_norm)
	b.add_theme_stylebox_override("hover", sb_hov)
	b.add_theme_stylebox_override("pressed", sb_hov)
	b.pressed.connect(cb)
	return b


func _resolve_open_citizen_idx() -> int:
	if _open_npc.is_empty():
		return -1
	if _open_npc.has("sim_citizen_idx"):
		return int(_open_npc["sim_citizen_idx"])
	var act_n := _open_npc.get("actor") as Node
	if act_n != null and is_instance_valid(act_n) and act_n.has_meta("krator_piece_record"):
		var rec_d: Dictionary = act_n.get_meta("krator_piece_record") as Dictionary
		if rec_d.has("sim_citizen_idx"):
			return int(rec_d["sim_citizen_idx"])
	# a host whose people are not sim citizens gives its own index for the npc (KValleyTemper)
	if sim_layer != null and sim_layer.has_method("talk_index_for"):
		return int(sim_layer.call("talk_index_for", String(_open_npc.get("id", ""))))
	return -1


# what a host's action answered, as the line to show: the hosts answer with a line, or with {line}
static func _reply_line(rep: Variant) -> String:
	if rep is Dictionary:
		return str((rep as Dictionary).get("line", ""))
	return str(rep) if rep is String else ""


func _on_share_chai_pressed() -> void:
	_speak_player_line("Share a cup of warm chai with me, friend.")
	var ci := _resolve_open_citizen_idx()
	if ci >= 0 and sim_layer != null and sim_layer.has_method("player_share_chai_with_citizen"):
		var line := _reply_line(sim_layer.call("player_share_chai_with_citizen", ci))
		if _say_lbl != null and line != "":
			_say_lbl.text = line
			_speak_npc_line(_open_npc, line)


func _on_vouch_pressed() -> void:
	_speak_player_line("Let me give my word and vouch for your good standing.")
	var ci := _resolve_open_citizen_idx()
	if ci >= 0 and sim_layer != null and sim_layer.has_method("vouch_with_citizen"):
		var line := _reply_line(sim_layer.call("vouch_with_citizen", ci))
		if _say_lbl != null and line != "":
			_say_lbl.text = line
			_speak_npc_line(_open_npc, line)


# the host sim's own actions with this citizen, as buttons (up to three); none when the host has no get_talk_actions
func _refresh_host_actions() -> void:
	var ci := _resolve_open_citizen_idx()
	var acts: Array = []
	if ci >= 0 and sim_layer != null and sim_layer.has_method("get_talk_actions"):
		var got: Variant = sim_layer.call("get_talk_actions", ci)
		if got is Array:
			acts = got
	for i: int in range(_host_btns.size()):
		var b := _host_btns[i] as Button
		if i < acts.size() and acts[i] is Dictionary:
			var a: Dictionary = acts[i]
			b.text = str(a.get("label", ""))
			b.tooltip_text = str(a.get("tip", ""))
			b.set_meta("talk_action_id", str(a.get("id", "")))
			b.visible = b.text != ""
		else:
			b.visible = false


func _on_host_action_pressed(slot: int) -> void:
	var ci := _resolve_open_citizen_idx()
	if ci < 0 or sim_layer == null or not sim_layer.has_method("do_talk_action") or slot < 0 or slot >= _host_btns.size():
		return
	var btn := _host_btns[slot] as Button
	if btn != null and btn.text != "":
		_speak_player_line(btn.text)
	var line := _reply_line(sim_layer.call("do_talk_action", ci, str(btn.get_meta("talk_action_id", ""))))
	if _say_lbl != null and line != "":
		_say_lbl.text = line
		_speak_npc_line(_open_npc, line)
	_refresh_host_actions()


func _on_gossip_pressed() -> void:
	_speak_player_line("Tell me of your household and the latest word in town.")
	var ci := _resolve_open_citizen_idx()
	if ci >= 0 and sim_layer != null and sim_layer.has_method("build_citizen_family_gossip_lines"):
		var glines: Array = sim_layer.call("build_citizen_family_gossip_lines", ci) as Array
		if not glines.is_empty():
			_open_npc["talk_lines"] = glines
			_step_idx = 0
			_show_current_step()
