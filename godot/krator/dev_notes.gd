extends CanvasLayer
## DEV NOTES (F1): the owner's in-game note box (2026-12-21; "fix it where you see it"). In a dev run of the open Xanadu
## (xanadu_open.gd), F1 takes a screenshot first, then opens a one-line box; typing in it moves neither the walker nor the
## camera (xanadu_open.gd skips the walk and fly step while it is open). Enter or Send saves, Escape cancels. A note is three
## files in <root>/notes/new/ under one stamp:
##   <stamp>.png        the frame as it was when F1 was pressed (the box not in it)
##   <stamp>.shot.json  a one-job --shot-batch that frames the same camera (scene frame) and writes <stamp>.repro.png
##   <stamp>.md         the note, the pose in the local, scene and sphere frames, the command lines that reopen the view,
##                      the hour, the weather, walk or fly, the FPS, the towns mounted or busy, the commit, the log's tail
## The .md is written last (through a .tmp and a rename), so tools/notes_watch.py never sees half a note.
## <root> is the checkout the project runs from (res://..): the repo in a repo run, the exe's folder under Krator.exe
## (tools/build_krator_exe.py relaunches godot/.godot/KratorHost.exe --path <exe folder>/godot).
## On by default in the editor and repo runs; under Krator.exe only with --notes or KRATOR_NOTES=1. --no-notes or
## KRATOR_NOTES=0 turns it off anywhere. Never in a headless run. Off, nothing is made (wanted() is checked before new()).

const NOTES_SUB := "notes/new"
const LOG_TAIL := 40
const AT_DIST := 100.0                  # metres along the view to the --at point (any point on the ray frames the same view)

var scene: Node = null                  # the running xanadu_open.gd
var root_dir := ""                      # where notes/ goes
var is_open := false
var last_saved := ""                    # the last .md written (tests read it)
var _shot: Image = null
var _ctx: Dictionary = {}
var _blocker: ColorRect = null
var _panel: PanelContainer = null
var _edit: LineEdit = null
var _info: Label = null
var _toast: Label = null


## a run of the Godot binary Krator.exe relaunches (godot/.godot/KratorHost.exe, tools/build_krator_exe.py). Not "Krator.exe
## beside the project": every checkout here carries one at its root (2026-12-21), the repo's own runs included
static func is_exe_run(_root: String = "") -> bool:
	return OS.get_executable_path().get_file().to_lower().begins_with("kratorhost")


static func _all_args() -> Array:
	var out: Array = Array(OS.get_cmdline_args())
	for a: String in OS.get_cmdline_user_args():
		if not out.has(a):
			out.append(a)
	return out


## whether this run gets the note box (checked before one is made: off, it costs nothing)
static func wanted(root: String) -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var args := _all_args()
	var env := OS.get_environment("KRATOR_NOTES")
	if args.has("--no-notes") or env == "0":
		return false
	if args.has("--notes") or env == "1":
		return true
	return not is_exe_run(root)


