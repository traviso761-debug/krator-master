extends RefCounted
## Runtime glTF loads that share and VRAM-compress identical embedded textures (perf pass 2026-12-11 / 2026-12-28).
##
## The hero-station rigs, setpieces, caravans, fauna, and world-prop kits each embed their own copy of the same 1K library
## textures: decoding each file uncompressed as RGBA8 put ~2 GB of 5.33 MB textures in VRAM on an 8 GB GPU. Before a parsed
## state is turned into a scene, every material's textures are deduplicated by embedded-image MD5 and (when desktop VRAM
## compression is active and KRATOR_GLB_VRAM_PACK != "0") compressed once to BC7/ASTC/S3TC via KratorKmat.vram() with
## KratorCook .kimg disk caching, so duplicates and uncompressed copies are freed with the GLTFState.
##   var hashes := KratorGlbTexShare.image_hashes(path)   # before or after append_from_file
##   doc.append_from_file(path, state)
##   KratorGlbTexShare.share(state, hashes)              # before generate_scene (or share_file(state, path))
##   KratorGlbTexShare.keep_only_node(state, "<name>")    # optional: generate one prop of a kit, not the whole kit

static var _tex: Dictionary = {}       # cache key (md5 or md5|role|mode) -> Texture2D
static var _mutex := Mutex.new()
static var _first_mx := Mutex.new()
static var _first_pack_done := false
static var stats := {"images": 0, "shared": 0, "packed_hit": 0, "packed_miss": 0, "pack_ms": 0.0}


## convenience wrapper: hash embedded GLB images and share/compress all material textures before generate_scene
static func share_file(state: GLTFState, glb_path: String) -> int:
	if state == null or glb_path == "":
		return 0
	var hashes := image_hashes(glb_path)
	if hashes.is_empty():
		return 0
	return share(state, hashes)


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


static func _pack_image(raw: Image, h: String, role: String, mode: String, out_hit: Array) -> Image:
	var cp := ""
	if KratorCook.enabled():
		cp = "%s/tex/%s.kimg" % [KratorCook.root(), KratorCook.key(["glb_share", h, role, mode])]
		var cached := KratorCook._read_image(cp)
		if cached != null:
			out_hit[0] = true
			return cached
	if raw == null or raw.is_empty():
		return null
	if raw.is_compressed():
		return raw
	var img := raw.duplicate() as Image
	if img == null or img.is_empty():
		return null
	if not img.has_mipmaps():
		img.generate_mipmaps()
	KratorKmat.vram(img, role)
	if cp != "":
		KratorCook._write_image(cp, img)
	out_hit[0] = false
	return img


static func _infer_roles(state: GLTFState) -> Dictionary:
	var roles := {}   # Texture2D instance id -> "normal" | "albedo" | "data"
	for m_v: Variant in state.get_materials():
		var m := m_v as BaseMaterial3D
		if m == null:
			continue
		for p in BaseMaterial3D.TEXTURE_MAX:
			var tx := m.get_texture(p)
			if tx == null:
				continue
			var tid := tx.get_instance_id()
			var r := "data"
			if p == BaseMaterial3D.TEXTURE_NORMAL:
				r = "normal"
			elif p == BaseMaterial3D.TEXTURE_ALBEDO or p == BaseMaterial3D.TEXTURE_EMISSION:
				r = "albedo"
			if not roles.has(tid) or r == "normal":
				roles[tid] = r
	return roles


