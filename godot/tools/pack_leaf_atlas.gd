extends SceneTree
## The Godot step of godot/tools/bake_undergrowth_leaves.py: a picture with its smaller copies (raw RGBA8, the largest first, down to 1 x 1) pressed to BC7
## and saved as an Image, so the game takes it to the card as it is: no decoding, no copies to make, nothing to press at a first start.
##   godot --headless --path godot --script res://tools/pack_leaf_atlas.gd -- --size=<w>x<h> --in=<bin> --out=<.res>


func _initialize() -> void:
	var o := {}
	for a: String in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var wh := str(o.get("--size", "0x0")).split("x")
	var img := Image.create_from_data(int(wh[0]), int(wh[1]), true, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes(str(o.get("--in", ""))))
	var t0 := Time.get_ticks_msec()
	var err := img.compress(Image.COMPRESS_BPTC, Image.COMPRESS_SOURCE_SRGB) if img != null else FAILED
	if err == OK:
		err = ResourceSaver.save(img, str(o.get("--out", "")), ResourceSaver.FLAG_COMPRESS)
	print("pack_leaf_atlas: %s, format %d, copies %s, %d ms" % ["ok" if err == OK else "error %d" % err, img.get_format() if img != null else -1,
		img.has_mipmaps() if img != null else false, Time.get_ticks_msec() - t0])
	quit(0 if err == OK else 1)