func setup(p_scene: Node, p_root: String) -> void:
	scene = p_scene
	root_dir = p_root
	layer = 120
	name = "DevNotes"
	_blocker = ColorRect.new()
	_blocker.color = Color(0, 0, 0, 0.18)
	_blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blocker.mouse_filter = Control.MOUSE_FILTER_STOP       # no click reaches the view (a drag would turn the camera)
	_blocker.visible = false
	add_child(_blocker)
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = -360.0
	_panel.offset_right = 360.0
	_panel.offset_top = -200.0
	_panel.offset_bottom = -60.0
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.11, 0.94)
	sb.border_color = Color(0.95, 0.75, 0.3)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	_panel.add_child(vb)
	var title := Label.new()
	title.text = "Dev note: what do you see? (Enter saves, Esc cancels)"
	vb.add_child(title)
	_edit = LineEdit.new()
	_edit.placeholder_text = "e.g. the river has a weird hump here"
	_edit.custom_minimum_size = Vector2(696, 34)
	_edit.text_submitted.connect(func(_t: String) -> void: save())
	vb.add_child(_edit)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	vb.add_child(hb)
	_info = Label.new()
	_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info.add_theme_font_size_override("font_size", 12)
	_info.modulate = Color(0.75, 0.78, 0.82)
	hb.add_child(_info)
	var send := Button.new()
	send.text = "Send"
	send.pressed.connect(save)
	hb.add_child(send)
	var cancel := Button.new()
	cancel.text = "Cancel"
	cancel.pressed.connect(close)
	hb.add_child(cancel)
	_toast = Label.new()
	_toast.anchor_left = 0.5
	_toast.anchor_right = 0.5
	_toast.offset_left = -500.0
	_toast.offset_right = 500.0
	_toast.offset_top = 60.0
	_toast.offset_bottom = 90.0
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_color_override("font_outline_color", Color.BLACK)
	_toast.add_theme_constant_override("outline_size", 6)
	_toast.visible = false
	add_child(_toast)


## F1 before the GUI and every _unhandled_input (the host's F1 hides its chrome there); Escape cancels. Every other key goes on
## to the focused box, which takes it
func _input(ev: InputEvent) -> void:
	var ke := ev as InputEventKey
	if ke == null or not ke.pressed or ke.echo:
		return
	if ke.keycode == KEY_F1:
		if not is_open:
			open()
		get_viewport().set_input_as_handled()
	elif is_open and ke.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


## the screenshot first (the frame last drawn: the box is not in it), the state with it, then the box
func open() -> void:
	if is_open:
		return
	_shot = get_viewport().get_texture().get_image()
	_ctx = gather()
	is_open = true
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var e: Vector3 = _ctx.get("scene_eye", Vector3.ZERO)
	_info.text = "scene %.0f, %.0f, %.0f  ·  %s  ·  %s" % [e.x, e.y, e.z, _ctx.get("mode", ""), _ctx.get("near", "")]
	_edit.text = ""
	_blocker.visible = true
	_panel.visible = true
	_edit.grab_focus()


func close() -> void:
	is_open = false
	_blocker.visible = false
	_panel.visible = false
	if _edit.has_focus():
		_edit.release_focus()
	_shot = null


func save() -> void:
	if not is_open:
		return
	var text := _edit.text.strip_edges()
	var path := write_note(text, _shot, _ctx)
	close()
	_show_toast(("Note saved: " + path) if path != "" else "Note NOT saved (see the log)")


func _show_toast(msg: String) -> void:
	_toast.text = msg
	_toast.visible = true
	var tw := get_tree().create_timer(4.0)
	tw.timeout.connect(func() -> void: _toast.visible = false)


# ---------------------------------------------------------------- the state

func _v(o: Object, prop: String, dflt: Variant = null) -> Variant:
	if o == null:
		return dflt
	var r: Variant = o.get(prop)
	return dflt if r == null else r


func _snap() -> float:
	var region: Object = _v(scene, "region")
	if region == null:
		return 1.0
	var cm: Dictionary = (region.get_script() as GDScript).get_script_constant_map()
	return float(cm.get("SNAP", 1.0))


