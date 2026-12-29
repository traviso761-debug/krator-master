extends Node3D
## THE NIGHTMARE URCHIN: what sits on a sleeper's chest. An ink-black ball of thorns with two pits for eyes, a pinpoint in each, and a grin from ear to ear full of
## glass needles; hair of shadow under it, and thin arms with too many joints. (The people's tier `extraplanar/nightmare_urchin` is a person with this for a head:
## krator/character/kchar_extraplanar.gd puts it there. The Black Ninth keeps a whole one in a cave: black_ninth/bn_z_deep.gd.)
##
## It cannot turn. Its FACE goes round it under the thorns, to whoever is there, and the thorns make way for it; it goes slowly while one looks, and quicker while one
## does not. The thorns nearest to whoever comes near lean toward them. All of it is drawn by the shaders beside this file (nu_*.gdshader) from one clock, so a
## picture taken at the same second is the same picture.
##
##   const Urchin := preload("res://krator/creature/nightmare_urchin.gd")
##   var u := Urchin.make({"r": 2.6, "arms": [...]})      # see DEF; a head for a person: Urchin.make(Urchin.HEAD)
##   u.attend(where the visitor's eyes are, how near 0..1, are they looking at it)
##   u.want["gape"] = 1.0                                  # and lid, grin, spread, quake, glow, grow: where its looks are going (`now` is where they are)
##   u.step(dt)                                            # with `auto` off; else it keeps its own time
##
## Axes: its middle at the origin, +y up, its face toward +z until it has found somebody. Everything is measured in its ball's radius `r`.

const HERE := "res://krator/creature/"

## r: the ball's radius, metres · spines: how many long, middle and short ones · long, mid, short: from and to, in balls · thick: how much thicker than usual ·
## speed: how fast its face goes round it, radians a second, while one looks and while one does not · turns: how far from its front (PI: all round) · calm: how
## far it wanders when nobody is there · far: metres from which its short thorns, its hair, its middle thorns are not drawn (none given: they always are) ·
## take: how much of the light it gives back (where eight lamps burn at once it has to be told to be black) · hair: how many strands, hair_len: from and to, in
## balls · column: how long the solid dark is that the hair hangs round, in balls (0: there is none) · detail: how finely it is made · arms: see `_arms`
const DEF := {"r": 1.0, "spines": [150, 460, 1500], "long": [0.75, 1.75], "mid": [0.30, 0.72], "short": [0.10, 0.24], "thick": 1.0, "hair": 170, "hair_len": [1.6, 3.4], "column": 0.0,
	"detail": 1.0, "arms": [], "seed": 5, "layers": 1, "auto": true, "bald": 0.0, "speed": [0.16, 1.4], "take": 1.0, "turns": PI, "calm": 1.0, "far": []}
## ... on a person's shoulders: fewer and longer thorns, little hair, a coarser face
const HEAD := {"r": 0.146, "spines": [64, 170, 420], "long": [1.35, 3.0], "mid": [0.45, 1.15], "short": [0.12, 0.30], "thick": 0.92, "hair": 26, "hair_len": [0.9, 1.9], "detail": 0.5, "speed": [2.2, 4.0], "turns": 1.0, "calm": 0.25, "far": [9.0, 14.0, 30.0]}

# the face, in degrees round the middle of it
const EYE_AZ := 27.0
const EYE_EL := 17.0
const EYE_W := 18.6
const EYE_H := 18.8
const EYE_TILT := 0.30      # how much higher their outer ends are, radians
const MOUTH_AZ := 58.0      # how far round its corners are
const MOUTH_EL := -31.0     # its middle
const MOUTH_UP := 37.0      # how much higher the corners are
const MOUTH_HALF := 8.3     # half of it, open at rest, in the middle
const EYE_AT := 0.705       # how far from the middle its eyes' middles are, in balls
const FACE_W := Vector2(1.06, 1.17)      # half its height and half its width, radians, where the thorns begin

var o := {}
var r := 1.0
var t := 0.0
var auto := true
## where its looks are going, and where they are: lid (0 shut .. 1 wide), gape, grin, spread (0 laid back), quake, glow, grow (0 no thorns), lean, shut (1: its lips are
## closed, which at rest they are not, and there are no teeth to be seen)
var want := {"lid": 0.46, "gape": 0.0, "grin": 0.0, "spread": 1.0, "quake": 1.0, "glow": 1.0, "grow": 1.0, "lean": 0.0, "shut": 0.0}
var now := {}
## how fast each goes, a second
var pace := {"lid": 1.1, "gape": 0.5, "grin": 0.35, "spread": 0.8, "quake": 1.5, "glow": 1.2, "grow": 0.9, "lean": 0.22, "shut": 0.42}
var face: Node3D = null
var skeleton: Skeleton3D = null
var limbs: Array = []            # one dictionary an arm (`_arms`)
var tris := 0
var _mats := {}
var _who := Vector3(0, 0, 9)
var _somebody := false
var _seen := false
var _q := Quaternion.IDENTITY
var _wander := 0.0
var _look := Vector3(0, 0, 1)


static func make(p := {}) -> Node3D:
	var u: Node3D = (load(HERE + "nightmare_urchin.gd") as GDScript).new()
	u.call("setup", p)
	return u


func setup(p: Dictionary) -> void:
	o = DEF.duplicate(true)
	o.merge(p, true)
	r = float(o["r"])
	auto = bool(o["auto"])
	now = want.duplicate()
	name = "NightmareUrchin"
	_materials()
	_ball()
	_face()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([int(o["seed"]), "thorns"])
	var n: Array = o["spines"]
	var fine := float(o["detail"]) > 0.45
	_thorns("Long", int(n[0]), o["long"], 0.050, _thorn_mesh(7, 12, 0.42) if fine else _thorn_mesh(4, 6, 0.0), rng, 0.85)
	_thorns("Middle", int(n[1]), o["mid"], 0.024, _thorn_mesh(5, 8, 0.0) if fine else _thorn_mesh(3, 4, 0.0), rng, 0.45)
	_thorns("Short", int(n[2]), o["short"], 0.014, _thorn_mesh(4, 4, 0.0) if fine else _thorn_mesh(3, 2, 0.0), rng, 0.3)
	_hair(rng)
	_arms()
	var far: Array = o["far"]
	for j in far.size():
		var mi := get_node_or_null(["Short", "Hair", "Middle"][j]) as GeometryInstance3D
		if mi != null and float(far[j]) > 0.0:
			mi.visibility_range_end = float(far[j])
			mi.visibility_range_end_margin = float(far[j]) * 0.08
	step(0.0)


## who is there: where their eyes are (in the world), how near they are taken to be (0..1: how far its thorns lean), and whether they are looking at it
func attend(p: Vector3, near := 0.0, looked_at := true) -> void:
	_who = global_transform.affine_inverse() * p if is_inside_tree() else transform.affine_inverse() * p
	_somebody = true
	_seen = looked_at
	want["lean"] = clampf(near, 0.0, 1.0)


## nobody is there any more
func alone() -> void:
	_somebody = false
	_seen = false
	want["lean"] = 0.0


## where its face is: the way from its middle, in the world
func facing() -> Vector3:
	return (global_transform.basis * (_q * Vector3(0, 0, 1))).normalized()


func set_layers(l: int) -> void:
	for n: Node in find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).layers = l


func _process(dt: float) -> void:
	if auto:
		step(dt)


