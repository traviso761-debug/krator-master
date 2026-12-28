# THE GRAPHICS SETTINGS MENU (docs/FEATURE-GAP-2026-12-21.md, "the player's side of the screen"): a panel built in code,
# for the seven things a player sets: the look tier, the anti-aliasing mode, dynamic resolution, SDFGI, eye adaptation,
# the render scale and vsync. It keeps them in user://graphics.cfg (KratorLook.load_settings / save_settings), which
# KratorLook.from_args reads between the tier and the command line's switches.
#   var m := KratorSettingsMenu.new(); canvas_layer.add_child(m)
#   m.bind(look, env, cam)          # the host's own spec, so Apply changes the running scene (KratorLook.apply_live)
#   m.open()
# Unbound, Apply saves and changes what it can reach: the viewport (its MSAA and scale kept as they are now) and the
# world's environment. The tier is read when a scene starts: changing it here takes effect at the next scene.
# A setting the command line set (KratorLook.flag_keys) is shown disabled: the switch wins.
# HUD text only: nothing here is drawn in the world.
class_name KratorSettingsMenu
extends PanelContainer

const KratorLookS := preload("res://krator/look.gd")
const KInputS := preload("res://krator/interact/kinput.gd")
const KCamFeelS := preload("res://krator/feel/kcam_feel.gd")
const KRumbleS := preload("res://krator/feel/krumble.gd")

signal applied(settings: Dictionary, spec: Dictionary)
signal closed()

const TIER_ITEMS := ["auto", "low", "high", "photo"]
const AA_ITEMS := ["auto", "msaa", "taa", "fsr2"]
const TRI_ITEMS := ["auto", "on", "off"]

var settings_path := KratorLookS.SETTINGS_PATH
var feel_path := KInputS.CFG       # where the feel sliders are saved (KInput's file; a test's own beside its settings)
var settings: Dictionary = {}
var spec: Dictionary = {}          # the host's look spec, when bound
var env: Environment = null
var cam: Camera3D = null
var locked: Array = []

var opt_tier: OptionButton
var opt_aa: OptionButton
var opt_dyn: OptionButton
var opt_gi: OptionButton
var opt_ae: OptionButton
var chk_scale: CheckBox
var sld_scale: HSlider
var lbl_scale: Label
var opt_vsync: OptionButton
var sld_shake: HSlider             # camera shake, 0..1 (KInput "shake_scale" -> KCamFeel.shake_scale; 0 is off)
var sld_rumble: HSlider            # pad vibration, 0..1 (KInput "rumble" -> KRumble.intensity; 0 is off)
var lbl_note: Label


func _init(p_path := "") -> void:
	if p_path != "":
		settings_path = p_path
		feel_path = p_path.get_basename() + "_input.cfg"
	name = "GraphicsSettings"
	visible = false


func _ready() -> void:
	locked = KratorLookS.flag_keys(OS.get_cmdline_user_args())
	settings = KratorLookS.load_settings(settings_path)
	_build()
	_show(settings)


# the host's spec (changed in place on Apply), its environment and its camera
func bind(p_spec: Dictionary, p_env: Environment = null, p_cam: Camera3D = null) -> void:
	spec = p_spec
	env = p_env
	cam = p_cam


func open() -> void:
	settings = KratorLookS.load_settings(settings_path)
	if opt_tier != null:
		_show(settings)
		_show_feel()
	visible = true


func toggle() -> void:
	if visible:
		visible = false
		closed.emit()
	else:
		open()


static func _row(parent: Control, label: String, c: Control) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(150, 0)
	l.add_theme_font_size_override("font_size", 12)
	h.add_child(l)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(c)
	parent.add_child(h)


static func _opt(items: Array, tip: String) -> OptionButton:
	var o := OptionButton.new()
	for i in items.size():
		o.add_item(str(items[i]), i)
	o.tooltip_text = tip
	o.focus_mode = Control.FOCUS_NONE
	o.add_theme_font_size_override("font_size", 12)
	return o


