extends RefCounted
## Runtime glTF loads that share identical embedded textures (perf pass 2026-12-11).
##
## The hero-station rigs and the world-prop kits each embed their own copy of the same 1K library textures: Erehwon City's 31
## station GLBs hold 861 images of which 302 are distinct, so decoding each file on its own put ~2.5 GB of RGBA8 in RAM and
## VRAM where ~0.9 GB is the real content. Before a parsed state is turned into a scene, every material's textures are
## swapped for the first texture loaded with the same image bytes (an MD5 of the image's bufferView), so the duplicates are
## freed with the state.
##   var hashes := KratorGlbTexShare.image_hashes(path)   # before or after append_from_file
##   doc.append_from_file(path, state)
##   KratorGlbTexShare.share(state, hashes)              # before generate_scene
##   KratorGlbTexShare.keep_only_node(state, "<name>")    # optional: generate one prop of a kit, not the whole kit

static var _tex: Dictionary = {}       # md5 hex of an image's bytes -> Texture2D
static var _mutex := Mutex.new()
static var stats := {"images": 0, "shared": 0}


## the MD5 of each glTF image's embedded bytes, by image index ("" for an image that is not in the GLB's binary chunk)
static func image_hashes(glb_path: String) -> PackedStringArray:
	var out := PackedStringArray()
	var data := FileAccess.get_file_as_bytes(glb_path)
	if data.size() < 28 or data.decode_u32(0) != 0x46546C67:
		return out
	var clen := data.decode_u32(12)
	var j: Variant = JSON.parse_string(data.slice(20, 20 + clen).get_string_from_utf8())
	if not (j is Dictionary):
		return out
	var bin_off := 20 + clen + 8
	var bvs: Array = (j as Dictionary).get("bufferViews", [])
	for im_v: Variant in ((j as Dictionary).get("images", []) as Array):
		var im: Dictionary = im_v
		var bvi := int(im.get("bufferView", -1))
		if bvi < 0 or bvi >= bvs.size():
			out.append("")
			continue
		var bv: Dictionary = bvs[bvi]
		var a := bin_off + int(bv.get("byteOffset", 0))
		var b := a + int(bv.get("byteLength", 0))
		if b > data.size() or b <= a:
			out.append("")
			continue
		var ctx := HashingContext.new()
		ctx.start(HashingContext.HASH_MD5)
		ctx.update(data.slice(a, b))
		out.append(ctx.finish().hex_encode())
	return out


## swap every parsed material's textures for the shared copy of the same image (call before generate_scene)
static func share(state: GLTFState, hashes: PackedStringArray) -> int:
	if hashes.is_empty():
		return 0
	var imgs: Array = state.get_images()
	var remap := {}   # duplicate Texture2D instance id -> the shared Texture2D
	_mutex.lock()
	for i in mini(imgs.size(), hashes.size()):
		var t: Texture2D = imgs[i] as Texture2D
		var h := hashes[i]
		if t == null or h == "":
			continue
		stats["images"] = int(stats["images"]) + 1
		if _tex.has(h) and is_instance_valid(_tex[h]):
			if _tex[h] != t:
				remap[t.get_instance_id()] = _tex[h]
				stats["shared"] = int(stats["shared"]) + 1
		else:
			_tex[h] = t
	_mutex.unlock()
	if remap.is_empty():
		return 0
	var n := 0
	for m_v: Variant in state.get_materials():
		var m := m_v as BaseMaterial3D
		if m == null:
			continue
		for p in BaseMaterial3D.TEXTURE_MAX:
			var tx := m.get_texture(p)
			if tx != null and remap.has(tx.get_instance_id()):
				m.set_texture(p, remap[tx.get_instance_id()])
				n += 1
	return n


## generate only the subtree named `node_name` (a kit's one prop): the state's roots become that node. false when no node
## has that name (the caller generates the whole file as before)
static func keep_only_node(state: GLTFState, node_name: String) -> bool:
	if node_name == "":
		return false
	var nodes: Array = state.get_nodes()
	var alt := node_name.validate_node_name()
	for i in nodes.size():
		var gn := nodes[i] as GLTFNode
		if gn == null:
			continue
		var nm := str(gn.resource_name)
		var on := str(gn.get("original_name")) if gn.get("original_name") != null else nm
		if nm == node_name or on == node_name or nm == alt or on == alt:
			state.root_nodes = PackedInt32Array([i])
			return true
	return false
