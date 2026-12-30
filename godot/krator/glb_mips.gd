extends GLTFDocumentExtension
## Mipmaps for the textures of a GLB loaded at run time (prop audit, 2026-12-22, fix 2).
##
## GLTFDocument makes mipmaps only when the editor imports a file. A GLB read with append_from_file() gets each image at full size
## and no smaller copies, so a station, boat or crate drawn smaller than its textures sparkled as the camera moved, though its
## samplers ask for mipmaps. This extension decodes the images itself and adds the smaller copies before the texture is made:
## no reading back from the GPU and no second upload. Safe on a worker.
##   preload("res://krator/glb_mips.gd").want(state)     # before doc.append_from_file(path, state)
## A load that does not ask is untouched (some code stacks a GLB's images into arrays, or measures their bytes).
## Texture memory grows by a third. want(state, max_px) also halves an image until no side is over max_px, where a full-size picture
## is never seen (a crowd's figures, krator/character/kchar_figure.gd): a 1024 image capped at 512 takes a quarter. KRATOR_GLB_MIPS=0 turns it off, to time or picture the old way in the same session.

const KEY := &"krator_glb_mips"

static var _ext: GLTFDocumentExtension = null
static var _mutex := Mutex.new()
static var stats := {"images": 0, "ms": 0.0}


static func want(state: GLTFState, max_px := 0) -> void:
	if OS.get_environment("KRATOR_GLB_MIPS") == "0":
		return
	_mutex.lock()
	if _ext == null:
		_ext = (load("res://krator/glb_mips.gd") as GDScript).new()
		GLTFDocument.register_gltf_document_extension(_ext)
	_mutex.unlock()
	state.set_additional_data(KEY, max_px)


func _import_preflight(state: GLTFState, _extensions: PackedStringArray) -> Error:
	return OK if state.get_additional_data(KEY) != null else ERR_SKIP


# an image left empty here (a format or bytes this cannot read) goes to the engine's own decoder, as before
func _parse_image_data(state: GLTFState, data: PackedByteArray, mime: String, img: Image) -> Error:
	var err := ERR_SKIP
	# by what the bytes are, not the label: a kimono's two PNGs say they are JPEGs
	if data.size() > 4 and data[0] == 0x89 and data[1] == 0x50:
		mime = "image/png"
	elif data.size() > 4 and data[0] == 0xFF and data[1] == 0xD8:
		mime = "image/jpeg"
	var t0 := Time.get_ticks_usec()
	match mime:
		"image/jpeg": err = img.load_jpg_from_buffer(data)
		"image/png": err = img.load_png_from_buffer(data)
	if err == OK and not img.is_empty():
		var cap := int(state.get_additional_data(KEY))
		while cap > 0 and maxi(img.get_width(), img.get_height()) > cap:
			img.shrink_x2()
		img.generate_mipmaps()
		# a capped image is a crowd's: packed too (BC1, BC3 with alpha: an eighth and a quarter), by the quick encoder, since
		# it is made while the game runs. As krator/kmat.gd: none headless or with KRATOR_VRAM=none; KRATOR_CROWD_PACK=0: not these
		if cap > 0 and OS.get_environment("KRATOR_CROWD_PACK") != "0" and KratorKmat.vram_mode() != "none" and RenderingServer.has_os_feature("s3tc"):
			img.compress(Image.COMPRESS_S3TC, Image.COMPRESS_SOURCE_GENERIC)
		_mutex.lock()
		stats["images"] = int(stats["images"]) + 1
		stats["ms"] = float(stats["ms"]) + (Time.get_ticks_usec() - t0) / 1000.0
		_mutex.unlock()
	return OK