func step(dt: float) -> void:
	t += dt
	for k: String in want:
		now[k] = move_toward(float(now[k]), float(want[k]), dt * float(pace.get(k, 1.0))) if dt > 0.0 else float(want[k])
	# the face goes to whoever is there, as far round as it can go without turning over
	var d := _who.normalized()
	if not _somebody:
		_wander += dt
		var c: float = o["calm"]
		d = Vector3(sin(_wander * 0.11) * 0.9 * c, 0.05 + 0.16 * sin(_wander * 0.17) * c, 1.0).normalized()
	var az := clampf(atan2(d.x, d.z), -float(o["turns"]), float(o["turns"]))
	var el := clampf(asin(clampf(d.y, -1.0, 1.0)), -0.62, 0.70)
	var to := Quaternion(Vector3.UP, az) * Quaternion(Vector3.RIGHT, -el)
	var far := _q.angle_to(to)
	if far > 1e-4:
		var sp: Array = o["speed"]
		var v := float(sp[0]) if _seen else float(sp[1])
		v *= clampf(far * 2.2, 0.08, 1.0)      # (it gets there softly)
		_q = _q.slerp(to, clampf(v * dt / far, 0.0, 1.0)) if dt > 0.0 else to
	face.quaternion = _q
	# the eyes are on one all the time, the face or no
	var l := _q.inverse() * ((_who if _somebody else d * 40.0 * r))
	_look = _look.lerp(l, 1.0 if dt <= 0.0 else clampf(dt * 14.0, 0.0, 1.0))
	var jig := Vector3(sin(t * 7.1) + sin(t * 17.3), sin(t * 9.7) + sin(t * 13.9), 0.0) * 0.004
	for s in 2:
		var e := eye_at(s)
		(_mats["eye%d" % s] as ShaderMaterial).set_shader_parameter("look", ((_look - e * r).normalized() + jig))
		(_mats["eye%d" % s] as ShaderMaterial).set_shader_parameter("glow", now["glow"])
	var fd := _q * Vector3(0, 0, 1)
	var fu := _q * Vector3(0, 1, 0)
	for k: String in ["Long", "Middle", "Short", "Hair", "Column"]:
		var m := _mats[k] as ShaderMaterial
		m.set_shader_parameter("t", t)
		m.set_shader_parameter("face_dir", fd)
		m.set_shader_parameter("face_up", fu)
		m.set_shader_parameter("grow", now["grow"])
		if k not in ["Hair", "Column"]:
			m.set_shader_parameter("who", _who)
			m.set_shader_parameter("lean", now["lean"])
			m.set_shader_parameter("spread", clampf(float(now["spread"]) + 0.035 * sin(t * 0.9), 0.0, 1.0))
			m.set_shader_parameter("quake", now["quake"])
			m.set_shader_parameter("glow", now["glow"])
	for k: String in ["hide", "face", "tooth", "arm"]:
		var m := _mats[k] as ShaderMaterial
		m.set_shader_parameter("t", t)
		if k == "hide":
			m.set_shader_parameter("face_dir", fd)
			m.set_shader_parameter("face_up", fu)
		m.set_shader_parameter("glow", float(now["glow"]) * (1.0 - float(now["shut"])) * float(o.get("teeth", 1.0)) if k == "tooth" else now["glow"])
		if k in ["face", "tooth"]:
			m.set_shader_parameter("gape", clampf(float(now["gape"]) + 0.012 * sin(t * 0.9), 0.0, 1.0) - 0.45 * float(now["shut"]))
			m.set_shader_parameter("grin", now["grin"])
		if k == "face":
			m.set_shader_parameter("lid", now["lid"])
			m.set_shader_parameter("gaze", asin(clampf((_look - Vector3(0, eye_at(0).y, 0) * r).normalized().y, -1.0, 1.0)) - deg_to_rad(EYE_EL))
	_pose(dt)


# ------------------------------------------------------------------ what it is made of
## how much of what `take` takes away each of them is let off
const TAKES := {"hide": 0.0, "face": 0.0, "arm": 0.10, "tooth": 0.25, "eye0": 0.0, "eye1": 0.0, "Long": 0.06, "Middle": 0.0, "Short": 0.0, "Hair": 0.0, "Column": 0.0}
static var _hide_n: Texture2D = null
static var _hide_h: Texture2D = null
## its hide: a cracked and wrinkled leather, made once
static func _hide_maps() -> void:
	if _hide_n != null:
		return
	var a := FastNoiseLite.new()
	a.seed = 11
	a.noise_type = FastNoiseLite.TYPE_CELLULAR
	a.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	a.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
	a.frequency = 0.050
	a.domain_warp_enabled = true
	a.domain_warp_amplitude = 22.0
	a.domain_warp_frequency = 0.022
	var b := FastNoiseLite.new()
	b.seed = 12
	b.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	b.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	b.fractal_octaves = 4
	b.frequency = 0.017
	var N := 384
	var ia := a.get_seamless_image(N, N)
	var ib := b.get_seamless_image(N, N)
	var im := Image.create(N, N, false, Image.FORMAT_L8)
	for y in N:
		for x in N:
			var p := clampf(ia.get_pixel(x, y).r * 1.25, 0.0, 1.0)
			var q := ib.get_pixel(x, y).r
			im.set_pixel(x, y, Color.from_hsv(0, 0, clampf(0.12 + 0.62 * smoothstep(0.02, 0.55, p) + 0.34 * (1.0 - q), 0.0, 1.0)))
	var nm := im.duplicate() as Image
	nm.convert(Image.FORMAT_RGBA8)
	nm.bump_map_to_normal_map(5.0)
	nm.generate_mipmaps(true)
	im.generate_mipmaps()
	_hide_n = ImageTexture.create_from_image(nm)
	_hide_h = ImageTexture.create_from_image(im)


func _mat(nm: String, shader: String, more := {}) -> void:
	var m := ShaderMaterial.new()
	m.shader = load(HERE + shader)
	m.set_shader_parameter("R", r)
	for q: String in more:
		m.set_shader_parameter(q, more[q])
	_mats[nm] = m


func _materials() -> void:
	_hide_maps()
	var maps := {"nrm": _hide_n, "hgt": _hide_h}
	_mat("hide", "nu_hide.gdshader", maps.merged({"tile": 1.3, "nscale": 1.3, "face_w": FACE_W}))
	_mat("face", "nu_hide.gdshader", maps.merged({"tile": 1.0, "nscale": 0.50, "eye": eye_at(1), "brow": EYE_TILT}))
	_mat("arm", "nu_hide.gdshader", maps.merged({"tile": 0.7, "nscale": 0.9}))
	_mat("tooth", "nu_tooth.gdshader")
	for s in 2:
		_mat("eye%d" % s, "nu_eye.gdshader")
	for k: String in ["Long", "Middle", "Short"]:
		_mat(k, "nu_spine.gdshader", {"face_w": FACE_W * {"Long": 1.0, "Middle": 0.95, "Short": 0.875}[k], "gloss": {"Long": 0.20, "Middle": 0.27, "Short": 0.36}[k]})
	_mat("Hair", "nu_hair.gdshader")
	_mat("Column", "nu_hair.gdshader", {"column": float(o["column"])})
	for k: String in TAKES:
		(_mats[k] as ShaderMaterial).set_shader_parameter("take", lerpf(float(o["take"]), 1.0, TAKES[k]))