func _build() -> void:
	custom_minimum_size = Vector2(340, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	var title := Label.new()
	title.text = "GRAPHICS"
	title.add_theme_font_size_override("font_size", 13)
	v.add_child(title)

	opt_tier = _opt(TIER_ITEMS, "The look tier. auto: high on a discrete GPU, low otherwise. Read when a scene starts")
	_row(v, "Quality tier", opt_tier)
	opt_aa = _opt(AA_ITEMS, "Anti-aliasing. msaa: edges only. taa, fsr2: temporal, also smooth shader aliasing; may ghost on moving foliage")
	_row(v, "Anti-aliasing", opt_aa)
	opt_dyn = _opt(TRI_ITEMS, "Dynamic resolution: lowers the 3D render scale in heavy views to hold the tier's frame time")
	_row(v, "Dynamic resolution", opt_dyn)
	opt_gi = _opt(TRI_ITEMS, "SDFGI: real-time bounced light. auto: off (outdoor shade goes dark under it)")
	_row(v, "Global illumination", opt_gi)
	opt_ae = _opt(TRI_ITEMS, "Auto-exposure: the eye adapts between sunlight and lamplight, within one stop")
	_row(v, "Auto-exposure", opt_ae)

	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", 6)
	chk_scale = CheckBox.new()
	chk_scale.text = "Tier's"
	chk_scale.tooltip_text = "Use the tier's own render scale"
	chk_scale.focus_mode = Control.FOCUS_NONE
	chk_scale.toggled.connect(func(_on: bool): _sync_scale())
	sh.add_child(chk_scale)
	sld_scale = HSlider.new()
	sld_scale.min_value = 0.5
	sld_scale.max_value = 1.0
	sld_scale.step = 0.05
	sld_scale.focus_mode = Control.FOCUS_NONE
	sld_scale.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sld_scale.custom_minimum_size = Vector2(90, 0)
	sld_scale.value_changed.connect(func(_v: float): _sync_scale())
	sh.add_child(sld_scale)
	lbl_scale = Label.new()
	lbl_scale.custom_minimum_size = Vector2(40, 0)
	lbl_scale.add_theme_font_size_override("font_size", 12)
	sh.add_child(lbl_scale)
	_row(v, "Render scale", sh)

	opt_vsync = _opt(TRI_ITEMS, "Vertical sync. auto: as the game was started")
	_row(v, "Vertical sync", opt_vsync)

	# FEEL (accessibility): kept in KInput's own file (user://krator_input.cfg), not the look's settings
	var feel := Label.new()
	feel.text = "FEEL"
	feel.add_theme_font_size_override("font_size", 13)
	v.add_child(feel)
	sld_shake = _unit_slider("Camera shake from blasts, thunder and landings. 0 turns it off")
	_row(v, "Camera shake", sld_shake)
	sld_rumble = _unit_slider("Controller vibration. 0 turns it off")
	_row(v, "Controller rumble", sld_rumble)
	_show_feel()

	lbl_note = Label.new()
	lbl_note.add_theme_font_size_override("font_size", 10)
	lbl_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_note.custom_minimum_size = Vector2(320, 0)
	v.add_child(lbl_note)

	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 6)
	v.add_child(bh)
	var b_apply := Button.new()
	b_apply.text = "Apply"
	b_apply.focus_mode = Control.FOCUS_NONE
	b_apply.pressed.connect(apply_now)
	bh.add_child(b_apply)
	var b_def := Button.new()
	b_def.text = "Defaults"
	b_def.focus_mode = Control.FOCUS_NONE
	b_def.pressed.connect(func():
		_show(KratorLookS.SETTINGS_DEFAULT)
		sld_shake.value = float(KInputS.SETTINGS["shake_scale"])
		sld_rumble.value = float(KInputS.SETTINGS["rumble"])
	)
	bh.add_child(b_def)
	var b_close := Button.new()
	b_close.text = "Close"
	b_close.focus_mode = Control.FOCUS_NONE
	b_close.pressed.connect(func():
		visible = false
		closed.emit()
	)
	bh.add_child(b_close)

	var by_flag := {"tier": opt_tier, "aa_mode": opt_aa, "dyn_res": opt_dyn, "sdfgi": opt_gi, "auto_exposure": opt_ae, "vsync": opt_vsync}
	var names := PackedStringArray()
	for k: String in by_flag:
		if locked.has(k):
			(by_flag[k] as BaseButton).disabled = true
			names.append(k)
	if locked.has("scale"):
		chk_scale.disabled = true
		sld_scale.editable = false
		names.append("scale")
	lbl_note.text = "The tier takes effect when the next scene starts." + ("" if names.is_empty() else "  Set by the command line: %s." % ", ".join(names))


static func _unit_slider(tip: String) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.tooltip_text = tip
	s.focus_mode = Control.FOCUS_NONE
	s.custom_minimum_size = Vector2(90, 0)
	return s


# the feel sliders from KInput's settings
func _show_feel() -> void:
	sld_shake.value = clampf(float(KInputS.get_setting("shake_scale")), 0.0, 1.0)
	sld_rumble.value = clampf(float(KInputS.get_setting("rumble")), 0.0, 1.0)