## everything the note records, read at the moment F1 is pressed
func gather() -> Dictionary:
	var c: Dictionary = {}
	var cam: Camera3D = _v(scene, "cam")
	var region: Object = _v(scene, "region")
	var sky: Object = _v(scene, "sky")
	var walker: Node3D = _v(scene, "walker")
	c["stamp"] = Time.get_datetime_string_from_system(false, false).replace("-", "").replace(":", "").replace("T", "-") + "-%03d" % (Time.get_ticks_msec() % 1000)
	c["when"] = Time.get_datetime_string_from_system(false, true)
	if cam != null:
		var le := cam.global_position
		var fwd := -cam.global_transform.basis.z
		c["local_eye"] = le
		c["fwd"] = fwd
		c["yaw_deg"] = rad_to_deg(float(_v(scene, "yaw", 0.0)))
		c["pitch_deg"] = rad_to_deg(float(_v(scene, "pitch", 0.0)))
		c["fov"] = cam.fov
		var se: Vector3 = region.call("local_to_scene", le) if region != null else le
		c["scene_eye"] = se
		c["scene_at"] = se + fwd * AT_DIST
		if region != null:
			var o: Vector2 = region.get("origin")
			c["origin"] = o
			var sp: Vector2 = region.call("scene_to_sphere", se.x, se.z)
			c["sphere_eye"] = Vector3(sp.x, se.y, sp.y)
			c["ground_under_eye"] = float(region.call("height_at", se.x, se.z))
			c["aim"] = _ground_hit(region, se, fwd)
	if walker != null and region != null:
		c["scene_walker"] = region.call("local_to_scene", walker.global_position)
	c["walk_mode"] = bool(_v(scene, "walk_mode", false))
	c["first_person"] = bool(_v(scene, "first_person", false))
	c["mode"] = "walk" if c["walk_mode"] else "fly"
	if sky != null:
		c["hour"] = float(_v(sky, "hour", -1.0))
		c["day"] = float(_v(sky, "day", -1.0))
	c["clock_rate"] = float(_v(scene, "clock_rate", 0.0))
	var wc: Object = _v(scene, "weather_ctl")
	c["weather"] = str(_v(wc, "mode", "")) if wc != null else str(_v(scene, "weather_mode", ""))
	c["drawn"] = bool(_v(scene, "drawn", false))
	c["look_region"] = str(_v(scene, "look_region", ""))
	var met: Dictionary = _v(scene, "metrics", {})
	c["look"] = met.get("look", {})
	c["fps"] = Engine.get_frames_per_second()
	c["frame_ms"] = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	c["draw_calls"] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	c["rebases"] = int(_v(region, "rebases", 0))
	c["towns"] = _towns(cam)
	c["near"] = _nearest_town(c.get("scene_eye", Vector3.ZERO))
	c["args"] = _all_args()
	var pend: Variant = KratorGalleryNav.pending_entry.get("args", [])
	c["gallery_args"] = pend if pend is Array else []
	c["exe"] = OS.get_executable_path()
	c["exe_run"] = is_exe_run(root_dir)
	c["root"] = root_dir
	c["window"] = get_viewport().get_visible_rect().size
	return c


## the ground at the centre of the view (scene frame): the first sample under the ray, then a bisection; INF past 20 km
func _ground_hit(region: Object, se: Vector3, fwd: Vector3) -> Vector3:
	var prev := 0.0
	var t := 2.0
	while t < 20000.0:
		var p := se + fwd * t
		if p.y <= float(region.call("height_at", p.x, p.z)):
			var lo := prev
			var hi := t
			for _i: int in 14:
				var m := (lo + hi) * 0.5
				var q := se + fwd * m
				if q.y <= float(region.call("height_at", q.x, q.z)):
					hi = m
				else:
					lo = m
			return se + fwd * hi
		prev = t
		t += maxf(2.0, t * 0.02)
	return Vector3.INF


const MOUNTS := ["lake_towns", "pher_mount", "thalaba_mount", "viridian_mount", "erehwon_mount", "caves_of_ice_mount",
	"south_sites_mount", "twins_tubes_mount", "lightwall_mount", "qiblai_mount", "gihon_mount", "kirstabal_mount",
	"landing_mount", "lower_villages_mount", "town_lods"]