# ------------------------------------------------------------------ the mason's part
## a skin through rows of points, with what the shaders are told about each
class Pelt:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var w := PackedFloat32Array()
	var i := PackedInt32Array()

	## rows: PackedVector3Array each, all as long · cs, ws: what goes with each point (an Array of Color, of Vector4) · from: a point the skin looks away from
	## (`toward`: it looks at it)
	func grid(rows: Array, cs: Array, ws: Array, from: Vector3, toward := false, closed := false) -> void:
		var nr := rows.size()
		var m := (rows[0] as PackedVector3Array).size()
		var ns: Array = []
		var sum := 0.0
		for q in nr:
			var row: PackedVector3Array = rows[q]
			var up: PackedVector3Array = rows[mini(q + 1, nr - 1)]
			var dn: PackedVector3Array = rows[maxi(q - 1, 0)]
			var l := PackedVector3Array()
			for p in m:
				var a := row[(p + 1) % (m - 1)] if closed and p == m - 1 else row[mini(p + 1, m - 1)]
				var b := row[m - 2] if closed and p == 0 else row[maxi(p - 1, 0)]
				var N := (a - b).cross(up[p] - dn[p])
				N = N.normalized() if N.length_squared() > 1e-16 else (row[p] - from).normalized()
				l.append(N)
				sum += N.dot((row[p] - from).normalized())
			ns.append(l)
		var sg := 1.0 if (sum > 0.0) != toward else -1.0
		var base := v.size()
		for q in nr:
			for p in m:
				v.append((rows[q] as PackedVector3Array)[p])
				n.append((ns[q] as PackedVector3Array)[p] * sg)
				c.append(cs[q][p] if not cs.is_empty() else Color(0, 0, 0, 0))
				var x: Vector4 = ws[q][p] if not ws.is_empty() else Vector4.ZERO
				w.append_array(PackedFloat32Array([x.x, x.y, x.z, x.w]))
		for q in nr - 1:
			for p in m - 1:
				var i0 := base + q * m + p
				if sg > 0.0:
					i.append_array(PackedInt32Array([i0, i0 + m, i0 + 1, i0 + 1, i0 + m, i0 + m + 1]))
				else:
					i.append_array(PackedInt32Array([i0, i0 + 1, i0 + m, i0 + 1, i0 + m + 1, i0 + m]))

	func mesh(box: AABB) -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_CUSTOM0] = w
		a[Mesh.ARRAY_INDEX] = i
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		am.custom_aabb = box
		return am


func _put(nm: String, me: Mesh, m: Material, to: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = me
	mi.material_override = m
	mi.layers = int(o["layers"])
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	to.add_child(mi)
	tris += (me as ArrayMesh).surface_get_array_index_len(0) / 3
	return mi


static func dir(az: float, el: float) -> Vector3:
	var a := deg_to_rad(az)
	var e := deg_to_rad(el)
	return Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))


## the middle of an eye, in balls (0 the left one as one sees it, 1 the right)
static func eye_at(s: int) -> Vector3:
	return dir(EYE_AZ * (s * 2 - 1), EYE_EL) * EYE_AT


func _ball() -> void:
	var k := Pelt.new()
	var f := FastNoiseLite.new()
	f.seed = 40 + int(o["seed"])
	f.frequency = 1.5
	f.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	f.fractal_octaves = 3
	var nr := int(40 * lerpf(0.6, 1.0, float(o["detail"])))
	var rows: Array = []
	var cs: Array = []
	for q in nr + 1:
		var e := -90.0 + 180.0 * q / nr
		var row := PackedVector3Array()
		var cr: Array = []
		for p in nr * 2 + 1:
			var d := dir(360.0 * (p % (nr * 2)) / (nr * 2), e)
			var h := f.get_noise_3dv(d) * 0.5 + 0.5
			row.append(d * r * (0.93 + 0.055 * h))
			cr.append(Color(0, 0.25 * (1.0 - h), 1, 0))
		rows.append(row)
		cs.append(cr)
	k.grid(rows, cs, [], Vector3.ZERO, false, true)
	_put("Ball", k.mesh(AABB(-Vector3.ONE * r * 1.1, Vector3.ONE * r * 2.2)), _mats["hide"], self)


# ------------------------------------------------------------------ the face
## the line of the mouth, and half of what stands open there at rest, in degrees
static func mouth_el(az: float) -> float:
	return MOUTH_EL + MOUTH_UP * pow(minf(absf(az) / MOUTH_AZ, 1.25), 2.15)


static func mouth_half(az: float) -> float:
	var u := absf(az) / MOUTH_AZ
	return MOUTH_HALF * pow(maxf(0.0, 1.0 - pow(u, 2.4)), 0.62)


## how far the face stands out (or in) at a place, in balls; x: that, y: how deep it lies, 0..1, z: how wrinkled
var _wr: FastNoiseLite = null
func _relief(az: float, el: float) -> Vector3:
	var s := signf(az) if az != 0.0 else 1.0
	var a := absf(az)
	# the pit
	var dx := (a - EYE_AZ) * cos(deg_to_rad(el))
	var dy := el - EYE_EL
	var tl := EYE_TILT
	var x := dx * cos(tl) + dy * sin(tl)
	var y := -dx * sin(tl) + dy * cos(tl)
	var q := sqrt(pow(x / EYE_W, 2.0) + pow(y / EYE_H, 2.0))
	var h := 0.0
	var pit := smoothstep(1.03, 0.66, q)
	h -= 0.46 * pit
	var over := clampf(y / EYE_H, -1.0, 1.0)
	var nose := smoothstep(9.0, -13.0, dx)      # (1 on the side toward the middle)
	h += (0.036 + 0.062 * maxf(0.0, over) * (0.70 + 0.85 * nose) - 0.006 * maxf(0.0, -over)) * exp(-pow((q - 1.13) / lerpf(0.15, 0.24, maxf(0.0, over)), 2.0))      # the rim, heavier above, and heaviest toward the middle: it frowns
	h -= 0.022 * exp(-pow((q - 1.46) / 0.10, 2.0)) * (0.35 + 0.65 * maxf(0.0, -over))      # and the bags under them
	# the furrow between the brows, and the frown lines that go up from it
	h += 0.050 * exp(-pow(a / 5.0, 2.0)) * exp(-pow((el - 20.0) / 15.0, 2.0))
	h -= 0.030 * exp(-pow((a - 7.0) / 2.0, 2.0)) * exp(-pow((el - 25.0) / 12.0, 2.0))
	h += 0.014 * sin(el * 0.62 + 3.0 * exp(-a / 20.0)) * smoothstep(34.0, 44.0, el) * smoothstep(58.0, 30.0, a)
	# where another face has a nose: two slits in a hollow
	h -= 0.035 * exp(-pow(a / 9.0, 2.0)) * exp(-pow((el + 7.0) / 9.0, 2.0))
	h -= 0.050 * exp(-pow((a - 3.4 - 0.10 * (el + 7.0)) / 1.3, 2.0)) * exp(-pow((el + 7.0) / 4.2, 2.0))
	# cheeks, drawn up by the grin, and the folds beyond its corners
	var me := mouth_el(az)
	h += 0.085 * exp(-pow((a - 43.0) / 14.0, 2.0)) * exp(-pow((el - lerpf(-9.0, 3.0, a / 60.0)) / 9.0, 2.0))
	var corner := sqrt(pow((a - MOUTH_AZ) * 1.0, 2.0) + pow(el - mouth_el(MOUTH_AZ), 2.0))
	h += 0.020 * cos(corner * 0.78) * exp(-corner / 13.0) * smoothstep(MOUTH_AZ - 16.0, MOUTH_AZ + 2.0, a)
	# the lips: thin, hard, drawn back
	var hf := mouth_half(az)
	var dl := absf(el - me) - hf
	var in_ := smoothstep(MOUTH_AZ + 7.0, MOUTH_AZ - 2.0, a)
	h += 0.030 * exp(-pow((dl - 1.5) / 1.3, 2.0)) * in_
	h -= 0.030 * exp(-pow((dl - 4.6) / 1.8, 2.0)) * in_
	h += 0.020 * exp(-pow((dl - 8.2) / 1.9, 2.0)) * in_
	h -= 0.014 * exp(-pow((dl - 11.6) / 1.8, 2.0)) * in_
	h += 0.055 * exp(-pow(a / 13.0, 2.0)) * exp(-pow((el + 55.0) / 7.0, 2.0))      # a chin
	# wrinkles: across the lips, round the eyes
	if _wr == null:
		_wr = FastNoiseLite.new()
		_wr.seed = 77
		_wr.frequency = 0.05
		_wr.fractal_octaves = 3
	var lipw := exp(-maxf(0.0, dl) / 7.0) * in_
	h -= 0.016 * pow(absf(sin(az * 0.92 + 2.6 * _wr.get_noise_2d(az * 2.0, el * 1.2))), 9.0) * lipw * smoothstep(0.0, 1.2, dl)      # (creases across the lip)
	h += 0.020 * _wr.get_noise_2d(az * 1.6, el * 1.6) * (1.0 - pit)
	h += 0.010 * _wr.get_noise_2d(az * 5.0 + s * 40.0, el * 5.0) * (1.0 - pit)
	# and it goes down under the hide where the thorns stand
	var e := sqrt(pow(az / rad_to_deg(FACE_W.y), 2.0) + pow(el / rad_to_deg(FACE_W.x), 2.0))
	h -= 0.20 * smoothstep(0.90, 1.16, e)
	return Vector3(h, smoothstep(1.04, 0.86, q), clampf(0.55 + lipw * 0.45, 0.0, 1.0))


