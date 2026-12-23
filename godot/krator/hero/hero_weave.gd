extends RefCounted
# The hero's clothes worked out on the graphics card, once a frame: hero_char.gd gives the bones and each garment's amounts of its
# shapes, shaders/hero/cloth_pose.gdshaderinc writes every point's place and normal to a texture, and hero_cloth.gdshader reads
# it in the depth, shadow and colour passes alike. Without a rendering device (a headless run) it does nothing.

const CODE := "res://shaders/hero/cloth_pose.gdshaderinc"
const WIDE := 512

var works := false
var _rd: RenderingDevice
var _shader := RID()
var _pipe := RID()
var _parts: Array[Dictionary] = []


func _init() -> void:
	_rd = RenderingServer.get_rendering_device()
	works = _rd != null
	if works:
		RenderingServer.call_on_render_thread(_setup)


func _setup() -> void:
	var src := RDShaderSource.new()
	src.language = RenderingDevice.SHADER_LANGUAGE_GLSL
	src.source_compute = (load(CODE) as ShaderInclude).code.replace("#[compute]", "")
	var sp := _rd.shader_compile_spirv_from_source(src)
	if sp.compile_error_compute != "":
		push_error("hero_weave: " + sp.compile_error_compute)
		works = false
		return
	_shader = _rd.shader_create_from_spirv(sp, "hero_cloth_pose")
	_pipe = _rd.compute_pipeline_create(_shader)


# one garment: the baked arrays as they lie in the file, and what its material reads. fit: on another body than the one it was made on,
# the map of each point (hero_fit.gd); size: how much larger that body is
func add(p: RefCounted, n: String, h: Dictionary, kind: int, fit := PackedVector4Array(), size := 1.0) -> Texture2DRD:
	var t := Texture2DRD.new()
	var g := {"tex": t, "points": int(h["n"]), "edges": int(h["m"]), "shapes": int(h["k"]), "kind": kind, "size": size, "fitted": not fit.is_empty(), "id": [], "set": RID(), "out": RID(), "frame": RID()}
	_parts.append(g)
	if works:
		if fit.is_empty():
			fit.resize(3)                  # a buffer has to be there
		RenderingServer.call_on_render_thread(_add.bind(g, [p.raw(n + ".mean"), p.raw(n + ".shapes"), p.raw(n + ".skin"), p.raw(n + ".edges"), fit.to_byte_array()]))
	return t


func _add(g: Dictionary, data: Array) -> void:
	if not _pipe.is_valid():
		return
	var us: Array[RDUniform] = []
	for i in 5:
		var id: RID = _rd.storage_buffer_create(data[i].size(), data[i]) if i < 4 else _rd.storage_buffer_create((66 + 24 + 8) * 16)
		g["id"].append(id)
		us.append(_uniform(RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER, i, id))
	g["frame"] = g["id"][4]
	var f := RDTextureFormat.new()
	f.format = RenderingDevice.DATA_FORMAT_R32G32B32A32_SFLOAT
	f.width = WIDE
	f.height = 2 * ceili(float(g["points"] + g["edges"]) / WIDE)
	f.usage_bits = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT | RenderingDevice.TEXTURE_USAGE_CAN_UPDATE_BIT
	g["out"] = _rd.texture_create(f, RDTextureView.new())
	us.append(_uniform(RenderingDevice.UNIFORM_TYPE_IMAGE, 5, g["out"]))
	g["id"].append(_rd.storage_buffer_create(data[4].size(), data[4]))
	us.append(_uniform(RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER, 6, g["id"][5]))
	g["set"] = _rd.uniform_set_create(us, _shader, 0)


func _uniform(type: int, at: int, id: RID) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = type as RenderingDevice.UniformType
	u.binding = at
	u.add_id(id)
	return u


# rows: three a bone, rest to posed; amounts: an array a garment, in the order they were added; tail: the scarf's ripple (hero_char.gd _ripple)
func run(rows: PackedVector4Array, amounts: Array[PackedFloat32Array], tail: PackedVector4Array) -> void:
	if not works:
		return
	var frames: Array[PackedByteArray] = []
	for a in amounts:
		var b := rows.to_byte_array()
		b.append_array(a.to_byte_array())
		b.resize((66 + 24) * 16)
		b.append_array(tail.to_byte_array())
		frames.append(b)
	RenderingServer.call_on_render_thread(_run.bind(frames))
	for g in _parts:                       # the texture exists once the render thread has made it
		if g["out"].is_valid() and (g["tex"] as Texture2DRD).texture_rd_rid != g["out"]:
			(g["tex"] as Texture2DRD).texture_rd_rid = g["out"]


func _run(frames: Array[PackedByteArray]) -> void:
	for i in frames.size():
		if _parts[i]["set"].is_valid():
			_rd.buffer_update(_parts[i]["frame"], 0, frames[i].size(), frames[i])
	for stage in 2:                        # the points between read the woven ones: a list of its own, so the first is done
		var l := _rd.compute_list_begin()
		_rd.compute_list_bind_compute_pipeline(l, _pipe)
		for g in _parts:
			if not g["set"].is_valid():
				continue
			var c := PackedInt32Array([g["points"], g["edges"], g["shapes"], WIDE, stage, g["kind"], 0, int(g["fitted"])]).to_byte_array()
			c.encode_float(24, g["size"])
			_rd.compute_list_bind_uniform_set(l, g["set"], 0)
			_rd.compute_list_set_push_constant(l, c, c.size())
			_rd.compute_list_dispatch(l, ceili((g["points"] if stage == 0 else g["edges"]) / 64.0), 1, 1)
		_rd.compute_list_end()


func clear() -> void:
	if not works:
		return
	works = false
	var ids: Array[RID] = []
	for g in _parts:
		(g["tex"] as Texture2DRD).texture_rd_rid = RID()
		ids.append(g["out"])
		ids.append_array(g["id"])
	ids.append_array([_pipe, _shader])
	_parts.clear()
	RenderingServer.call_on_render_thread(_free.bind(_rd, ids))


static func _free(rd: RenderingDevice, ids: Array[RID]) -> void:
	for id in ids:                         # a uniform set goes with what it points at
		if id.is_valid():
			rd.free_rid(id)