## each mount the scene holds: busy (building on its worker), whether its holder is in the tree, its distance from the eye;
## the lake towns' and villages' own lists of what is built
func _towns(cam: Camera3D) -> Array:
	var out: Array = []
	var mounts: Array = []
	for nm: String in MOUNTS:
		mounts.append([nm, _v(scene, nm)])
	if scene != null and scene.has_method("_theodiga_town_mount"):
		mounts.append(["theodiga_town_mount", scene.call("_theodiga_town_mount")])
	for pair: Array in mounts:
		var m: Object = pair[1]
		if m == null:
			continue
		var row := {"mount": pair[0]}
		if m.has_method("is_busy"):
			row["busy"] = bool(m.call("is_busy"))
		elif m.get("_task") != null:
			row["busy"] = int(m.get("_task")) >= 0
		var hd: Variant = m.get("holder")
		if hd != null and is_instance_valid(hd) and hd is Node:
			row["mounted"] = (hd as Node).is_inside_tree() and (hd as Node).get_child_count() > 0
		if cam != null and m.has_method("distance_to"):
			row["dist_m"] = roundi(float(m.call("distance_to", cam.global_position)))
		var built: Array = []
		var tl: Variant = m.get("towns")
		if tl is Array:
			for t_v: Variant in tl:
				if not (t_v is Dictionary):
					continue
				var nd: Variant = (t_v as Dictionary).get("node")
				if nd != null and is_instance_valid(nd) and nd is Node:
					built.append(str((t_v as Dictionary).get("name", (t_v as Dictionary).get("key", "?"))))
		var md: Variant = m.get("mounted")
		if md is Dictionary:
			built.append_array((md as Dictionary).keys())
		if not built.is_empty():
			row["built"] = built
		out.append(row)
	return out


func _nearest_town(se: Vector3) -> String:
	var best := ""
	var best_d := INF
	for r_v: Variant in (_v(scene, "towns_table", []) as Array):
		var r: Dictionary = r_v
		if not r.has("sx"):
			continue
		var d := Vector2(float(r["sx"]), float(r["sz"])).distance_to(Vector2(se.x, se.z))
		if d < best_d:
			best_d = d
			best = str(r.get("name", r.get("id", "")))
	return "near %s (%d m)" % [best, roundi(best_d)] if best != "" else ""


# ---------------------------------------------------------------- the files

## the user args a repro keeps: the run's own (and the gallery entry's), less the ones the note sets
const SET_BY_NOTE := ["--start=", "--walk=", "--eye=", "--at=", "--yaw=", "--hour=", "--day=", "--weather=", "--shot=",
	"--shot-batch=", "--notes", "--no-notes", "--fly", "--drawn", "--notes-selftest"]


func _kept_args(c: Dictionary) -> Array:
	var out: Array = []
	var src: Array = Array(OS.get_cmdline_user_args())
	for g: Variant in (c.get("gallery_args", []) as Array):
		if not src.has(str(g)):
			src.append(str(g))
	for a: String in src:
		var drop := false
		for p: String in SET_BY_NOTE:
			if a == p or (p.ends_with("=") and a.begins_with(p)):
				drop = true
				break
		if not drop:
			out.append(a)
	return out


func _f(x: float) -> String:
	return str(snappedf(x, 0.01))


func _v3(p: Vector3) -> String:
	return "%s,%s,%s" % [_f(p.x), _f(p.y), _f(p.z)]


func _q(s: String) -> String:
	return "\"%s\"" % s if s.contains(" ") else s


## the user args that open the same view live: the origin at the eye (--start, scene frame; --walk too in walk mode, so
## the walker stands where it stood), --eye/--at in the local frame that start gives (the scene's less the snapped origin)
func view_args(c: Dictionary, walk: bool) -> Array:
	var se: Vector3 = c["scene_eye"]
	var sa: Vector3 = c["scene_at"]
	var a: Array = []
	if bool(c.get("drawn", false)):
		a.append("--drawn")
	a.append_array(_kept_args(c))
	if walk and c.has("scene_walker"):
		var sw: Vector3 = c["scene_walker"]
		a.append("--start=%s,%s" % [_f(sw.x), _f(sw.z)])
		a.append("--walk=%s,%s" % [_f(sw.x), _f(sw.z)])
		a.append("--yaw=%s" % _f(float(c.get("yaw_deg", 0.0))))
	else:
		var s := _snap()
		var o := Vector2(roundf(se.x / s) * s, roundf(se.z / s) * s)
		a.append("--start=%s,%s" % [_f(se.x), _f(se.z)])
		a.append("--eye=" + _v3(Vector3(se.x - o.x, se.y, se.z - o.y)))
		a.append("--at=" + _v3(Vector3(sa.x - o.x, sa.y, sa.z - o.y)))
	if float(c.get("hour", -1.0)) >= 0.0:
		a.append("--hour=%s" % _f(float(c["hour"])))
		a.append("--day=%s" % _f(float(c["day"])))
	if str(c.get("weather", "")) != "":
		a.append("--weather=" + str(c["weather"]))
	return a