func _face() -> void:
	face = Node3D.new()
	face.name = "Face"
	add_child(face)
	var k := Pelt.new()
	var dt := float(o["detail"])
	var na := int(150 * dt) / 2 * 2
	var wide := 74.0
	for side: float in [1.0, -1.0]:      # above the mouth, and below it
		var rows: Array = []
		var cs: Array = []
		var ws: Array = []
		var nr := int((74.0 if side > 0.0 else 36.0) * dt)
		for q in nr + 1:
			var u := float(q) / nr
			u = lerpf(u, u * u, 0.35)
			var row := PackedVector3Array()
			var cr: Array = []
			var wr: Array = []
			for p in na + 1:
				var az := -wide + 2.0 * wide * p / na
				var lip := mouth_el(az) + side * mouth_half(az)
				var el := lerpf(lip, 66.0 if side > 0.0 else -68.0, u)
				var h := _relief(az, el)
				row.append(dir(az, el) * r * (1.0 + h.x))
				var near := exp(-absf(el - lip) / 2.4) * smoothstep(MOUTH_AZ + 4.0, MOUTH_AZ - 3.0, absf(az))
				cr.append(Color(near * 0.40, h.y, h.z, 0.0))
				var open := smoothstep(MOUTH_AZ + 2.0, MOUTH_AZ * 0.35, absf(az))
				var go := smoothstep(28.0, 0.0, absf(el - lip))
				var cw := exp(-pow((absf(az) - MOUTH_AZ) / 15.0, 2.0)) * smoothstep(26.0, 0.0, absf(el - lip))
				wr.append(Vector4((go * open) if side < 0.0 else (-go * open), 0.0, 0.0, cw))
			rows.append(row)
			cs.append(cr)
			ws.append(wr)
		k.grid(rows, cs, ws, Vector3.ZERO)
	# the mouth from the inside: over the lip, the gum with the teeth in it, and then back into the dark
	var inr: Array = []
	var inc: Array = []
	var inw: Array = []
	var prof := [[0.0, 1.030, 0.0], [0.6, 1.012, 0.1], [1.2, 0.975, 0.25], [1.0, 0.945, 0.10], [0.2, 0.930, 0.15], [-0.9, 0.915, 0.40], [-0.4, 0.880, 0.70], [2.0, 0.80, 0.92], [4.0, 0.68, 1.05], [2.0, 0.55, 1.08]]      # [how far past the lip, degrees; how far from the middle; how dark]
	for q in prof.size() * 2:
		var top := q < prof.size()
		var P: Array = prof[q] if top else prof[prof.size() * 2 - 1 - q]
		var row := PackedVector3Array()
		var cr: Array = []
		var wr: Array = []
		for p in na + 1:
			var az := -MOUTH_AZ - 1.0 + 2.0 * (MOUTH_AZ + 1.0) * p / na
			var sg := 1.0 if top else -1.0
			var lip := mouth_el(az) + sg * mouth_half(az)
			var open := smoothstep(MOUTH_AZ + 2.0, MOUTH_AZ * 0.35, absf(az))
			var sh := smoothstep(MOUTH_AZ + 1.0, MOUTH_AZ - 9.0, absf(az))
			var el := lip + sg * float(P[0]) * sh
			var rad := lerpf(0.985, float(P[1]) + 0.010 * sin(az * 0.9 + sg) * sh, sh)
			if q == 0 or q == prof.size() * 2 - 1:
				rad = 1.0 + _relief(az, lip).x
			row.append(dir(az, el) * r * rad)
			cr.append(Color(1.0, float(P[2]) * 0.92, 0.5, 0.0))
			var cw := exp(-pow((absf(az) - MOUTH_AZ) / 15.0, 2.0))
			wr.append(Vector4(-open if top else open, 0.0, 0.0, cw))
		inr.append(row)
		inc.append(cr)
		inw.append(wr)
	k.grid(inr, inc, inw, Vector3(0, -0.52, 0.86) * r, true)
	_lids(k)
	_put("FaceSkin", k.mesh(AABB(-Vector3.ONE * r * 1.4, Vector3.ONE * r * 2.8)), _mats["face"], face)
	_teeth()
	for s in 2:
		var e := Pelt.new()
		var rows: Array = []
		for q in 15:
			var row := PackedVector3Array()
			for p in 25:
				row.append(dir(360.0 * (p % 24) / 24.0, -90.0 + 180.0 * q / 14.0) * r * 0.165)
			rows.append(row)
		e.grid(rows, [], [], Vector3.ZERO, false, true)
		var mi := _put("Eye%d" % s, e.mesh(AABB(-Vector3.ONE * r * 0.2, Vector3.ONE * r * 0.4)), _mats["eye%d" % s], face)
		mi.position = eye_at(s) * r * 0.93


## two folds of skin over each eye, made shut (the shader opens them, nu_hide.gdshader)
func _lids(k: Pelt) -> void:
	var rad := 0.292
	var na := int(28 * lerpf(0.6, 1.0, float(o["detail"])))
	for s: float in [-1.0, 1.0]:
		var e := eye_at(1 if s > 0.0 else 0)
		var az := atan2(e.x, e.z)
		var el := asin(e.y / e.length())
		var B := Basis(Vector3.UP, az) * Basis(Vector3.RIGHT, -el) * Basis(Vector3(0, 0, 1), EYE_TILT * s)
		for u: float in [1.0, -1.0]:
			var rows: Array = []
			var cs: Array = []
			var ws: Array = []
			var up := 100.0 if u > 0.0 else 84.0
			var prof := [[1.5, 0.935, 1.0], [0.0, 0.965, 0.8], [-0.8, 1.0, 0.55], [1.2, 1.035, 0.35], [4.0, 1.028, 0.12], [9.0, 1.008, 0.0], [16.0, 1.012, 0.0], [24.0, 1.000, 0.0], [34.0, 1.030, 0.0], [46.0, 1.075, 0.0], [62.0, 1.20, 0.0], [78.0, 1.36, 0.0], [up, 1.50, 0.0]]      # from the inside over the edge, up, and out into the wall of its pit
			for P: Array in prof:
				var row := PackedVector3Array()
				var cr: Array = []
				var wr: Array = []
				for p in na + 1:
					var a := -96.0 + 192.0 * p / na
					var d := dir(a, u * float(P[0]))
					row.append((e + B * (d * rad * float(P[1]) * (1.0 + 0.42 * smoothstep(48.0, 96.0, absf(a))))) * r)
					cr.append(Color(float(P[2]) * 0.40, 0.0, 0.8, 0.0))
					wr.append(Vector4(0.0, u, s, 0.0))
				rows.append(row)
				cs.append(cr)
				ws.append(wr)
			k.grid(rows, cs, ws, e * r)


