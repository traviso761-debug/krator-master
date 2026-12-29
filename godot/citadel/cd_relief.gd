extends RefCounted
## THE MAKERS ALONG THE GREAT STAIRS. "Thirty-six risers, a maker to each" (cd_words.gd, talar/stair): and there they are, cut into the walls on either hand, going up with whoever goes up:
## a cook with a tray, a lampman, a monk with his wheel, somebody with a broom, two children. No Sultan among them. They are the citadel's own people (cd_folk.gd), measured from the side by
## tools/relief.gd, pressed flat by tools/make_relief.py and drawn as stone by shaders/cd_relief.gdshader. *(p)*
const Cd := preload("res://citadel/cd_kit.gd")
const TALL := 352.0 / 288.0 * 2.0 / 3.0      # a figure's field, in metres; it is two treads wide
const STAND := 0.10                          # so far over the upper of its two treads it stands


## one side of a flight. p0: where the wall meets the edge of the topmost step's floor; down: the way the stairs go down; n: out of the wall; g, h: a tread and a riser;
## ids: which figures, from the top; tops: how high the wall is, [from, to, y] (metres along `down` from p0; y from p0)
static func climb(k: Cd, key: String, p0: Vector3, down: Vector3, n: Vector3, g: float, h: float, ids: Array, tops: Array, ledge := "cu.cm") -> void:
	var b = k.buf(key)
	var N: Vector3 = (k.xf.basis * n).normalized()
	# what they stand on: a stair of their own, two fingers wide, that goes up along the wall as the real one does
	for i in ids.size():
		var y := -h * (2 * i + 1) + STAND
		for q: Array in [[2.0 * g * i - 0.030, y - 0.034, 2.0 * g * (i + 1), y], [2.0 * g * (i + 1) - 0.030, y - 2.0 * h, 2.0 * g * (i + 1), y - 0.034]]:
			if i == ids.size() - 1 and float(q[1]) < y - 0.1:
				continue
			var a := p0 + down * float(q[0]) + Vector3.UP * float(q[1]) - n * 0.01
			var b2 := p0 + down * float(q[2]) + Vector3.UP * float(q[3]) + n * 0.019
			k.bx(ledge, minf(a.x, b2.x), minf(a.y, b2.y), minf(a.z, b2.z), maxf(a.x, b2.x), maxf(a.y, b2.y), maxf(a.z, b2.z), 0.004)
	for i in ids.size():
		var d0 := 2.0 * g * i
		var foot := -h * (2 * i + 1) + STAND
		var low := -h * (2 * i + 2) - 0.03
		for t: Array in tops:
			var a := maxf(d0, float(t[0]))
			var e := minf(d0 + 2.0 * g, float(t[1]))
			if e - a < 0.01:
				continue
			var at: int = b.v.size()
			for q: Array in [[a, low], [e, low], [e, float(t[2])], [a, float(t[2])]]:
				b.v.append(k.xf * (p0 + down * float(q[0]) + Vector3.UP * float(q[1])))
				b.n.append(N)
				b.t.append_array(PackedFloat32Array([down.x, down.y, down.z, 1.0]))
				b.u.append(Vector2(int(ids[i]) * 2.0 + 0.5 + 1.0 - (float(q[0]) - d0) / (2.0 * g), (foot + TALL - float(q[1])) / TALL))
			var cw: bool = (b.v[at + 1] - b.v[at]).cross(b.v[at + 2] - b.v[at]).dot(N) < 0.0
			b.i.append_array(PackedInt32Array([at, at + 1, at + 2, at, at + 2, at + 3] if cw else [at, at + 2, at + 1, at, at + 3, at + 2]))


## THE NINE COMPANIES, on the stairs' outer walls: the day on which Samyu the first was made Sultan of all Xanadu. An usher before each of them, and what they bring; at the top a chair *(p)*
const WIDE := 2.76                           # a company's field, in metres; it is a metre high
const CROP := 0.28

## a register: fields side by side in a level band, closed at both ends. p0: its lower edge, where the last of them comes; along: the way they walk; n: out of the wall;
## ids: from the last to the first; pitch: from one field to the next; crop: so much is left out at its beginning (0 or CROP)
static func register(k: Cd, key: String, p0: Vector3, along: Vector3, n: Vector3, ids: Array, pitch: float, crop := 0.0) -> void:
	var b = k.buf(key)
	var N: Vector3 = (k.xf.basis * n).normalized()
	for i in ids.size():
		var a := pitch * i
		var e := a + (pitch if i < ids.size() - 1 else WIDE - crop)
		var ends := (0.0 if i > 0 else 32.0 if crop > 0.0 else 8.0) + (16.0 if i == ids.size() - 1 else 0.0)
		var at: int = b.v.size()
		for q: Array in [[a, -0.004], [e, -0.004], [e, 1.004], [a, 1.004]]:
			b.v.append(k.xf * (p0 + along * float(q[0]) + Vector3.UP * float(q[1])))
			b.n.append(N)
			b.t.append_array(PackedFloat32Array([along.x, along.y, along.z, 1.0]))
			b.u.append(Vector2(int(ids[i]) * 2.0 + 0.5 + (float(q[0]) - a + crop) / WIDE, 1.0 - float(q[1]) + ends))
		var cw: bool = (b.v[at + 1] - b.v[at]).cross(b.v[at + 2] - b.v[at]).dot(N) < 0.0
		b.i.append_array(PackedInt32Array([at, at + 1, at + 2, at, at + 2, at + 3] if cw else [at, at + 2, at + 1, at, at + 3, at + 2]))
