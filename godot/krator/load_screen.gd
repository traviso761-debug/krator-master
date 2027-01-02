extends CanvasLayer
## A loading screen: the steps a place is built in, which one is being done now, how far along the whole is, and how
## long each finished step took. The host does one step a frame (skywatch.gd _load_staged; krator/scene_loader.gd for
## any gallery page), so the screen is drawn with a step's name before that step's work blocks the frame: a load that
## hangs is seen to hang there.
##   var ls := LoadScreen.new(); ls.title = "Skywatch Priory"; add_child(ls); ls.setup(steps)   # steps: [[id, label, weight], ...]
##   ls.begin(i)  ...  ls.progress(i, 0.4)  ...  ls.done(i, milliseconds)  ...  ls.finish()

var title := "Loading"
var steps: Array = []
var total_w := 1.0
var done_w := 0.0
var t_start := 0
var _bar: ProgressBar
var _pct: Label
var _now: Label
var _rows: Array = []                    # Label per step
var _note: Label
var _cur := -1
var _cur_t0 := 0
var _holds_vsync := false

static var _vsync_locks := 0
static var _saved_vsync := DisplayServer.VSYNC_ENABLED


static func uncap_vsync_push() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	if _vsync_locks == 0:
		_saved_vsync = DisplayServer.window_get_vsync_mode()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_vsync_locks += 1
	return true


static func uncap_vsync_pop() -> void:
	if _vsync_locks <= 0:
		return
	_vsync_locks -= 1
	if _vsync_locks == 0 and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(_saved_vsync)


## if a load step (e.g. KratorLook.apply in _setup_sky) turned VSync back on while loading is active, capture that intended
## gameplay VSync mode into _saved_vsync and keep VSync disabled until loading finishes
static func reassert_uncap() -> void:
	if _vsync_locks > 0 and DisplayServer.get_name() != "headless":
		var cur := DisplayServer.window_get_vsync_mode()
		if cur != DisplayServer.VSYNC_DISABLED:
			_saved_vsync = cur
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _init() -> void:
	layer = 100
	name = "LoadScreen"


func _enter_tree() -> void:
	if not _holds_vsync:
		_holds_vsync = uncap_vsync_push()


func _exit_tree() -> void:
	if _holds_vsync:
		_holds_vsync = false
		uncap_vsync_pop()


func setup(p_steps: Array) -> void:
	steps = p_steps
	total_w = 0.0
	for s: Array in steps:
		total_w += float(s[2])
	t_start = Time.get_ticks_msec()
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.032, 0.045, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)
	var mid := CenterContainer.new()
	mid.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(mid)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(620.0, 0.0)
	v.add_theme_constant_override("separation", 8)
	mid.add_child(v)
	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.add_theme_font_size_override("font_size", 30)
	title_lbl.add_theme_color_override("font_color", Color("#ffe08a"))
	v.add_child(title_lbl)
	_now = Label.new()
	_now.add_theme_font_size_override("font_size", 16)
	_now.add_theme_color_override("font_color", Color(0.96, 0.93, 0.84))
	_now.text = "Starting"
	v.add_child(_now)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	v.add_child(hb)
	_bar = ProgressBar.new()
	_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar.custom_minimum_size = Vector2(0.0, 18.0)
	_bar.show_percentage = false
	_bar.max_value = 100.0
	hb.add_child(_bar)
	_pct = Label.new()
	_pct.custom_minimum_size = Vector2(56.0, 0.0)
	_pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_pct.add_theme_font_size_override("font_size", 16)
	_pct.text = "0 %"
	hb.add_child(_pct)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0.0, 6.0)
	v.add_child(gap)
	for i in range(steps.size()):
		var row := Label.new()
		row.add_theme_font_size_override("font_size", 13)
		row.add_theme_color_override("font_color", Color(0.52, 0.50, 0.46))
		row.text = "     %d.  %s" % [i + 1, str((steps[i] as Array)[1])]
		v.add_child(row)
		_rows.append(row)
	_note = Label.new()
	_note.add_theme_font_size_override("font_size", 11)
	_note.add_theme_color_override("font_color", Color(0.55, 0.52, 0.46))
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	_note.text = "Each step is done in one go, so the bar moves a step at a time. A step that sits for long is where the load is slow, or hung: its name is the one in gold."
	v.add_child(_note)


func begin(i: int) -> void:
	_cur = i
	_cur_t0 = Time.get_ticks_msec()
	var label := str((steps[i] as Array)[1])
	_now.text = "Step %d of %d:  %s" % [i + 1, steps.size(), label]
	var row: Label = _rows[i]
	row.text = "  ▸  %d.  %s" % [i + 1, label]
	row.add_theme_color_override("font_color", Color("#ffd866"))
	print("[load] %3d %%  step %d of %d: %s" % [int(round(done_w / total_w * 100.0)), i + 1, steps.size(), label])


## part of a step done (0..1): the bar moves within the step's share (reading files, say)
func progress(i: int, f: float) -> void:
	var p := (done_w + float((steps[i] as Array)[2]) * clampf(f, 0.0, 1.0)) / total_w * 100.0
	_bar.value = p
	_pct.text = "%d %%" % int(floor(p))


func done(i: int, ms: int) -> void:
	reassert_uncap()
	done_w += float((steps[i] as Array)[2])
	var p := done_w / total_w * 100.0
	_bar.value = p
	_pct.text = "%d %%" % int(round(p))
	var row: Label = _rows[i]
	row.text = "  ✓  %d.  %s   (%.1f s)" % [i + 1, str((steps[i] as Array)[1]), float(ms) / 1000.0]
	row.add_theme_color_override("font_color", Color(0.66, 0.80, 0.60))
	print("[load]        done in %.1f s" % (float(ms) / 1000.0))


func finish() -> void:
	print("[load] 100 %%  ready in %.1f s" % (float(Time.get_ticks_msec() - t_start) / 1000.0))
	if _holds_vsync:
		_holds_vsync = false
		uncap_vsync_pop()
	queue_free()