func _teeth() -> void:
	var k := Pelt.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([int(o["seed"]), "teeth"])
	var sides := 7 if float(o["detail"]) > 0.7 else (5 if float(o["detail"]) > 0.45 else 3)
	var along := 7 if float(o["detail"]) > 0.45 else 3
	# [teeth, of the mouth's width, how far from the middle, how long (of what stands open), above, how far back]
	for q: Array in [[33, 0.965, 0.935, 1.0, true, 0.0], [32, 0.950, 0.945, 1.0, false, 0.0], [21, 0.80, 0.80, 0.62, true, 0.65], [20, 0.78, 0.81, 0.62, false, 0.65], [11, 0.55, 0.68, 0.5, true, 1.0], [10, 0.52, 0.69, 0.5, false, 1.0]]:
		var n: int = q[0]
		for j in n:
			var f := (float(j) + 0.5 + rng.randf_range(-0.22, 0.22)) / n * 2.0 - 1.0
			var az := f * MOUTH_AZ * float(q[1])
			var top: bool = q[4]
			var sg := 1.0 if top else -1.0
			var hf := mouth_half(az)
			var me := mouth_el(az)
			var slope := (mouth_el(az + 1.0) - mouth_el(az - 1.0)) * 0.5
			var jag := rng.randf_range(0.60, 0.95) if j % 2 == 0 else rng.randf_range(0.98, 1.42)
			var L := deg_to_rad(hf * 2.0 * jag + 2.4) * float(q[3]) * 0.95
			var root := dir(az, me + sg * (hf + 0.9)) * float(q[2])
			var out_ := root.normalized()
			var side := Vector3.UP.cross(out_).normalized()
			var up := out_.cross(side)
			var way := (-sg * (up - side * slope * 0.55) + out_ * (0.10 if float(q[5]) == 0.0 else -0.35) + side * rng.randf_range(-0.15, 0.15)).normalized()
			var bow := out_ * (0.10 if top else 0.16)
			var w := rng.randf_range(0.0120, 0.0190) * (0.50 + 0.50 * pow(maxf(0.0, 1.0 - f * f), 0.5)) * (1.0 if float(q[5]) == 0.0 else 0.75) * lerpf(0.8, 1.15, jag - 0.6)
			var open := smoothstep(MOUTH_AZ + 2.0, MOUTH_AZ * 0.35, absf(az))
			var cw := exp(-pow((absf(az) - MOUTH_AZ) / 15.0, 2.0))
			var X := side
			var Z := way.cross(X).normalized()
			var rows: Array = []
			var cs: Array = []
			var ws: Array = []
			var ownc := rng.randf()
			for i in along + 1:
				var y := float(i) / along
				var c := root + way * L * y + bow * L * (4.0 * y * (1.0 - y)) * 0.5
				var rw := w * (pow(1.0 - y, 0.95) * (1.0 + 0.45 * exp(-y * 7.0))) if i < along else 0.0
				var row := PackedVector3Array()
				var cr: Array = []
				var wr: Array = []
				for p in sides + 1:
					var a := TAU * (p % sides) / sides
					row.append((c + X * cos(a) * rw + Z * sin(a) * rw * 1.25) * r)
					cr.append(Color(y, ownc, float(q[5]), 1.0))
					wr.append(Vector4(-open if top else open, 0.0, 0.0, cw))
				rows.append(row)
				cs.append(cr)
				ws.append(wr)
			_tooth(k, rows, cs, ws, (root + way * L * 0.5) * r)
	_put("Teeth", k.mesh(AABB(-Vector3.ONE * r * 1.4, Vector3.ONE * r * 2.8)), _mats["tooth"], face)


## (a needle is looked at from its own middle line, not from one point)
func _tooth(k: Pelt, rows: Array, cs: Array, ws: Array, mid: Vector3) -> void:
	k.grid(rows, cs, ws, mid, false, true)


# ------------------------------------------------------------------ the thorns
## one thorn, 1 long and 1 wide at its root; `ribs`: how deeply it is fluted
static func _thorn_mesh(sides: int, n: int, ribs: float) -> ArrayMesh:
	var v := PackedVector3Array()
	var nn := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var m := sides * (2 if ribs > 0.0 else 1)
	for q in n + 1:
		var y := pow(float(q) / n, 1.25)
		var w := pow(maxf(0.0, 1.0 - y), 0.86) * (0.84 + 0.55 * exp(-y * 16.0)) + 0.10 * exp(-pow((y - 0.24) / 0.030, 2.0)) * (1.0 if ribs > 0.0 else 0.0) + 0.07 * exp(-pow((y - 0.47) / 0.028, 2.0)) * (1.0 if ribs > 0.0 else 0.0)
		if q == n:
			w = 0.0
		for p in m + 1:
			var a := TAU * (p % m) / m
			var f := 1.0 - (ribs if ribs > 0.0 and p % 2 == 1 else 0.0) * (1.0 - y * 0.6)
			v.append(Vector3(cos(a) * w * f, y, sin(a) * w * f))
			uv.append(Vector2(float(p) / m, y))
			if ribs > 0.0:      # (from its neighbours: the flutes catch the light one by one)
				var g := 1.0 - ribs * (1.0 - y * 0.6)
				var fa := g if p % 2 == 0 else 1.0
				var s1 := TAU / m
				var q0 := Vector2(cos(a - s1), sin(a - s1)) * fa
				var q1 := Vector2(cos(a + s1), sin(a + s1)) * fa
				var e := (q1 - q0).normalized()
				nn.append((Vector3(e.y, 0.05, -e.x) if p % 2 == 0 else Vector3(cos(a), 0.05, sin(a))).normalized())
			else:
				nn.append(Vector3(cos(a), 0.05, sin(a)).normalized())
	for q in n:
		for p in m:
			var i0 := q * (m + 1) + p
			idx.append_array(PackedInt32Array([i0, i0 + 1, i0 + m + 1, i0 + 1, i0 + m + 2, i0 + m + 1]))
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = nn
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return am


