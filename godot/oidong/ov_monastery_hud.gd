extends CanvasLayer
## Longsong Monastery Operations, Economy & Festival HUD + Landmark Fast-Travel
## Toggle with [M] in interactive play (hidden automatically when --hide-ui is active).
## Displays live telemetry from ov_monastery_vault, ov_monastery_econ, ov_monastery_affairs,
## ov_monastery_ops, and ov_monastery_cham, plus one-click fast-travel and sim controls.

const LANDMARKS := {
	"great_gate": {"label": "Great Gate", "page": Vector3(0.0, -7.2, -172.0), "yaw": 180.0},
	"debate_court": {"label": "Debate Court (Cham)", "page": Vector3(-12.0, 40.4, 42.0), "yaw": 225.0},
	"radio_room": {"label": "Radio Room (rw.k2.map-room)", "page": Vector3(68.0, 49.0, 121.0), "yaw": 215.0},
	"vault": {"label": "Procrastinator Vault", "page": Vector3(0.0, -61.5, 106.0), "yaw": 180.0},
	"shingkha_lodge": {"label": "Shingkha Geomancers' Lodge", "world_xz": Vector2(96.0, 886.0), "yaw": 180.0},
}

var host_scene: Node = null
var panel: PanelContainer = null
var _body_label: RichTextLabel = null
var _prompt_label: Label = null
var _toast_label: Label = null
var _toast_timer := 0.0
var _accum := 0.0
var chrome_enabled := true
var panel_open := false


func setup(scene: Node, show_chrome: bool = true) -> void:
	host_scene = scene
	chrome_enabled = show_chrome
	layer = 12
	_build_ui()
	visible = chrome_enabled


func _build_ui() -> void:
	# Right-hand Order Operations & Chronicle drawer (toggled with [M])
	panel = PanelContainer.new()
	panel.name = "MonasteryDrawer"
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.anchor_top = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = -380.0
	panel.offset_right = -14.0
	panel.offset_top = 188.0
	panel.offset_bottom = 696.0
	panel.visible = panel_open

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.07, 0.06, 0.88)
	style.border_color = Color(0.76, 0.52, 0.16, 0.90)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "LONGSONG MONASTERY — ORDER OPS [O]"
	title.add_theme_color_override("font_color", Color(0.95, 0.76, 0.30))
	vbox.add_child(title)

	_body_label = RichTextLabel.new()
	_body_label.bbcode_enabled = true
	_body_label.custom_minimum_size = Vector2(350.0, 320.0)
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_label.scroll_active = true
	vbox.add_child(_body_label)

	# Quick sim controls
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 4)
	vbox.add_child(act_row)
	_add_btn(act_row, "Vault Seal", Callable(self, "_on_toggle_procrastinator"))
	_add_btn(act_row, "Cham Dance", Callable(self, "_on_toggle_cham"))
	_add_btn(act_row, "Poll Radio", Callable(self, "_on_poll_radio"))

	# Fast-travel landmarks
	var ft_lbl := Label.new()
	ft_lbl.text = "Fast-Travel Landmarks:"
	ft_lbl.add_theme_color_override("font_color", Color(0.85, 0.78, 0.65))
	vbox.add_child(ft_lbl)

	var ft_grid := GridContainer.new()
	ft_grid.columns = 2
	ft_grid.add_theme_constant_override("h_separation", 4)
	ft_grid.add_theme_constant_override("v_separation", 4)
	vbox.add_child(ft_grid)
	for key: String in LANDMARKS.keys():
		var lm: Dictionary = LANDMARKS[key]
		_add_btn(ft_grid, str(lm["label"]), Callable(self, "teleport_to_landmark").bind(key))

	# Bottom-center proximity interaction prompt ([E] ...)
	_prompt_label = Label.new()
	_prompt_label.name = "InteractPrompt"
	_prompt_label.anchor_left = 0.5
	_prompt_label.anchor_right = 0.5
	_prompt_label.anchor_top = 1.0
	_prompt_label.anchor_bottom = 1.0
	_prompt_label.offset_left = -240.0
	_prompt_label.offset_right = 240.0
	_prompt_label.offset_top = -72.0
	_prompt_label.offset_bottom = -44.0
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_color_override("font_color", Color(0.98, 0.88, 0.55))
	_prompt_label.visible = false
	add_child(_prompt_label)

	# Upper-center toast notification for interactions
	_toast_label = Label.new()
	_toast_label.name = "InteractToast"
	_toast_label.anchor_left = 0.5
	_toast_label.anchor_right = 0.5
	_toast_label.anchor_top = 0.0
	_toast_label.anchor_bottom = 0.0
	_toast_label.offset_left = -320.0
	_toast_label.offset_right = 320.0
	_toast_label.offset_top = 64.0
	_toast_label.offset_bottom = 108.0
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78))
	_toast_label.visible = false
	add_child(_toast_label)


