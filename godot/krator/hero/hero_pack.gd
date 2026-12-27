extends RefCounted
# A baked hero file: "KHG1", the header's length, a JSON header, then deflated arrays (written by tools/hero_cloth/export.py and
# tools/hero_ground/pack.py).

var head := {}
var bytes := PackedByteArray()


static func open(path: String) -> RefCounted:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("hero_pack: no %s" % path)
		return null
	if f.get_buffer(4).get_string_from_ascii() != "KHG1":
		push_error("hero_pack: %s is not a baked file (a Git LFS pointer? git lfs pull --include=\"godot/data/hero/**\")" % path)
		return null
	var p := new()
	p.head = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	p.bytes = f.get_buffer(f.get_length() - f.get_position())
	return p


func has(n: String) -> bool:
	return head["arrays"].has(n)


func shape(n: String) -> Array:
	return head["arrays"][n]["shape"]


func raw(n: String) -> PackedByteArray:
	var a: Dictionary = head["arrays"].get(n, {})
	if a.is_empty() or int(a["raw"]) == 0:
		return PackedByteArray()
	return bytes.slice(int(a["at"]), int(a["at"]) + int(a["z"])).decompress(int(a["raw"]), FileAccess.COMPRESSION_DEFLATE)


func floats(n: String) -> PackedFloat32Array:
	return raw(n).to_float32_array()


func ints(n: String) -> PackedInt32Array:
	return raw(n).to_int32_array()


func vec2s(n: String) -> PackedVector2Array:
	return raw(n).to_vector2_array()


func vec3s(n: String) -> PackedVector3Array:
	return raw(n).to_vector3_array()


func vec4s(n: String) -> PackedVector4Array:
	return raw(n).to_vector4_array()