func _godot_cmd(c: Dictionary, uargs: Array) -> String:
	var proj := ProjectSettings.globalize_path("res://").trim_suffix("/")
	var parts: Array = ["&", _q(str(c["exe"]).replace("/", "\\")), "--path", _q(proj.replace("/", "\\")), "res://xanadu_open.tscn", "--"]
	for u: Variant in uargs:
		parts.append(_q(str(u)))
	return " ".join(parts)


func _harness_cmd(stamp: String, uargs: Array) -> String:
	var parts: Array = ["python", "tools/harness.py", "lock", "--priority", "--lane", "rtx", "--stall", "90", "--desc",
		"\"note %s repro\"" % stamp, "--", _q(str(_ctx_exe()).replace("/", "\\")), "--path", "godot", "res://xanadu_open.tscn", "--"]
	for u: Variant in uargs:
		parts.append(_q(str(u)))
	return " ".join(parts)


func _ctx_exe() -> String:
	# under Krator.exe the binary is KratorHost.exe (the same Godot 4.7.2): the repro runs it the same way
	return OS.get_executable_path()


## [commit, branch] of the checkout, read from its .git (a folder, or a worktree's "gitdir:" file) without running git (a
## console window would flash under Krator.exe): HEAD, then the ref in the worktree's gitdir, its common dir, packed-refs
func git_head() -> Array:
	var gd := root_dir.path_join(".git")
	if FileAccess.file_exists(gd):
		var line := FileAccess.get_file_as_string(gd).strip_edges()
		if not line.begins_with("gitdir:"):
			return ["", ""]
		gd = line.substr(7).strip_edges()
		if gd.is_relative_path():
			gd = root_dir.path_join(gd).simplify_path()
	elif not DirAccess.dir_exists_absolute(gd):
		return ["", ""]
	var head := FileAccess.get_file_as_string(gd.path_join("HEAD")).strip_edges()
	if not head.begins_with("ref:"):
		return [head.substr(0, 10), "(detached)"]
	var ref := head.substr(4).strip_edges()
	var common := gd
	if FileAccess.file_exists(gd.path_join("commondir")):
		common = gd.path_join(FileAccess.get_file_as_string(gd.path_join("commondir")).strip_edges()).simplify_path()
	var sha := ""
	for d: String in [gd, common]:
		if FileAccess.file_exists(d.path_join(ref)):
			sha = FileAccess.get_file_as_string(d.path_join(ref)).strip_edges()
			break
	if sha == "" and FileAccess.file_exists(common.path_join("packed-refs")):
		for ln: String in FileAccess.get_file_as_string(common.path_join("packed-refs")).split("\n"):
			if ln.strip_edges().ends_with(" " + ref):
				sha = ln.get_slice(" ", 0)
				break
	return [sha.substr(0, 10), ref.trim_prefix("refs/heads/")]


func _log_tail() -> String:
	var lp := str(ProjectSettings.get_setting("debug/file_logging/log_path", "user://logs/godot.log"))
	var f := FileAccess.open(lp, FileAccess.READ)
	if f == null:
		return "(no log file at %s)" % ProjectSettings.globalize_path(lp)
	var lines := f.get_as_text().split("\n")
	var n := lines.size()
	var tail: Array = []
	for i: int in range(maxi(0, n - LOG_TAIL - 1), n):
		tail.append(lines[i].rstrip("\r"))
	return "\n".join(tail).strip_edges()