func _add_btn(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func set_chrome(show_chrome: bool) -> void:
	chrome_enabled = show_chrome
	visible = chrome_enabled


func toggle_panel() -> void:
	panel_open = not panel_open
	if panel != null:
		panel.visible = panel_open
	if panel_open:
		_refresh_text()


func set_prompt(text: String) -> void:
	if _prompt_label == null:
		return
	_prompt_label.text = text
	_prompt_label.visible = chrome_enabled and text != ""


func show_toast(text: String, duration: float = 5.5) -> void:
	if _toast_label == null:
		return
	_toast_label.text = text
	_toast_label.visible = chrome_enabled and text != ""
	_toast_timer = duration


func step(dt: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= dt
		if _toast_timer <= 0.0 and _toast_label != null:
			_toast_label.visible = false
	_accum += dt
	if _accum >= 0.5:
		_accum = 0.0
		if panel_open and visible:
			_refresh_text()


func get_telemetry_snapshot() -> Dictionary:
	var out := {
		"vault_intact": true,
		"frozen_entities": 0,
		"treasury": 0.0,
		"ledger_res": 0.0,
		"caravans_active": 0,
		"mini_procrastinators": 0.0,
		"ops_seen": 0,
		"ops_said": 0,
		"ops_inferred": 0,
		"anomaly_level": 0.0,
		"cham_active": false,
		"cham_act": "",
		"pilgrims": 0,
		"landmarks": LANDMARKS.keys(),
	}
	if host_scene == null:
		return out
	var mo: Variant = host_scene.get("monastery")
	if mo != null and mo.get("vault") != null:
		var v: RefCounted = mo.get("vault")
		var vs: Dictionary = v.get("stats") if v.get("stats") is Dictionary else {}
		out["vault_intact"] = bool(v.get("procrastinator_intact"))
		out["frozen_entities"] = int(vs.get("extraplanar_frozen", 0))
	var econ: Variant = host_scene.get("monastery_econ")
	if econ != null:
		var es: Dictionary = econ.get("metrics") if econ.get("metrics") is Dictionary else {}
		var rep: Dictionary = econ.call("get_ledger_report") if econ.has_method("get_ledger_report") else {}
		out["treasury"] = float(rep.get("treasury", es.get("treasury_silver", 0.0)))
		out["ledger_res"] = float(rep.get("max_residual", 0.0))
		out["caravans_active"] = int(es.get("caravans_arrived", 0))
		out["mini_procrastinators"] = float(es.get("mini_procrastinators_crafted", 0.0))
	var ops: Variant = host_scene.get("monastery_ops")
	if ops != null:
		var os: Dictionary = ops.get("metrics") if ops.get("metrics") is Dictionary else {}
		out["ops_seen"] = int(os.get("evidence_seen", 0))
		out["ops_said"] = int(os.get("evidence_said", 0))
		out["ops_inferred"] = int(os.get("evidence_inferred", 0))
		out["anomaly_level"] = float(os.get("anomaly_level", 0.0))
	var aff: Variant = host_scene.get("monastery_affairs")
	if aff != null:
		var afs: Dictionary = aff.get("metrics") if aff.get("metrics") is Dictionary else {}
		out["pilgrims"] = int(afs.get("pilgrims_arrived", 0))
	var cham: Variant = host_scene.get("monastery_cham")
	if cham != null:
		var cs: Dictionary = cham.get("metrics") if cham.get("metrics") is Dictionary else {}
		out["cham_active"] = bool(cs.get("festival_active", false))
		out["cham_act"] = str(cs.get("current_act", ""))
		out["pilgrims"] = int(out["pilgrims"]) + int(cs.get("festival_pilgrims", 0))
	return out


func _refresh_text() -> void:
	if _body_label == null:
		return
	var t := get_telemetry_snapshot()
	var vault_str := "[color=#66ee88]INTACT (7 Frozen)[/color]" if bool(t["vault_intact"]) else "[color=#ff5544]BREACHED — HOSTILES LOOSE![/color]"
	var cham_str := "[color=#ffbb44]ACTIVE: %s[/color]" % str(t["cham_act"]) if bool(t["cham_active"]) else "Dormant (Day 180)"
	_body_label.text = (
		"[b]VAULT & OPERATIONS[/b]\n"
		+ "Procrastinator: %s\n" % vault_str
		+ "Anomaly Meter: %.2f | Intel: %d SEEN / %d SAID / %d INF\n\n" % [float(t["anomaly_level"]), int(t["ops_seen"]), int(t["ops_said"]), int(t["ops_inferred"])]
		+ "[b]CLOSED-LEDGER ECONOMY[/b]\n"
		+ "Treasury: %.1f T (Talents) | Residual: %.6f\n" % [float(t["treasury"]), float(t["ledger_res"])]
		+ "Caravans Active: %d | Mini-Procrastinators: %.2f\n\n" % [int(t["caravans_active"]), float(t["mini_procrastinators"])]
		+ "[b]PILGRIMAGE & CHAM FESTIVAL[/b]\n"
		+ "Xanadu Pilgrims: %d\n" % int(t["pilgrims"])
		+ "Cham Dance: %s\n\n" % cham_str
		+ "[color=#bbbbbb]Walk near Vault, Map Table, Radio, Pavilion, Debate Court, or Shingkha Lodge and press [E].[/color]"
	)


func landmark_world_pos(key: String) -> Vector3:
	if not LANDMARKS.has(key) or host_scene == null:
		return Vector3.ZERO
	var lm: Dictionary = LANDMARKS[key]
	if lm.has("page"):
		var mo: Variant = host_scene.get("monastery")
		if mo != null:
			return mo.call("to_world", lm["page"] as Vector3)
	if lm.has("world_xz"):
		var xz: Vector2 = lm["world_xz"]
		var h: float = float(host_scene.call("height_at", xz.x, xz.y))
		return Vector3(xz.x, h + 1.2, xz.y)
	return Vector3.ZERO


func teleport_to_landmark(key: String) -> Vector3:
	var wp := landmark_world_pos(key)
	if wp == Vector3.ZERO or host_scene == null:
		return wp
	var walker: Variant = host_scene.get("walker")
	if walker is Node3D:
		(walker as Node3D).global_position = wp + Vector3(0.0, 0.35, 0.0)
	var cam: Variant = host_scene.get("cam")
	if cam is Node3D and str(host_scene.get("mode")) == "fly":
		(cam as Node3D).global_position = wp + Vector3(0.0, 2.2, 0.0)
	var lm: Dictionary = LANDMARKS[key]
	show_toast("Arrived at %s" % str(lm["label"]), 3.5)
	return wp


func _on_toggle_procrastinator() -> void:
	if host_scene == null:
		return
	var mo: Variant = host_scene.get("monastery")
	if mo != null and mo.get("vault") != null:
		var v: RefCounted = mo.get("vault")
		var now_intact: bool = not bool(v.get("procrastinator_intact"))
		v.call("set_procrastinator_intact", now_intact)
		show_toast("Procrastinator RESTORED — Temporal Freeze re-engaged." if now_intact else "WARNING: Procrastinator BROKEN — Extraplanar entities unfrozen!", 5.0)
		_refresh_text()


func _on_toggle_cham() -> void:
	if host_scene == null:
		return
	var cham: Variant = host_scene.get("monastery_cham")
	if cham != null:
		var cs: Dictionary = cham.get("metrics") if cham.get("metrics") is Dictionary else {}
		var now_on: bool = not bool(cs.get("festival_active", false))
		cham.call("set_festival_active", now_on)
		show_toast("Annual Masked Cham Dance of the Cataclysm BEGUN!" if now_on else "Cham Dance festival concluded.", 4.5)
		_refresh_text()


func _on_poll_radio() -> void:
	if host_scene == null:
		return
	var ops: Variant = host_scene.get("monastery_ops")
	if ops != null:
		ops.call("step", 7200.0, 0, 12.0)
		show_toast("Radio Room polled global chapterhouse shortwave channels.", 4.0)
		_refresh_text()
