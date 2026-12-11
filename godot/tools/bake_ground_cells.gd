extends SceneTree
## THE GROUND'S BAKED CELLS, the Godot step (godot/tools/bake_ground_cells.py runs it): the baked layers (raw RGBA8, one file
## each) stacked into one Image (layer k its rows k*size ..) and saved as a resource, lossless (the texels are data, not colour;
## a headless Godot keeps no texture's data, so the Image is what is stored, and es_ground.gd's cells_texture() builds the
## Texture2DArray from it).
##   godot --headless --path godot --script res://tools/bake_ground_cells.gd -- --size=<n> --out=<.res> --layer=<bin> ...


func _initialize() -> void:
	var size := 0
	var out := ""
	var layers: Array[Image] = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--size="):
			size = int(a.substr(7))
		elif a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--layer="):
			var b := FileAccess.get_file_as_bytes(a.substr(8))
			if b.size() != size * size * 4:
				push_error("bake_ground_cells: %s is %d bytes, not %d" % [a.substr(8), b.size(), size * size * 4])
				quit(1)
				return
			layers.append(Image.create_from_data(size, size, false, Image.FORMAT_RGBA8, b))
	if layers.is_empty() or out == "":
		push_error("bake_ground_cells: --size, --out and at least one --layer")
		quit(1)
		return
	var img := Image.create_empty(size, size * layers.size(), false, Image.FORMAT_RGBA8)
	for k in layers.size():
		img.blit_rect(layers[k], Rect2i(0, 0, size, size), Vector2i(0, k * size))
	var err := ResourceSaver.save(img, out, ResourceSaver.FLAG_COMPRESS)
	print("bake_ground_cells: %d layers of %d x %d saved to %s (%s)" % [layers.size(), size, size, out, "ok" if err == OK else "error %d" % err])
	quit(0 if err == OK else 1)