# the feel sliders to KInput (saved), the camera's shake and the pad's rumble, at once
func apply_feel() -> void:
	KInputS.set_setting("shake_scale", float(sld_shake.value))
	KInputS.set_setting("rumble", float(sld_rumble.value))
	KInputS.save(feel_path)
	KCamFeelS.shake_scale = float(KInputS.get_setting("shake_scale"))
	KRumbleS.intensity = float(KInputS.get_setting("rumble"))


func _sync_scale() -> void:
	sld_scale.editable = not chk_scale.button_pressed and not locked.has("scale")
	lbl_scale.text = "tier" if chk_scale.button_pressed else "%d%%" % int(round(sld_scale.value * 100.0))


static func _tri_index(v: Variant) -> int:
	if v is bool:
		return 1 if v else 2
	var t := str(v).to_lower()
	return 1 if t in ["on", "true", "1"] else (2 if t in ["off", "false", "0"] else 0)


# the controls from a settings dictionary
func _show(st: Dictionary) -> void:
	opt_tier.select(maxi(0, TIER_ITEMS.find(str(st.get("tier", "auto")))))
	opt_aa.select(maxi(0, AA_ITEMS.find(str(st.get("aa_mode", "auto")))))
	opt_dyn.select(_tri_index(st.get("dyn_res", "auto")))
	opt_gi.select(_tri_index(st.get("sdfgi", "auto")))
	opt_ae.select(_tri_index(st.get("auto_exposure", "auto")))
	var sc := float(st.get("scale", 0.0))
	chk_scale.button_pressed = sc <= 0.0
	sld_scale.value = clampf(sc, 0.5, 1.0) if sc > 0.0 else 1.0
	opt_vsync.select(_tri_index(st.get("vsync", "auto")))
	_sync_scale()


# a settings dictionary from the controls
func read() -> Dictionary:
	return {
		"tier": TIER_ITEMS[opt_tier.selected],
		"aa_mode": AA_ITEMS[opt_aa.selected],
		"dyn_res": TRI_ITEMS[opt_dyn.selected],
		"sdfgi": TRI_ITEMS[opt_gi.selected],
		"auto_exposure": TRI_ITEMS[opt_ae.selected],
		"scale": 0.0 if chk_scale.button_pressed else float(sld_scale.value),
		"vsync": TRI_ITEMS[opt_vsync.selected],
	}


# save, and write the change to the running scene. Returns the spec that was applied
func apply_now() -> Dictionary:
	apply_feel()
	settings = read()
	var err := KratorLookS.save_settings(settings, settings_path)
	if err != OK:
		lbl_note.text = "Could not save %s (error %d)." % [settings_path, err]
	var vp := get_viewport()
	if vp == null and get_parent() is Viewport:
		vp = get_parent() as Viewport   # (not in the tree yet: a test's root before its first frame)
	var live := spec
	if live.is_empty():
		# no host spec: the tier's, with the viewport's present MSAA and upscaler kept (a host may have set its own)
		live = KratorLookS.from_args(OS.get_cmdline_user_args(), "auto", settings_path)
		if vp != null:
			live["msaa"] = [0, 2, 4, 8][clampi(int(vp.msaa_3d), 0, 3)]
			if not (settings.get("scale", 0.0) is float and float(settings["scale"]) > 0.0) and not locked.has("scale"):
				live["scale"] = vp.scaling_3d_scale
	else:
		var tier_now := KratorLookS.tier(str(live.get("tier", "high")))
		for k: String in ["aa_mode", "dyn_res", "sdfgi", "sdfgi_discrete", "auto_exposure", "scale"]:   # "auto" is the tier's own again
			if not locked.has("sdfgi" if k == "sdfgi_discrete" else k):
				live[k] = tier_now[k]
		if str(settings["aa_mode"]) == "auto" and float(settings["scale"]) <= 0.0:
			live.merge(live.get("host_auto", {}), true)   # (or the host's own, where neither is chosen: xanadu/xa_look.gd's FSR 2)
		KratorLookS.apply_settings(live, settings, locked)
		if bool(live.get("sdfgi_discrete", false)) and KratorLookS.discrete_gi_adapter():
			live["sdfgi"] = true
	var e := env
	if e == null and vp != null and vp.find_world_3d() != null:
		e = vp.find_world_3d().environment
	var c := cam if cam != null and is_instance_valid(cam) else (vp.get_camera_3d() if vp != null else null)
	KratorLookS.apply_live(live, e, vp, c)
	applied.emit(settings, live)
	return live