## so many of them over the whole ball, none quite where a rule would put it
func _thorns(nm: String, n: int, len_: Array, thick: float, me: ArrayMesh, rng: RandomNumberGenerator, hooked: float) -> void:
	if n <= 0:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = me
	mm.instance_count = n
	var turn0 := rng.randf() * TAU
	for j in n:
		var y := 1.0 - 2.0 * (j + 0.5) / n
		var a := turn0 + j * 2.39996323
		var s := sqrt(1.0 - y * y)
		var d := (Vector3(cos(a) * s, y, sin(a) * s) + Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.55 / sqrt(float(n))).normalized()
		var under := smoothstep(-0.35, -0.95, d.y)      # (fewer and shorter where the hair hangs)
		var L := lerpf(float(len_[0]), float(len_[1]), pow(rng.randf(), 1.7)) * (1.0 - 0.45 * under)
		mm.set_instance_transform(j, Transform3D.IDENTITY)
		mm.set_instance_custom_data(j, Color(d.x, d.y, d.z, L))
		mm.set_instance_color(j, Color(rng.randf(), thick * float(o["thick"]) * rng.randf_range(0.72, 1.22) * pow(L / float(len_[1]), 0.30), rng.randf(), hooked * rng.randf_range(0.2, 1.5)))
	var mi := MultiMeshInstance3D.new()
	mi.name = nm
	mi.multimesh = mm
	mi.material_override = _mats[nm]
	mi.layers = int(o["layers"])
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var far := r * (1.0 + float(len_[1])) * 1.1
	mi.custom_aabb = AABB(-Vector3.ONE * far, Vector3.ONE * far * 2.0)
	add_child(mi)
	tris += n * me.surface_get_array_index_len(0) / 3


