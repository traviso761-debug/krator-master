extends SceneTree
## WHAT THE GAME WOULD DRAW FROM EVERY STANDARD VIEW. A view names the zones that are built for its picture (`build`); the game decides by the visitor's place which
## it shows (`_show_neighbours` of the host). Where the two differ the picture is of another house: a wall that hangs into a hall only when the tower's shell is there,
## a yard without roofs. Puts the visitor at every view's eye with the whole house built, and writes which zones are shown there; `view_miss.py` then says how much of
## each picture that is.
## `godot --headless --path godot --script res://sanctum/tools/view_zones.gd -- --scene=res://black_ninth.tscn --no-gi --no-crowd --views=<views.json> --out=<shown.json>`
var host: Node = null
var n := 0
var list: Array = []
var at := -1
var got := {}


func _arg(k: String, d: String) -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % k):
			return a.substr(k.length() + 3)
	return d


func _initialize() -> void:
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
	root.add_child(host)
	list = JSON.parse_string(FileAccess.get_file_as_string(_arg("views", "res://black_ninth/views.json")))


func _process(_d: float) -> bool:
	n += 1
	if n < 8:
		return false
	var zones: Dictionary = host.get("zones")
	if at >= 0 and (n % 4) == 3:      # (three frames after one was put there: a zone may choose its neighbours by where one stands)
		var v: Dictionary = list[at]
		(host.get("cam") as Camera3D).global_position = Vector3(v["eye"][0], v["eye"][1], v["eye"][2])
		host.call("_enter", v["zone"], true)
		for id: String in zones:
			if id != String(v["zone"]):
				(zones[id] as Node3D).visible = false
		host.call("_show_neighbours", 0.0)
		var on: Array = []
		for id: String in zones:
			if (zones[id] as Node3D).visible:
				on.append(id)
		got[v["name"]] = on
	if (n % 4) != 0:
		return false
	at += 1
	if at >= list.size():
		var f := FileAccess.open(_arg("out", "user://shown.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify(got, " "))
		f.close()
		print("view_zones: %d views asked" % got.size())
		quit()
		return true
	var v: Dictionary = list[at]
	var e := Vector3(v["eye"][0], v["eye"][1], v["eye"][2])
	var fr: Transform3D = (host.get("frames") as Dictionary)[v["zone"]]
	host.call("stand", v["zone"], fr.affine_inverse() * (e - Vector3(0, 1.62, 0)), 0.0)
	return false
