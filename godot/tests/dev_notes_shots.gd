extends SceneTree
## THE DEV NOTE BOX (krator/dev_notes.gd, F1 in the open Xanadu), windowed (the screenshot needs a drawn frame), in a lane:
##   python tools/harness.py lock --priority --lane rtx --stall 90 --desc "dev notes F1" -- <godot> --path <abs godot>
##       --script res://tests/dev_notes_shots.gd -- --drawn [--notes-root=<abs folder>] [--view=<drop-down label text>]
## The keys go in as events (Input.parse_input_event), as a keyboard's would. Checks, each with a negative:
##   - F1 opens the box and the host's chrome stays as it was (the host's own F1 hides it: negative, F1 with the box's node
##     out of the tree hides the chrome)
##   - walking: W held while the box is open moves no walker (negative: W held with it closed moves it); Escape cancels, no file
##   - flying at a view: typing (W, A, S, D, E, Q among the letters) and W held move no camera; Enter saves the .md, .png and
##     .shot.json, the .md holds the text, the pose and a --shot-batch command; the .png is the frame without the box
##   - after it closes, W held moves the camera again (the negative of the check above)
## The note's path is printed as "NOTE <path>": its command reproduces the view (compare <stamp>.repro.png with <stamp>.png).

var scene: Node3D = null
var dev: Node = null
var frame := 0
var stage := 0
var wait := 0
var fails := 0
var passes := 0
var _p0 := Vector3.ZERO
var _chrome0 := true
var notes_root := ""
var view_text := "Kirstabal"
const TEXT := "a weird hump in the wash; dqews test"


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--notes-root="):
			notes_root = a.get_slice("=", 1)
		elif a.begins_with("--view="):
			view_text = a.get_slice("=", 1)
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func key(kc: Key, pressed: bool, uni: int = 0) -> void:
	var e := InputEventKey.new()
	e.keycode = kc
	e.physical_keycode = kc
	e.pressed = pressed
	e.unicode = uni if pressed else 0
	Input.parse_input_event(e)


func type_text(s: String) -> void:
	for ch: String in s:
		var u := ch.unicode_at(0)
		var kc: Key = OS.find_keycode_from_string(ch.to_upper()) if ch != " " else KEY_SPACE
		key(kc, true, u)
		key(kc, false)


func chrome() -> bool:
	var ui: Object = (scene.get("host") as Object).get("ui") if scene.get("host") != null else null
	return bool(ui.get("chrome_visible")) if ui != null else true


