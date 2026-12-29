extends SceneTree
const OUT := "/tmp/claude-0/s/204396838936/scratchpad/shots/pane/"
var rd: CanvasLayer
var t0 := Time.get_ticks_msec()

func _init() -> void:
	go.call_deferred()

func _process(_d: float) -> bool:
	if Time.get_ticks_msec() - t0 > 60000:
		print("PANE too long")
		quit(1)
	return false

func go() -> void:
	root.size = Vector2i(1600, 900)
	var bg := ColorRect.new()
	bg.color = Color(0.22, 0.17, 0.12)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var KR: GDScript = load("res://krator/interact/kreading.gd")
	rd = KR.new()
	root.add_child(rd)
	await process_frame
	var W: Dictionary = (load("res://longsong/ls_books_world.gd") as GDScript).get_script_constant_map()["BOOKS"]
	var H: Dictionary = (load("res://longsong/ls_books_house.gd") as GDScript).get_script_constant_map()["BOOKS"]
	var jobs := [
		["almanac", W["rea.almanac"], 0, false], ["tithe", H["tit.book"], 0, false], ["last", H["tit.book"], 2, true],
	]
	for j: Array in jobs:
		var d: Dictionary = (j[1] as Dictionary).duplicate()
		d["hand"] = j[3]
		rd.call("read", d)
		for i in int(j[2]):
			rd.call("advance")
		for i in 14:
			rd.call("step", 0.05, Vector3.ZERO)
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT + str(j[0]) + ".png")
		print("PANE ", j[0], " height ", (rd.get("_doc") as Control).size, " text height ", (rd.get("_doc_b") as Control).size)
		rd.call("close")
	rd.call("observe", "A slip in the sleeve", "It smells of juniper, and of whoever had it last. There is a slip of paper in the sleeve: *hang it up dry*. [Brackets] stay as they are, and 2 * 3 * 4 does as well.")
	for i in 14:
		rd.call("step", 0.05, Vector3.ZERO)
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + "caption.png")
	print("PANE plain: ", KR.call("plain", "It says *no*, and 2 * 3 * 4."))
	quit(0)
