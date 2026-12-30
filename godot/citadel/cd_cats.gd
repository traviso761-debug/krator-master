extends RefCounted
## THE CATS (2026-12-28): the fauna's own cat (kits/fauna/models/cat.json), bent by tools/make_cat.py into the five things that a cat does in a palace. Read once, and put into the
## kit like any other piece: `k.put(Cats.cat(k, "round", 3), where)`. It lies about the point it is put at, its breast to +z when it stands or sits.
##   round  rolled up     half  rolled up less, and its paws out     long  on its side, as far as it goes     (these three sleep, and breathe)
##   paws   on its paws   sits  upright, looking at something
## Coats: 0 a brown tabby, 1 black, 2 cream with a white front, 3 grey with white feet, 4 a red tabby, 5 of three colours. (cd_mats.gd: cat.0 .. cat.5 awake, cat.0s .. asleep)
const Cd := preload("res://citadel/cd_kit.gd")
const FILE := "res://citadel/data/art/cat.bin"
const ASLEEP := ["round", "half", "long"]
static var skin := {}


static func _read() -> void:
	var f := FileAccess.open(FILE, FileAccess.READ)
	assert(f != null and f.get_buffer(4).get_string_from_ascii() == "KCAT", FILE)
	var n := f.get_32()
	var t := f.get_32()
	var poses := f.get_32()
	var uv := PackedVector2Array()
	uv.resize(n)
	for i in n:
		uv[i] = Vector2(f.get_16(), f.get_16()) / 65535.0
	var ix := PackedInt32Array()
	ix.resize(t * 3)
	for i in t * 3:
		ix[i] = f.get_16()
	f.seek((f.get_position() + 3) & ~3)
	skin = {"u": uv, "i": ix}
	for q in poses:
		var nm := f.get_buffer(8).get_string_from_ascii()
		var lo := Vector3(f.get_float(), f.get_float(), f.get_float())
		var size := Vector3(f.get_float(), f.get_float(), f.get_float())
		var v := PackedVector3Array()
		v.resize(n)
		for i in n:
			v[i] = lo + Vector3(f.get_16(), f.get_16(), f.get_16()) / 65535.0 * size
		f.seek((f.get_position() + 3) & ~3)
		var a := f.get_buffer(n * 4)
		var b := f.get_buffer(n * 4)
		var nn := PackedVector3Array()
		nn.resize(n)
		var tt := PackedFloat32Array()
		tt.resize(n * 4)
		for i in n:
			nn[i] = Vector3(a.decode_s8(i * 4), a.decode_s8(i * 4 + 1), a.decode_s8(i * 4 + 2)).normalized()
			var w := Vector3(b.decode_s8(i * 4), b.decode_s8(i * 4 + 1), b.decode_s8(i * 4 + 2)).normalized()
			tt[i * 4] = w.x
			tt[i * 4 + 1] = w.y
			tt[i * 4 + 2] = w.z
			tt[i * 4 + 3] = signf(b.decode_s8(i * 4 + 3))
		skin[nm] = {"v": v, "n": nn, "t": tt, "size": size}


static func cat(k: Cd, pose: String, coat: int) -> String:
	var nm := "cat_%s_%d" % [pose, coat]
	if k.has_part(nm):
		return nm
	if skin.is_empty():
		_read()
	var p := k.piece(nm, 45.0)
	var b := p.buf("cat.%d%s" % [coat, "s" if pose in ASLEEP else ""])
	var from: int = b.v.size()
	b.v.append_array(skin[pose]["v"])
	b.n.append_array(skin[pose]["n"])
	b.t.append_array(skin[pose]["t"])
	b.u.append_array(skin["u"])
	for i: int in (skin["i"] as PackedInt32Array):
		b.i.append(from + i)
	return nm