## swap every parsed material's textures for the shared (and VRAM-compressed when enabled) copy of the same image
static func share(state: GLTFState, hashes: PackedStringArray) -> int:
	if hashes.is_empty():
		return 0
	var imgs: Array = state.get_images()
	var mode := KratorKmat.vram_mode()
	var pack_on := mode != "none" and OS.get_environment("KRATOR_GLB_VRAM_PACK") != "0"
	var roles: Dictionary = _infer_roles(state) if pack_on else {}
	var remap := {}   # original Texture2D instance id -> shared/packed Texture2D
	var todo: Array = []   # [img_idx, orig_tex, raw_img, hash, role, cache_key]
	var seen_todo := {}    # cache_key -> index in todo
	_mutex.lock()
	for i in mini(imgs.size(), hashes.size()):
		var t: Texture2D = imgs[i] as Texture2D
		var h := hashes[i]
		if t == null or h == "":
			continue
		stats["images"] = int(stats["images"]) + 1
		var role := str(roles.get(t.get_instance_id(), "albedo")) if pack_on else ""
		var ck := ("%s|%s|%s" % [h, role, mode]) if pack_on else h
		if _tex.has(ck) and is_instance_valid(_tex[ck]):
			if _tex[ck] != t:
				remap[t.get_instance_id()] = _tex[ck]
				stats["shared"] = int(stats["shared"]) + 1
		elif not pack_on:
			_tex[ck] = t
		else:
			if seen_todo.has(ck):
				todo[int(seen_todo[ck])][6].append(t)
			else:
				var raw := t.get_image()
				if raw == null or raw.is_empty() or raw.is_compressed():
					_tex[ck] = t
				else:
					seen_todo[ck] = todo.size()
					todo.append([i, t, raw, h, role, ck, [t]])
	_mutex.unlock()

	if not todo.is_empty():
		var t0 := Time.get_ticks_usec()
		var packed_imgs: Array = []
		packed_imgs.resize(todo.size())
		var hit_flags: Array = []
		hit_flags.resize(todo.size())
		# guard the process's very first compression call alone (same guard as KratorKmat.prefetch)
		var start_idx := 0
		_first_mx.lock()
		if not _first_pack_done:
			var e0: Array = todo[0]
			var h0 := [false]
			packed_imgs[0] = _pack_image(e0[2] as Image, str(e0[3]), str(e0[4]), mode, h0)
			hit_flags[0] = h0[0]
			_first_pack_done = true
			start_idx = 1
		_first_mx.unlock()
		var rem := todo.size() - start_idx
		if rem == 1:
			var e1: Array = todo[start_idx]
			var h1 := [false]
			packed_imgs[start_idx] = _pack_image(e1[2] as Image, str(e1[3]), str(e1[4]), mode, h1)
			hit_flags[start_idx] = h1[0]
		elif rem > 1:
			var worker := func(k: int) -> void:
				var idx := start_idx + k
				var ek: Array = todo[idx]
				var hk := [false]
				packed_imgs[idx] = _pack_image(ek[2] as Image, str(ek[3]), str(ek[4]), mode, hk)
				hit_flags[idx] = hk[0]
			var gid := WorkerThreadPool.add_group_task(worker, rem, -1, false, "krator glb vram")
			WorkerThreadPool.wait_for_group_task_completion(gid)
		var hits := 0
		var misses := 0
		var created: Array = []
		created.resize(todo.size())
		var alone := DisplayServer.get_name() == "headless"
		for qi in todo.size():
			var pimg: Image = packed_imgs[qi] as Image
			var orig_t: Texture2D = todo[qi][1] as Texture2D
			if pimg != null:
				if alone:
					KratorCook._made_mx.lock()
				var pt := ImageTexture.create_from_image(pimg)
				if alone:
					KratorCook._made_mx.unlock()
				pt.resource_name = orig_t.resource_name
				created[qi] = pt
				if bool(hit_flags[qi]):
					hits += 1
				else:
					misses += 1
			else:
				created[qi] = orig_t
		_mutex.lock()
		stats["packed_hit"] = int(stats["packed_hit"]) + hits
		stats["packed_miss"] = int(stats["packed_miss"]) + misses
		stats["pack_ms"] = float(stats["pack_ms"]) + (Time.get_ticks_usec() - t0) / 1000.0
		for qi in todo.size():
			var ck2 := str(todo[qi][5])
			var chosen: Texture2D = created[qi] as Texture2D
			if _tex.has(ck2) and is_instance_valid(_tex[ck2]):
				chosen = _tex[ck2] as Texture2D
			else:
				_tex[ck2] = chosen
			for dup_t_v: Variant in (todo[qi][6] as Array):
				var dup_t: Texture2D = dup_t_v as Texture2D
				if dup_t != chosen:
					remap[dup_t.get_instance_id()] = chosen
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
	# Also swap state's own image slots so the temporary uncompressed ImageTextures drop before generate_scene()
	var new_imgs: Array[Texture2D] = []
	new_imgs.resize(imgs.size())
	var swapped_img := false
	for i in imgs.size():
		var it: Texture2D = imgs[i] as Texture2D
		if it != null and remap.has(it.get_instance_id()):
			new_imgs[i] = remap[it.get_instance_id()] as Texture2D
			swapped_img = true
		else:
			new_imgs[i] = it
	if swapped_img:
		state.set_images(new_imgs)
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