func _hair(rng: RandomNumberGenerator) -> void:
	var n := int(o["hair"])
	if n <= 0:
		return
	var v := PackedVector3Array()
	var nn := PackedVector3Array()
	var idx := PackedInt32Array()
	var sides := 5
	var rows := int(20 * lerpf(0.5, 1.0, float(o["detail"])))
	for q in rows + 1:
		var y := float(q) / rows
		var w := (0.35 + 0.65 * smoothstep(0.0, 0.10, y)) * pow(maxf(0.0, 1.0 - y), 0.75)
		for p in sides + 1:
			var a := TAU * (p % sides) / sides
			v.append(Vector3(cos(a) * w, y, sin(a) * w * 0.55))
			nn.append(Vector3(cos(a) * 0.55, 0.0, sin(a)).normalized())
	for q in rows:
		for p in sides:
			var i0 := q * (sides + 1) + p
			idx.append_array(PackedInt32Array([i0, i0 + 1, i0 + sides + 1, i0 + 1, i0 + sides + 2, i0 + sides + 1]))
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = nn
	a[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = am
	mm.instance_count = n
	var len_: Array = o["hair_len"]
	for j in n:
		var f := (j + 0.5) / n
		var y := lerpf(-1.0, -0.12, pow(f, 1.25))
		var an := j * 2.39996323
		var s := sqrt(1.0 - y * y)
		mm.set_instance_transform(j, Transform3D.IDENTITY)
		mm.set_instance_custom_data(j, Color(cos(an) * s, y, sin(an) * s, lerpf(float(len_[0]), float(len_[1]), pow(rng.randf(), 0.8)) * lerpf(1.0, 0.62, f)))
		mm.set_instance_color(j, Color(rng.randf(), 0.009 + 0.036 * pow(rng.randf(), 2.2), rng.randf_range(0.02, 0.16), rng.randf_range(0.2, 1.4)))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Hair"
	mi.multimesh = mm
	mi.material_override = _mats["Hair"]
	mi.layers = int(o["layers"])
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	var down := r * (1.2 + float(len_[1]))
	mi.custom_aabb = AABB(Vector3(-1.6 * r, -down, -1.6 * r), Vector3(3.2 * r, down + 0.4 * r, 3.2 * r))
	add_child(mi)
	tris += n * idx.size() / 3
	if float(o["column"]) <= 0.0:
		return
	# and what they hang round: a dark with no legs in it, torn at its end (the shader draws it in and sways it: here it is a tube, 1 wide and 1 long)
	var cv := PackedVector3Array()
	var cn := PackedVector3Array()
	var ci := PackedInt32Array()
	for q in 25:
		for p in 49:
			var an := TAU * (p % 48) / 48.0
			cv.append(Vector3(cos(an), q / 24.0, sin(an)))
			cn.append(Vector3(cos(an), 0, sin(an)))
	for q in 24:
		for p in 48:
			var i0 := q * 49 + p
			ci.append_array(PackedInt32Array([i0, i0 + 1, i0 + 49, i0 + 1, i0 + 50, i0 + 49]))
	a[Mesh.ARRAY_VERTEX] = cv
	a[Mesh.ARRAY_NORMAL] = cn
	a[Mesh.ARRAY_INDEX] = ci
	var cm := ArrayMesh.new()
	cm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	down = r * (1.0 + float(o["column"]))
	cm.custom_aabb = AABB(Vector3(-1.2 * r, -down, -1.2 * r), Vector3(2.4 * r, down, 2.4 * r))
	_put("Column", cm, _mats["Column"], self)


# ------------------------------------------------------------------ the arms
## each arm: at (the way it grows from the middle), up and fore (how long, in balls), hand (its size, in balls), w (how thick), to (where its wrist is: in balls, from the
## middle), pole (the way its elbow goes), palm (Basis of the hand: +y along the fingers, +z out of the palm), curl (0 flat .. 1 shut), idle (how much it wanders)
##   u.limbs[i]["to"], ["palm"], ["curl"] can be changed while it lives; it gets there at `haste` balls a second
const FINGERS := [[-0.80, 0.92, -0.30], [-0.28, 1.10, -0.10], [0.27, 1.05, 0.10], [0.80, 0.86, 0.32]]      # [across the knuckles, how long, how far it is spread]
const PER := 19                  # shoulder, elbow, wrist, three a finger, three the thumb, the claw's end

func _arms() -> void:
	var a: Array = o["arms"]
	if a.is_empty():
		_mats["arm"].set_shader_parameter("glow", 1.0)
		return
	skeleton = Skeleton3D.new()
	skeleton.name = "Arms"
	add_child(skeleton)
	var k := Pelt.new()
	var bones := PackedInt32Array()
	var wts := PackedFloat32Array()
	for j in a.size():
		var q := {"at": Vector3(1, -0.2, 0), "up": 1.9, "fore": 1.9, "hand": 0.8, "w": 0.075, "to": Vector3(3, -1.5, 0), "pole": Vector3(0, 1, 0), "palm": Basis.IDENTITY, "curl": 0.25, "idle": 1.0, "haste": 0.6, "thumb": 1.0}
		q.merge(a[j], true)
		q["now_to"] = q["to"]
		q["now_palm"] = (q["palm"] as Basis).get_rotation_quaternion()
		q["now_curl"] = q["curl"]
		q["ph"] = j * 1.9 + 0.4
		limbs.append(q)
		_arm(j, q, k, bones, wts)
	var am := ArrayMesh.new()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = k.v
	arr[Mesh.ARRAY_NORMAL] = k.n
	arr[Mesh.ARRAY_COLOR] = k.c
	arr[Mesh.ARRAY_CUSTOM0] = k.w
	arr[Mesh.ARRAY_BONES] = bones
	arr[Mesh.ARRAY_WEIGHTS] = wts
	arr[Mesh.ARRAY_INDEX] = k.i
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var mi := MeshInstance3D.new()
	mi.name = "ArmSkin"
	mi.mesh = am
	mi.material_override = _mats["arm"]
	mi.layers = int(o["layers"])
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.custom_aabb = AABB(-Vector3.ONE * r * 7.0, Vector3.ONE * r * 14.0)
	skeleton.add_child(mi)
	mi.skin = skeleton.create_skin_from_rest_transforms()
	mi.skeleton = NodePath("..")
	tris += k.i.size() / 3


## a tube along +y of bone space from y0 to y1, that is fast to one bone, with its two ends shared with the ones before and after
func _limb(k: Pelt, bones: PackedInt32Array, wts: PackedFloat32Array, rest: Array, spec: Dictionary) -> void:
	var rows: Array = []
	var cs: Array = []
	var n: int = spec["n"]
	var sides: int = spec["sides"]
	var first: Transform3D = rest[spec["b"]]
	var L: float = spec["L"]
	var knob: bool = spec.get("knob", false)      # its two ends are round, and stand a little into what comes before and after: a joint
	for q in n + 1:
		var y := float(q) / n
		var e := 0.0
		if knob:      # (the rows stand closer where it is round)
			y = 0.5 - 0.5 * cos(PI * lerpf(y, 0.5 - 0.5 * cos(PI * y), 0.25))
			e = 2.0 * y - 1.0
		var c: Vector3 = (spec["line"] as Callable).call(y)
		var c2: Vector3 = (spec["line"] as Callable).call(minf(1.0, y + 0.02))
		var c1: Vector3 = (spec["line"] as Callable).call(maxf(0.0, y - 0.02))
		var T := (c2 - c1).normalized()
		var X := (Vector3.RIGHT - T * T.x).normalized()
		var Z := X.cross(T)
		var row := PackedVector3Array()
		var cr: Array = []
		var w := (spec["w"] as Callable).call(y) as float
		if knob:
			c += T * e * absf(e) * w * 0.75
			w *= sqrt(maxf(0.0, 1.0 - pow(absf(e), 1.0 / clampf(w / maxf(L, 1e-6), 0.03, 0.35))))
		var fl: float = spec.get("flat", 1.0)
		for p in sides + 1:
			var a := TAU * (p % sides) / sides
			var tw: float = spec.get("twist", 0.0)
			var f := 1.0 + float(spec.get("sinew", 0.0)) * (0.6 * sin(a * 3.0 + y * tw) + 0.4 * sin(a * 5.0 - y * tw * 1.7 + 1.0))
			var u := c + (X * cos(a) + Z * sin(a) * fl) * w * f
			row.append(first * u)
			cr.append(Color(0.0, 0.0, 0.7, (spec.get("horn", func(_y: float) -> float: return 0.0) as Callable).call(y)))
			# who moves it
			var by: float = u.y / maxf(L, 1e-6)
			var b0: int = spec["b"]
			var k0 := 0.5 * smoothstep(0.10, 0.0, by) if spec.has("before") else 0.0
			var k1 := 0.5 * smoothstep(0.90, 1.0, by) if spec.has("after") else 0.0
			bones.append_array(PackedInt32Array([b0, int(spec.get("before", b0)), int(spec.get("after", b0)), b0]))
			wts.append_array(PackedFloat32Array([1.0 - k0 - k1, k0, k1, 0.0]))
		rows.append(row)
		cs.append(cr)
	k.grid(rows, cs, [], first * Vector3(0, L * 0.5, 0), false, true)


func _arm(j: int, q: Dictionary, k: Pelt, bones: PackedInt32Array, wts: PackedFloat32Array) -> void:
	var b := j * PER
	var up: float = float(q["up"]) * r
	var fo: float = float(q["fore"]) * r
	var H: float = float(q["hand"]) * r
	var W: float = float(q["w"]) * r
	q["b"] = b
	var th: float = q["thumb"]
	# the bones, straight up from the origin, one arm beside the other
	var rest: Array = []
	var par: Array = []
	var add := func(p: int, x: Transform3D) -> void:
		var i := skeleton.add_bone("arm%d_%d" % [j, rest.size()])
		if p >= 0:
			skeleton.set_bone_parent(i, b + p)
		skeleton.set_bone_rest(i, x)
		skeleton.set_bone_pose_position(i, x.origin)
		skeleton.set_bone_pose_rotation(i, x.basis.get_rotation_quaternion())
		rest.append(x if p < 0 else (rest[p] as Transform3D) * x)
		par.append(p)
	add.call(-1, Transform3D(Basis.IDENTITY, Vector3(j * r * 3.0, 0, 0)))
	add.call(0, Transform3D(Basis.IDENTITY, Vector3(0, up, 0)))
	add.call(1, Transform3D(Basis.IDENTITY, Vector3(0, fo, 0)))
	var fl: Array = []
	for f in 5:
		var F: Array = FINGERS[f] if f < 4 else [-1.02 * th, 0.74, -0.85 * th]
		var x := Vector3(float(F[0]) * 0.150 * H, (0.42 if f < 4 else 0.16) * H, 0.0)
		var l := float(F[1]) * 0.52 * H
		add.call(2, Transform3D(Basis(Vector3(0, 0, 1), -float(F[2])), x))
		var root := rest.size() - 1
		add.call(root, Transform3D(Basis.IDENTITY, Vector3(0, l * 0.52, 0)))
		add.call(root + 1, Transform3D(Basis.IDENTITY, Vector3(0, l * 0.44, 0)))
		fl.append([root, l])
	add.call(2, Transform3D(Basis.IDENTITY, Vector3(0, 0.4 * H, 0)))
	q["fingers"] = fl
	q["par"] = par
	# rest places are the skeleton's; the limb's bones are told by their number in the whole
	var all: Array = []
	all.resize(b)
	for x: Transform3D in rest:
		all.append(x)
	var s := 14
	_limb(k, bones, wts, all, {"b": b, "L": up, "n": 24, "sides": s, "twist": 5.0, "sinew": 0.20, "knob": true, "line": func(y: float) -> Vector3: return Vector3(sin(y * 5.0) * W * 0.35 * sin(y * PI), up * (y * 1.01 - 0.005), 0),
		"w": func(y: float) -> float: return W * (1.45 * exp(-y * 9.0) + 0.92 - 0.26 * sin(y * PI) + 0.24 * exp(-pow((y - 1.0) / 0.055, 2.0)))})
	_limb(k, bones, wts, all, {"b": b + 1, "L": fo, "n": 26, "sides": s, "twist": -7.0, "sinew": 0.20, "knob": true, "line": func(y: float) -> Vector3: return Vector3(0, fo * y, sin(y * PI) * W * 0.30),
		"w": func(y: float) -> float: return W * (0.92 + 0.22 * exp(-pow((y - 0.18) / 0.13, 2.0)) - 0.34 * smoothstep(0.2, 0.86, y) + 0.16 * exp(-pow((y - 1.0) / 0.05, 2.0)))})
	# a spur at the elbow, and thorns along the outside of the forearm
	_limb(k, bones, wts, all, {"b": b + 1, "L": 1.0, "n": 8, "sides": 7, "line": func(y: float) -> Vector3: return Vector3(0, -0.10 * r * y + 0.02 * r, -W * 0.4 - y * 0.34 * r - y * y * 0.05 * r),
		"w": func(y: float) -> float: return W * 0.62 * pow(1.0 - y, 0.8) + 0.0005 * r, "horn": func(y: float) -> float: return smoothstep(0.1, 0.5, y)})
	for i in 7:
		var y0 := 0.10 + 0.105 * i
		var l := r * (0.17 - 0.013 * i)
		_limb(k, bones, wts, all, {"b": b + 1, "L": fo, "n": 5, "sides": 5, "line": func(y: float) -> Vector3: return Vector3(sin(i * 2.4) * W * 0.5 * (1.0 + y), fo * y0 - y * y * l * 0.55, -W * 0.5 - y * l),
			"w": func(y: float) -> float: return W * 0.22 * pow(1.0 - y, 0.8) + 0.0003 * r, "horn": func(y: float) -> float: return 1.0})
	# the hand: a flat fan of bones
	_limb(k, bones, wts, all, {"b": b + 2, "L": 0.46 * H, "n": 12, "sides": 16, "flat": 0.42, "sinew": 0.06, "twist": 0.0, "knob": true, "line": func(y: float) -> Vector3: return Vector3(0, y * 0.47 * H, -sin(y * PI) * 0.018 * H),
		"w": func(y: float) -> float: return H * (0.072 + 0.100 * smoothstep(0.05, 0.72, y) - 0.055 * smoothstep(0.86, 1.0, y))})
	for f in 4:      # the cords on its back
		var x0 := float(FINGERS[f][0]) * 0.150 * H
		_limb(k, bones, wts, all, {"b": b + 2, "L": 0.46 * H, "n": 7, "sides": 6, "line": func(y: float) -> Vector3: return Vector3(x0 * (0.25 + 0.75 * y), H * (0.02 + 0.41 * y), -0.050 * H - 0.012 * H * sin(y * PI)),
			"w": func(y: float) -> float: return H * (0.016 + 0.010 * y)})
	for f in 5:
		var root: int = fl[f][0]
		var l: float = fl[f][1]
		var w0 := H * (0.040 if f < 4 else 0.044)
		_limb(k, bones, wts, all, {"b": b + root, "L": l * 0.52, "n": 11, "sides": 9, "knob": true, "sinew": 0.05, "twist": 3.0, "line": func(y: float) -> Vector3: return Vector3(0, y * l * 0.52, 0),
			"w": func(y: float) -> float: return w0 * (1.10 - 0.42 * sin(y * PI) + 0.12 * exp(-pow((y - 1.0) / 0.12, 2.0)))})
		_limb(k, bones, wts, all, {"b": b + root + 1, "L": l * 0.44, "n": 11, "sides": 9, "knob": true, "sinew": 0.05, "twist": 3.0, "line": func(y: float) -> Vector3: return Vector3(0, y * l * 0.44, 0),
			"w": func(y: float) -> float: return w0 * (1.04 - 0.36 * sin(y * PI) - 0.10 * y)})
		_limb(k, bones, wts, all, {"b": b + root + 2, "L": l, "n": 15, "sides": 8, "flat": 1.35, "line": func(y: float) -> Vector3: return Vector3(0, l * (0.80 * y - 0.10 * y * y) - w0 * 0.6 * (1.0 - y), l * 0.30 * y * y),
			"w": func(y: float) -> float: return w0 * (0.92 * pow(1.0 - y, 0.62) * sqrt(minf(1.0, y / 0.045 + 0.02)) + 0.16 * exp(-pow((y - 0.10) / 0.05, 2.0))) + 0.0004 * r, "horn": func(y: float) -> float: return smoothstep(0.08, 0.30, y)})


## where the wrist of an arm is, in the creature's axes
func wrist(j: int) -> Vector3:
	return limbs[j]["wrist"] if limbs[j].has("wrist") else (limbs[j]["to"] as Vector3) * r


## the end of a finger (0..3, 4 the thumb), in the creature's axes
func fingertip(j: int, f: int) -> Vector3:
	var q: Dictionary = limbs[j]
	var root: int = q["fingers"][f][0]
	var l: float = q["fingers"][f][1]
	return skeleton.get_bone_global_pose(int(q["b"]) + root + 2) * Vector3(0, l * 0.70, l * 0.30)


func _pose(dt: float) -> void:
	if skeleton == null:
		return
	for j in limbs.size():
		var q: Dictionary = limbs[j]
		var b: int = q["b"]
		var idle: float = q["idle"]
		var ph: float = q["ph"]
		var to: Vector3 = q["to"]
		q["now_to"] = (q["now_to"] as Vector3).move_toward(to, dt * float(q["haste"])) if dt > 0.0 else to
		q["now_palm"] = (q["now_palm"] as Quaternion).slerp((q["palm"] as Basis).get_rotation_quaternion(), clampf(dt * 1.6, 0.0, 1.0) if dt > 0.0 else 1.0)
		q["now_curl"] = move_toward(float(q["now_curl"]), float(q["curl"]), dt * 0.7) if dt > 0.0 else float(q["curl"])
		# (its shoulders go round it under the thorns, as its face does, and out of the way of that)
		var sh := (q["at"] as Vector3).normalized()
		var fd := _q * Vector3(0, 0, 1)
		var off := sh.angle_to(fd)
		if off < 2.0:
			var ax := fd.cross(sh)
			ax = ax.normalized() if ax.length() > 0.02 else _q * Vector3.RIGHT
			sh = fd.rotated(ax, lerpf(1.24, 2.0, pow(off / 2.0, 1.7)))
		var root := sh * r * 0.88
		var W := ((q["now_to"] as Vector3) + Vector3(sin(t * 0.41 + ph), 0.7 * sin(t * 0.33 + ph * 2.0), sin(t * 0.37 + ph * 1.3)) * 0.05 * idle) * r
		var up: float = float(q["up"]) * r
		var fo: float = float(q["fore"]) * r
		var d := W - root
		var L := clampf(d.length(), absf(up - fo) + 0.02 * r, (up + fo) * 0.998)
		d = d.normalized()
		W = root + d * L
		q["wrist"] = W
		var ca := clampf((up * up + L * L - fo * fo) / (2.0 * up * L), -1.0, 1.0)
		var pole: Vector3 = q["pole"]
		var side := (pole - d * pole.dot(d)).normalized()
		var E := root + d * up * ca + side * up * sqrt(1.0 - ca * ca)
		var B0 := _along((E - root).normalized(), side)
		var B1 := _along((W - E).normalized(), side)
		var B2 := Basis(q["now_palm"] as Quaternion)
		B2 = B2 * Basis(Vector3.RIGHT, 0.05 * idle * sin(t * 0.7 + ph)) * Basis(Vector3(0, 0, 1), 0.04 * idle * sin(t * 0.53 + ph))
		skeleton.set_bone_pose_position(b, root)
		skeleton.set_bone_pose_rotation(b, B0.get_rotation_quaternion())
		skeleton.set_bone_pose_rotation(b + 1, (B0.inverse() * B1).get_rotation_quaternion())
		skeleton.set_bone_pose_rotation(b + 2, (B1.inverse() * B2).get_rotation_quaternion())
		var curl: float = q["now_curl"]
		for f in 5:
			var i: int = b + int(q["fingers"][f][0])
			var lift: Array = q.get("lift", [0.0, 0.0, 0.0, 0.0, 0.0])      # (a finger by itself: it is lifted, and the rest stay)
			var c := curl + 0.07 * idle * sin(t * 0.9 - f * 0.8 + ph) + 0.05 * idle * sin(t * 2.3 - f * 1.3 + ph)
			var F: float = float(FINGERS[f][2]) if f < 4 else -0.85 * float(q["thumb"])
			# they arch back at the knuckle and come down again: a spider's way of standing
			skeleton.set_bone_pose_rotation(i, (Basis(Vector3(0, 0, 1), -F) * Basis(Vector3.RIGHT, lerpf(-0.62, 0.85, c) - float(lift[f]) * 0.8)).get_rotation_quaternion())
			skeleton.set_bone_pose_rotation(i + 1, Quaternion(Vector3.RIGHT, lerpf(0.62, 1.55, c)))
			skeleton.set_bone_pose_rotation(i + 2, Quaternion(Vector3.RIGHT, lerpf(0.42, 1.10, c)))


## a basis whose +y goes along `y`, its -z toward `back`
static func _along(y: Vector3, back: Vector3) -> Basis:
	var z := -(back - y * back.dot(y))
	if z.length_squared() < 1e-8:
		z = y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.UP)
	z = z.normalized()
	return Basis(y.cross(z), y, z)