func _process(_dt: float) -> bool:
	frame += 1
	if wait > 0:
		wait -= 1
		return false
	match stage:
		0:
			if frame < 30:
				return false
			dev = scene.get("dev_notes")
			ok("the scene made its note box (a windowed repo run)", dev != null)
			if dev == null:
				return _end()
			if notes_root != "":
				dev.set("root_dir", notes_root)
			# the negative of the F1 check: without the box's node, the host's F1 hides the chrome
			_chrome0 = chrome()
			scene.remove_child(dev)
			key(KEY_F1, true)
			key(KEY_F1, false)
			stage = 1
			wait = 3
		1:
			var hid := chrome() != _chrome0
			ok("negative: F1 with no note box toggles the host's chrome", hid, "chrome %s -> %s" % [_chrome0, chrome()])
			# the chrome put back directly (an F1 event would reach the box once it is back in the tree)
			var ui: Object = (scene.get("host") as Object).get("ui")
			ui.call("set_chrome_visible", _chrome0)
			scene.add_child(dev)
			stage = 2
			wait = 3
		2:
			# walking: F1 opens, the chrome stays, W held moves no walker
			ok("the walker starts walking", bool(scene.get("walk_mode")))
			ok("the box is closed before F1", not bool(dev.get("is_open")))
			_chrome0 = chrome()
			_p0 = (scene.get("walker") as Node3D).global_position
			key(KEY_F1, true)
			key(KEY_F1, false)
			stage = 3
			wait = 2
		3:
			ok("F1 opens the box", bool(dev.get("is_open")))
			ok("F1 leaves the host's chrome as it was", chrome() == _chrome0)
			ok("F1 took the screenshot first", dev.get("_shot") != null and not (dev.get("_shot") as Image).is_empty())
			key(KEY_W, true, "w".unicode_at(0))
			stage = 4
			wait = 40
		4:
			key(KEY_W, false)
			var moved := (scene.get("walker") as Node3D).global_position.distance_to(_p0)
			ok("W held in the open box moves no walker", moved < 0.01, "%.3f m" % moved)
			key(KEY_ESCAPE, true)
			key(KEY_ESCAPE, false)
			stage = 5
			wait = 2
		5:
			ok("Escape closes the box", not bool(dev.get("is_open")))
			ok("Escape saves nothing", str(dev.get("last_saved")) == "")
			_p0 = (scene.get("walker") as Node3D).global_position
			key(KEY_W, true)
			stage = 6
			wait = 40
		6:
			key(KEY_W, false)
			var moved2 := (scene.get("walker") as Node3D).global_position.distance_to(_p0)
			ok("negative: W held with the box closed moves the walker", moved2 > 0.5, "%.2f m" % moved2)
			# flying at a view of a town, its mounts given time to build
			var pois: Array = scene.call("site_pois")
			var pick: Dictionary = pois[0] if not pois.is_empty() else {}
			for pv_v: Variant in pois:
				if str((pv_v as Dictionary)["label"]).findn(view_text) >= 0:
					pick = pv_v
					break
			if not pick.is_empty():
				scene.call("go_view", pick)
				print("view: ", pick["label"])
			stage = 7
			wait = 900
		7:
			ok("the view is flown", not bool(scene.get("walk_mode")))
			_p0 = (scene.get("cam") as Camera3D).global_position
			key(KEY_F1, true)
			key(KEY_F1, false)
			stage = 8
			wait = 2
		8:
			ok("F1 opens the box again", bool(dev.get("is_open")))
			type_text(TEXT)
			key(KEY_W, true, "w".unicode_at(0))
			stage = 9
			wait = 40
		9:
			key(KEY_W, false)
			var mc := (scene.get("cam") as Camera3D).global_position.distance_to(_p0)
			ok("typing and W held in the open box move no camera", mc < 0.01, "%.3f m" % mc)
			var le := dev.get("_edit") as LineEdit
			ok("the box took the typing", le.text.begins_with(TEXT), "'%s'" % le.text)
			key(KEY_ENTER, true)
			key(KEY_ENTER, false)
			stage = 10
			wait = 3
		10:
			ok("Enter closes the box", not bool(dev.get("is_open")))
			var md := str(dev.get("last_saved"))
			ok("Enter saved a note", md != "" and FileAccess.file_exists(md), md)
			if md != "":
				var base := md.trim_suffix(".md")
				var t := FileAccess.get_file_as_string(md)
				ok("the note holds the text", t.contains(TEXT.split(";")[0]))
				ok("the note holds the pose and a shot command", t.contains("| eye, scene |") and t.contains("| eye, sphere |") and t.contains("--shot-batch="))
				ok("the note holds the hour, the weather and the towns", t.contains("- hour ") and t.contains("- weather: ") and t.contains("## Towns"))
				ok("the screenshot and the shot job are written", FileAccess.file_exists(base + ".png") and FileAccess.file_exists(base + ".shot.json"))
				var img := Image.load_from_file(base + ".png")
				ok("the screenshot is the window's frame", img != null and img.get_size() == Vector2i(scene.get_viewport().get_visible_rect().size), str(img.get_size() if img != null else "none"))
				ok("no .tmp is left", not FileAccess.file_exists(md + ".tmp"))
				print("NOTE ", md)
			_p0 = (scene.get("cam") as Camera3D).global_position
			key(KEY_W, true)
			stage = 11
			wait = 30
		11:
			key(KEY_W, false)
			var mc2 := (scene.get("cam") as Camera3D).global_position.distance_to(_p0)
			ok("negative: W held with the box closed moves the camera", mc2 > 1.0, "%.1f m" % mc2)
			return _end()
	return false


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