func _png_ok(img: Image, path: String) -> bool:
	return img != null and not img.is_empty() and img.save_png(path) == OK


## writes the note's three files; returns the .md's path ("" when it could not)
func write_note(text: String, img: Image, c: Dictionary) -> String:
	if c.is_empty() or not c.has("scene_eye"):
		push_warning("dev_notes: no camera state; nothing saved")
		return ""
	var dir := root_dir.path_join(NOTES_SUB)
	DirAccess.make_dir_recursive_absolute(dir)
	var stamp := str(c["stamp"])
	var base := dir.path_join(stamp)
	var png_ok := _png_ok(img, base + ".png")
	var se: Vector3 = c["scene_eye"]
	var sa: Vector3 = c["scene_at"]
	var job := {"eye": [se.x, se.y, se.z], "at": [sa.x, sa.y, sa.z], "hide_ui": true, "clock_rate": 0.0, "out": base + ".repro.png"}
	if float(c.get("hour", -1.0)) >= 0.0:
		job["hour"] = c["hour"]
		job["day"] = c["day"]
	var jf := FileAccess.open(base + ".shot.json", FileAccess.WRITE)
	if jf != null:
		jf.store_string(JSON.stringify([job], "  ") + "\n")
		jf.close()
	var fly_args := view_args(c, false)
	var shot_args: Array = []
	for a: Variant in fly_args:
		if not str(a).begins_with("--eye=") and not str(a).begins_with("--at="):
			shot_args.append(a)
	shot_args.append("--shot-batch=" + base + ".shot.json")
	var gh := git_head()
	var commit := str(gh[0])
	var branch := str(gh[1])
	var L: Array = []
	L.append("# Dev note %s" % stamp)
	L.append("")
	L.append("> " + (text if text != "" else "(no text)").replace("\n", "\n> "))
	L.append("")
	L.append("- when: %s" % c.get("when", ""))
	L.append("- screenshot: %s%s" % [stamp + ".png", "" if png_ok else " (NOT SAVED)"])
	L.append("- where: %s" % c.get("near", ""))
	L.append("- mode: %s%s" % [c["mode"], " (first person)" if bool(c.get("walk_mode", false)) and bool(c.get("first_person", false)) else ""])
	L.append("- hour %s, day %s, clock rate %s" % [_f(float(c.get("hour", -1.0))), _f(float(c.get("day", -1.0))), _f(float(c.get("clock_rate", 0.0)))])
	L.append("- weather: %s; look region %s, look %s" % [c.get("weather", ""), c.get("look_region", ""), JSON.stringify(c.get("look", {}))])
	L.append("- drawn world: %s" % str(c.get("drawn", false)))
	L.append("- fps %d (frame %.1f ms), %d draw calls, window %s" % [int(c.get("fps", 0)), float(c.get("frame_ms", 0.0)), int(c.get("draw_calls", 0)), str(c.get("window", ""))])
	L.append("- build: %s%s%s" % [commit if commit != "" else "(git unknown)", (" on " + branch) if branch != "" else "", " (Krator.exe)" if bool(c.get("exe_run", false)) else ""])
	L.append("- run from: %s" % c.get("root", ""))
	L.append("- the run's args: %s" % " ".join(c.get("args", [])))
	L.append("")
	L.append("## The camera")
	L.append("")
	L.append("Scene frame: metres east and south of Erehwon's seat. Sphere frame: the bake's (towns.json's), scene + the region's off.")
	L.append("Local frame: the rebased frame the camera lives in (scene less the floating origin). The look direction is the same in all three.")
	L.append("")
	L.append("| | x | y | z |")
	L.append("|---|---|---|---|")
	var le: Vector3 = c.get("local_eye", Vector3.ZERO)
	var sp: Vector3 = c.get("sphere_eye", Vector3.INF)
	var fw: Vector3 = c.get("fwd", Vector3.ZERO)
	L.append("| eye, scene | %s | %s | %s |" % [_f(se.x), _f(se.y), _f(se.z)])
	if sp.is_finite():
		L.append("| eye, sphere | %s | %s | %s |" % [_f(sp.x), _f(sp.y), _f(sp.z)])
	L.append("| eye, local | %s | %s | %s |" % [_f(le.x), _f(le.y), _f(le.z)])
	L.append("| look direction | %s | %s | %s |" % [str(snappedf(fw.x, 0.0001)), str(snappedf(fw.y, 0.0001)), str(snappedf(fw.z, 0.0001))])
	L.append("| --at point, scene (%d m on) | %s | %s | %s |" % [int(AT_DIST), _f(sa.x), _f(sa.y), _f(sa.z)])
	var aim: Vector3 = c.get("aim", Vector3.INF)
	if aim.is_finite():
		L.append("| ground at the view's centre, scene (%d m off) | %s | %s | %s |" % [roundi(aim.distance_to(se)), _f(aim.x), _f(aim.y), _f(aim.z)])
	if c.has("scene_walker"):
		var sw: Vector3 = c["scene_walker"]
		L.append("| walker, scene | %s | %s | %s |" % [_f(sw.x), _f(sw.y), _f(sw.z)])
	L.append("")
	L.append("yaw %s deg, pitch %s deg, fov %s; floating origin %s (scene), %d rebases; ground under the eye %s m" % [_f(float(c.get("yaw_deg", 0.0))),
		_f(float(c.get("pitch_deg", 0.0))), _f(float(c.get("fov", 0.0))), str(c.get("origin", "")), int(c.get("rebases", 0)), _f(float(c.get("ground_under_eye", NAN)))])
	L.append("")
	L.append("## Reproduce")
	L.append("")
	L.append("A shot of the same view (writes `%s.repro.png` beside this note; run from the checkout's root, in a lane):" % stamp)
	L.append("")
	L.append("```powershell")
	L.append(_harness_cmd(stamp, shot_args))
	L.append("```")
	L.append("")
	L.append("Open the same view live (the exact camera, flying; F toggles walking):")
	L.append("")
	L.append("```powershell")
	L.append(_godot_cmd(c, fly_args))
	L.append("```")
	if bool(c.get("walk_mode", false)):
		L.append("")
		L.append("Or walking from where the walker stood (yaw kept, pitch the default):")
		L.append("")
		L.append("```powershell")
		L.append(_godot_cmd(c, view_args(c, true)))
		L.append("```")
	L.append("")
	L.append("## Towns")
	L.append("")
	var any_t := false
	for r_v: Variant in (c.get("towns", []) as Array):
		var r: Dictionary = r_v
		any_t = true
		var bits: Array = []
		if r.has("busy"):
			bits.append("BUSY" if bool(r["busy"]) else "idle")
		if r.has("mounted"):
			bits.append("mounted" if bool(r["mounted"]) else "not mounted")
		if r.has("dist_m"):
			bits.append("%d m" % int(r["dist_m"]))
		if r.has("built"):
			bits.append("built: " + ", ".join(r["built"]))
		L.append("- %s: %s" % [r["mount"], "; ".join(bits)])
	if not any_t:
		L.append("(no mounts)")
	L.append("")
	L.append("## Log (last %d lines)" % LOG_TAIL)
	L.append("")
	L.append("```")
	L.append(_log_tail())
	L.append("```")
	L.append("")
	var md := base + ".md"
	var tf := FileAccess.open(md + ".tmp", FileAccess.WRITE)
	if tf == null:
		push_warning("dev_notes: cannot write %s" % md)
		return ""
	tf.store_string("\n".join(L))
	tf.close()
	if DirAccess.rename_absolute(md + ".tmp", md) != OK:
		push_warning("dev_notes: cannot rename %s.tmp" % md)
		return ""
	last_saved = md
	print("dev_notes: saved ", md)
	return md
