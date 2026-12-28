extends Node3D
## THE RESIDENTS DRAWN (2026-12-23): every citizen of the sim who can be seen from here, as a robed figure in his office's dress. One
## MultiMesh a dress, a cut and a distance; a figure's pose is in its instance's data and the shader does the rest (shaders/sn_robe):
## he walks with the ground he covers, goes down onto a bench, kneels at the head of the file, bows when the note sounds or when
## one speaks to him. WHERE he is comes from the sim's `citizen_pos`, which is KMover's word: nothing here moves anybody, it only
## turns him, seats him on the seat he holds, and eases one pose into the next.
##
## Those who have a dressed body of their own (KratorSimCrowd, where the character pieces are on disk; who: sn_sim_layer.gd CAST) are
## drawn by it, always and by nothing else; what a figure does here they do there: `_pose` is worked out for them too, and what they
## carry, their being solid and being spoken to is this script's for all alike.
## The nearest standing few are solid: `BODIES` cylinders are moved to them.

const Person := preload("res://sanctum/sn_person.gd")
const Kit := preload("res://sanctum/sn_kit.gd")
const KINDS := ["clerk", "censor", "steward", "asker", "asker2", "proxy", "quiet"]
const CUTS := 3
const NEAR_M := 17.0
const SHADE_M := 45.0                  # whose shadow is drawn: one slimmer, simple shape for near and far alike (a fine figure in every
                                       # lamp's shadow map is dear, and its own pleats would speckle it)
const SHADE_IN_M := 13.0               # a dressed body throws its own shadow, as far off as this under a roof (each lamp near it draws its
const SHADE_OUT_M := 28.0              # shadows anew for as long as it breathes) and this under the sky. Never a robe's: it would lie in it
const SLIM := Vector3(0.90, 0.985, 0.90)
const REACH := AABB(Vector3(-0.85, -0.15, -0.85), Vector3(1.7, 2.35, 1.7))      # nobody's shadow has more to it than this, however he bows
const FAR_M := 170.0
const BODIES := 10
const STRIDE_M := 1.36                 # two steps
const PACK_M := 60.0                   # how far off a petitioner's bundle is still drawn
const PACKS := 4                       # a knotted cloth, a sleeping mat, a basket, a cloth of the other stuff
const LOADS := 5                       # ... and a tray of folded slips, which nobody owns

static var _shapes := {}               # "kind_cut_lod" -> ArrayMesh, shared by every scene that draws them

var sim: Node3D = null
var host: Node3D = null
var mats: Object = null
var drawn := 0
var _mm := {}                          # key -> MultiMesh
var _n := {}                           # key -> how many this frame
var _st := {}                          # citizen id -> its pose as drawn
var _solid: Array = []
var _shades := {}                      # citizen id -> his shadow while it is drawn: what lay() keeps, his dress and cut, the frame
var _idle := {}                        # dress and cut -> shadows nobody needs just now
var _layers := 0
var _packs: Array = []                 # a MultiMesh a kind of bundle
var _pack_n := PackedInt32Array()
var _frame := 0


func setup(p_sim: Node3D, p_host: Node3D, p_mats: Object, layers: int) -> void:
	sim = p_sim
	host = p_host
	mats = p_mats
	_layers = layers
	name = "Residents"
	sim.set("host_draws", true)
	var most := {}
	for c: Dictionary in sim.get("citizens"):
		var k := "%s_%d" % [c["look"], int(c["i"]) % CUTS]
		most[k] = int(most.get(k, 0)) + 1
	for k: String in most:
		for lod in [1, 0]:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.use_custom_data = true
			mm.mesh = shape(k.get_slice("_", 0), int(k.get_slice("_", 1)), lod, mats)
			mm.instance_count = int(most[k])
			mm.visible_instance_count = 0
			mm.custom_aabb = AABB(Vector3(-700, -100, -700), Vector3(1400, 700, 1400))
			var mi := MultiMeshInstance3D.new()
			mi.name = "%s_%s" % [k, ["far", "near"][lod]]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (their shadows are things by themselves: shade())
			mi.multimesh = mm
			mi.layers = layers
			mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED     # (they take the light of the room and give none back)
			add_child(mi)
			_mm["%s_%d" % [k, lod]] = mm
	for j in LOADS:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = pack_mesh(j, mats)
		mm.instance_count = 90
		mm.visible_instance_count = 0
		mm.custom_aabb = AABB(Vector3(-700, -100, -700), Vector3(1400, 700, 1400))
		var mi := MultiMeshInstance3D.new()
		mi.name = "Pack%d" % j
		mi.multimesh = mm
		mi.layers = layers
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(mi)
		_packs.append(mm)
	_pack_n.resize(LOADS)
	for j in BODIES:
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var cy := CylinderShape3D.new()
		cy.radius = 0.27
		cy.height = 1.7
		cs.shape = cy
		cs.position.y = 0.85
		b.add_child(cs)
		b.position = Vector3(0, -900.0 - 4.0 * j, 0)
		add_child(b)
		_solid.append(b)


## a dress and a cut as one mesh with three poses in it: stood (the mesh itself), sat (CUSTOM0, its normals CUSTOM2), knelt (1, 3)
static func shape(kind: String, cut: int, lod: int, p_mats: Object) -> ArrayMesh:
	var key := "%s_%d_%d" % [kind, cut, lod]
	if _shapes.has(key) and is_instance_valid(_shapes[key]):
		return _shapes[key]
	var ks: Array = []
	var lit: Dictionary = {}
	for pose: String in ["stand", "sit", "kneel"]:
		var q: RefCounted = Person.build(kind, pose, cut, lod)
		ks.append((q.get("k") as RefCounted).get("bufs"))
		if pose == "stand":
			lit = q.get("ao")
	var am := ArrayMesh.new()
	for mk: String in ks[0]:
		var b: Variant = ks[0][mk]
		var s: Variant = ks[1][mk]
		var k: Variant = ks[2][mk]
		if b.i.is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = b.v
		arr[Mesh.ARRAY_NORMAL] = b.n
		arr[Mesh.ARRAY_TANGENT] = b.t
		arr[Mesh.ARRAY_TEX_UV] = b.u
		arr[Mesh.ARRAY_INDEX] = b.i
		var col := PackedColorArray()
		for a: float in (lit[mk] as PackedFloat32Array):
			col.append(Color(1, 1, 1, a))
		arr[Mesh.ARRAY_COLOR] = col
		assert(s.v.size() == b.v.size() and k.v.size() == b.v.size(), "a pose of %s has other vertices in %s" % [key, mk])
		arr[Mesh.ARRAY_CUSTOM0] = _floats(s.v)
		arr[Mesh.ARRAY_CUSTOM1] = _floats(k.v)
		arr[Mesh.ARRAY_CUSTOM2] = _floats(s.n)
		arr[Mesh.ARRAY_CUSTOM3] = _floats(k.n)
		var fl := 0
		for sh: int in [Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT]:
			fl |= Mesh.ARRAY_CUSTOM_RGB_FLOAT << sh
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fl)
		am.surface_set_material(am.get_surface_count() - 1, p_mats.call("mat", mk))
	_shapes[key] = am
	if lod == 0:      # ... and the same as one plain thing, which is all a shadow asks for
		_shapes["%s_%d_shade" % [kind, cut]] = _merged(ks)
	return am


static var _dark: ShaderMaterial = null
static func _merged(ks: Array) -> ArrayMesh:
	var stood := PackedVector3Array()
	var sat := PackedVector3Array()
	var knelt := PackedVector3Array()
	var ix := PackedInt32Array()
	for mk: String in ks[0]:
		var at := stood.size()
		for q: int in ks[0][mk].i:
			ix.append(at + q)
		stood.append_array(ks[0][mk].v)
		sat.append_array(ks[1][mk].v)
		knelt.append_array(ks[2][mk].v)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = stood
	arr[Mesh.ARRAY_CUSTOM0] = _floats(sat)
	arr[Mesh.ARRAY_CUSTOM1] = _floats(knelt)
	arr[Mesh.ARRAY_INDEX] = ix
	if _dark == null:
		_dark = ShaderMaterial.new()
		_dark.shader = load("res://sanctum/shaders/sn_shade.gdshader")
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	am.surface_set_material(0, _dark)
	return am


## A SHADOW BY ITSELF, one body's, of which nothing else is drawn: a resident's, and the visitor's own (sanctum.gd `_tick_own`). A lamp keeps its
## shadows from frame to frame until something in its light changes. The shadows of the whole crowd drawn as one thing had one box, as wide as
## wherever any of them might be, and breathed with them by the shader's clock: so they lay in the light of every lamp of the building, and each
## of those drew its whole room again in every frame, for nobody (the drum of the Last Light: 550 draw calls for what one sees, 6,379 for
## shadows). Hence a box a body, a shape without a clock, and lay(), which says nothing to the lamps when nothing has changed.
static func shade(kind: String, cut: int, p_mats: Object, layers: int) -> MultiMeshInstance3D:
	shape(kind, cut, 0, p_mats)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _shapes["%s_%d_shade" % [kind, cut]]
	mm.custom_aabb = REACH
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D())
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	mi.layers = layers
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return mi


## puts a shadow where its body is, in its body's pose, if that is more than a hair from where and how it lies. `q`: [the thing, where, how];
## moving the thing is what tells the lamps in reach, so a bow on the spot moves it too, by less than anybody will ever see
static func lay(q: Array, xf: Transform3D, how: Color) -> void:
	var was: Transform3D = q[1]
	var old: Color = q[2]
	if was.origin.distance_squared_to(xf.origin) < 1.0e-5 and was.basis.z.distance_squared_to(xf.basis.z) < 2.0e-5 and absf(how.b - old.b) + absf(how.a - old.a) + absf(how.r - old.r) \
			+ absf(angle_difference(how.g, old.g)) * how.r < 0.012:
		return
	var mi: MultiMeshInstance3D = q[0]
	mi.multimesh.set_instance_custom_data(0, how)
	mi.transform = xf if mi.transform != xf else xf.translated(Vector3(0.0, 0.0002, 0.0))
	q[1] = xf
	q[2] = how


func _shade(id: String, key: String, xf: Transform3D, how: Color) -> void:
	var q: Array = _shades.get(id, [])
	if q.is_empty():
		var idle: Array = _idle.get_or_add(key, [])
		if idle.is_empty():
			var mi := shade(key.get_slice("_", 0), int(key.get_slice("_", 1)), mats, _layers)
			mi.name = "Shade_%s_%d" % [key, get_child_count()]
			add_child(mi)
			idle.append(mi)
		q = [idle.pop_back(), Transform3D(Basis(), Vector3(0, -9000, 0)), Color(), key, 0]
		(q[0] as Node3D).visible = true
		_shades[id] = q
	q[4] = _frame
	lay(q, xf, how)


## WHAT THEY HAVE BROUGHT: they were told it might be some time. A bundle a kind, its foot at y 0, drawn in the kit's own strokes; the
## ones handed in at the hall's door (sn_z_gate.gd `_checked`) are these too
static func pack(p: Kit, kind: int) -> void:
	match kind:
		0, 3:      # a square of cloth tied by its corners round everything
			var key := "pack.a" if kind == 0 else "pack.b"
			var rows: Array = []
			for q: Array in [[0.0, 0.10, 0.0], [0.012, 0.150, 0.0], [0.06, 0.192, 0.010], [0.125, 0.198, 0.022], [0.185, 0.168, 0.045], [0.225, 0.110, 0.080], [0.247, 0.052, 0.12], [0.262, 0.030, 0.10], [0.285, 0.040, 0.10]]:
				var row := PackedVector3Array()
				for i in 41:
					var a := TAU * (i % 40) / 40.0
					var r: float = float(q[1]) * (1.0 + float(q[2]) * 2.4 * cos(a * 4.0 + 0.6) + float(q[2]) * 1.3 * cos(a * 11.0))
					row.append(Vector3(cos(a) * r * 1.12, q[0], sin(a) * r * 0.94))
				rows.append(row)
			p.sheet(key, rows, true, -1.0)
			for s: float in [-1.0, 1.0]:      # the two ears of the knot
				var ear: Array = []
				for q: Array in [[0.0, 0.018, 0.262], [0.05, 0.040, 0.292], [0.10, 0.046, 0.286], [0.155, 0.006, 0.250]]:
					ear.append(PackedVector3Array([Vector3(s * float(q[0]), float(q[2]), -float(q[1])), Vector3(s * float(q[0]), float(q[2]) + 0.020 * float(q[1]) / 0.046, 0.0), Vector3(s * float(q[0]), float(q[2]), float(q[1]))]))
				p.sheet(key, ear, false, 1.0, true)
		1:         # a sleeping mat rolled round a quilt, two cords about it
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.118, -0.30)))
			p.lathe("reed.mat", PackedVector2Array([Vector2(0.0, 0.020), Vector2(0.030, 0.020), Vector2(0.031, 0.0), Vector2(0.052, 0.0), Vector2(0.053, 0.018), Vector2(0.078, 0.018), Vector2(0.079, 0.0), Vector2(0.104, 0.0), Vector2(0.105, 0.012), Vector2(0.118, 0.006), Vector2(0.118, 0.594), Vector2(0.105, 0.588), Vector2(0.104, 0.600), Vector2(0.079, 0.600), Vector2(0.078, 0.582), Vector2(0.053, 0.582), Vector2(0.052, 0.600), Vector2(0.031, 0.600), Vector2(0.030, 0.580), Vector2(0.0, 0.580)]), 20)
			for y: float in [0.14, 0.45]:
				p.lathe("musl", PackedVector2Array([Vector2(0.117, y), Vector2(0.125, y + 0.004), Vector2(0.125, y + 0.018), Vector2(0.117, y + 0.022)]), 20)
			p.pop()
			p.tube("musl", PackedVector3Array([Vector3(0, 0.235, -0.15), Vector3(0, 0.275, -0.08), Vector3(0, 0.282, 0.0), Vector3(0, 0.275, 0.08), Vector3(0, 0.235, 0.15)]), 0.007, 6)
		2:         # a basket with a lid and a bow to carry it by
			var o := func(rx: float, rz: float) -> PackedVector2Array:
				var out := PackedVector2Array()
				for i in 22:
					out.append(Vector2(cos(TAU * i / 22.0) * rx, sin(TAU * i / 22.0) * rz))
				return out
			p.taper("reed.mat", o.call(0.150, 0.108), 0.0, o.call(0.190, 0.138), 0.215, {"bot": false, "top": false, "smooth": true})
			p.taper("wood", o.call(0.199, 0.147), 0.200, o.call(0.199, 0.147), 0.226, {"bot": true, "top": true, "smooth": true})
			p.taper("reed.mat", o.call(0.190, 0.138), 0.226, o.call(0.10, 0.07), 0.252, {"top": true, "smooth": true})
			p.tube("wood", Kit.bend(PackedVector3Array([Vector3(-0.192, 0.20, 0.0), Vector3(-0.186, 0.40, 0.0), Vector3(0.186, 0.40, 0.0), Vector3(0.192, 0.20, 0.0)]), 0.10, 5), 0.009, 6)
		4:         # a brass tray, and what has been asked for this quarter of an hour
			p.bx("brass", -0.235, 0.0, -0.155, 0.235, 0.012, 0.155, 0.0)
			for s: float in [-1.0, 1.0]:
				p.bx("brass", s * 0.235 - 0.006, 0.0, -0.161, s * 0.235 + 0.006, 0.034, 0.161, 0.003)
				p.bx("brass", -0.235, 0.0, s * 0.155 - 0.006, 0.235, 0.034, s * 0.155 + 0.006, 0.003)
			var g := RandomNumberGenerator.new()
			g.seed = 45
			for i in 3:
				for j in [9, 14, 6][i]:
					p.push(Transform3D(Basis(Vector3.UP, g.randf_range(-0.09, 0.09)), Vector3(-0.145 + 0.145 * i + g.randf_range(-0.006, 0.006), 0.013 + 0.0075 * j, g.randf_range(-0.012, 0.012))))
					p.bx("parch", -0.058, 0.0, -0.110, 0.058, 0.0065, 0.110, 0.0, "b")
					p.pop()


static func pack_mesh(kind: int, p_mats: Object) -> ArrayMesh:
	var k := Kit.new()
	pack(k, kind)
	return Kit._mesh(k, p_mats, k.bufs.keys())


## whose bundle, and which; -1: he has nothing with him
func _pack_of(c: Dictionary) -> int:
	if str(c["role"]) != "asker" or float(sim.call("_h", int(c["i"]), 511)) > 0.78:
		return -1
	return int(float(sim.call("_h", int(c["i"]), 512)) * PACKS) % PACKS


## what he has in his arms for somebody else: an usher his tray, a runner his papers on one, a porter a sack. Returns where a dressed body's wrists
## go to hold it ({}: nothing): to the tray's short sides from behind and under, or under the sack
func _draw_load(c: Dictionary, s: Dictionary, b: Basis) -> Dictionary:
	var kind := -1
	if str(c["role"]) == "usher":
		kind = 4 if bool(c.get("tray", false)) else -1
	elif str(c["act"]) == "DELIVER":
		kind = 4 if str((c["job"] as Dictionary).get("g", "")) in ["paper", "files"] else 3
	if kind < 0 or absf(float(s["pose"])) > 0.3 or _pack_n[kind] >= (_packs[kind] as MultiMesh).instance_count:
		return {}
	var at: Vector3 = s["at"]
	var up := Vector3(0.0, 1.045 if kind == 4 else 0.93, 0.315) + Vector3(0, 0.012, 0) * absf(sin(float(s["stride"]) * 0.5)) * float(s["walk"])
	var xf := Transform3D(b.orthonormalized(), at + b * up)
	(_packs[kind] as MultiMesh).set_instance_transform(_pack_n[kind], xf)
	_pack_n[kind] += 1
	var wrist := Vector3(0.235, -0.035, -0.085) if kind == 4 else Vector3(0.150, -0.030, -0.060)
	return {"L": xf * wrist, "R": xf * (wrist * Vector3(-1, 1, 1))}      # (a figure looks along +z: its left is +x)


## the bundle by his right side, or in his right hand while he goes; out of doors only: at the hall's door it is taken off him for a check
func _draw_pack(c: Dictionary, s: Dictionary, b: Basis) -> void:
	if not s.has("pack"):
		s["pack"] = _pack_of(c)
	var kind: int = s["pack"]
	var at: Vector3 = s["at"]
	if kind < 0 or at.z < 270.6 or str(c["side"]) != "near" or _pack_n[kind] >= (_packs[kind] as MultiMesh).instance_count:
		return
	var up := smoothstep(0.05, 0.75, float(s["walk"]))
	var seat := absf(float(s["pose"]))
	var side := Vector3(-0.37 - 0.12 * seat, 0.0, 0.02 + 0.16 * seat).lerp(Vector3(-0.31, 0.40, 0.05 + 0.07 * sin(float(s["stride"]))), up)      # (a figure looks along +z, so his right is -x)
	var p := Vector3(at.x, float(s.get("gy", at.y)), at.z) + b.orthonormalized() * side
	var turn := Basis(Vector3.UP, (float(s["ph"]) * 0.11 - 3.0) * (1.0 - up))
	(_packs[kind] as MultiMesh).set_instance_transform(_pack_n[kind], Transform3D(b.orthonormalized() * turn, p))
	_pack_n[kind] += 1


static func _floats(v: PackedVector3Array) -> PackedFloat32Array:
	return v.to_byte_array().to_float32_array()


func _state(c: Dictionary, cp: Dictionary, seats: RefCounted) -> Dictionary:
	var i := int(c["i"])
	var h: float = sim.call("_h", i, 501)
	var g: float = 0.93 + 0.13 * h if str(c["age"]) == "adult" else 0.92 + 0.06 * h
	var v := 0.90 + 0.18 * float(sim.call("_h", i, 502))
	var wm := 0.025 * (float(sim.call("_h", i, 503)) - 0.5)
	return {"yaw": float(cp["yaw"]), "walk": 0.0, "stride": TAU * h, "bow": 0.0, "pose": 0.0 if not cp.has("seat") else (-1.0 if float((seats.get("by_id") as Dictionary)[str(cp["seat"])]["h"]) < 0.2 else 1.0), "at": cp["pos3"], "tall": g, "tone": Color(v * (1.0 + wm), v, v * (1.0 - wm)), "f": -9, "ph": 60.0 * h}


## every frame, after the sim's: `eye` where one looks from, `shows` whether a point's zone is drawn at all
func draw(dt: float, eye: Vector3, shows: Callable) -> void:
	_frame += 1
	for k: String in _mm:
		_n[k] = 0
	_pack_n.fill(0)
	sim.call("clear_bodies")
	var side: String = sim.get("side_seen")
	var still: bool = sim.call("is_still")
	var clock: float = sim.get("clock_min")
	var seats: RefCounted = sim.get("seats")
	var near: Array = []
	drawn = 0
	for c: Dictionary in sim.get("citizens"):
		if str(c["side"]) != side or bool(c.get("hid", true)):
			_st.erase(c["id"])
			continue
		var at0: Vector3 = c["mv_at"]
		var d := at0.distance_to(eye)
		if d > FAR_M:
			_st.erase(c["id"])
			continue
		var s: Dictionary = _st.get(c["id"], {})
		var body: Dictionary = sim.call("body_of", c)
		if s.is_empty() or (d < 45.0 or (_frame + int(c["i"])) % 3 == 0):
			var cp: Dictionary = sim.call("citizen_pos", c)
			if s.is_empty():
				s = _state(c, cp, seats)
				_st[c["id"]] = s
				s["t"] = _frame
				c.erase("is_at")
			var since := dt * float(maxi(1, _frame - int(s["t"])))
			_pose(c, cp, s, since, still, clock, seats)
			s["t"] = _frame
			s["on"] = bool(shows.call(s["at"]))
			if bool(s["on"]) and not body.is_empty():
				sim.call("embody", c, since, s, cp)
		if not bool(s["on"]):
			continue
		if not body.is_empty():
			drawn += 1
			sim.call("keep_body", c)
			if not s.has("sky") or (_frame + int(c["i"])) % 90 == 0:
				s["sky"] = bool(host.call("under_sky", s["at"]))
			body["shadow_m"] = SHADE_OUT_M if bool(s["sky"]) else SHADE_IN_M
			var held := {}
			if d < PACK_M:
				var turned := Basis(Vector3.UP, float(s["yaw"]))
				_draw_pack(c, s, turned)
				held = _draw_load(c, s, turned)
			_hands(body, held)
			if d < 6.0:
				near.append([d, s["at"], float(s["pose"]), c["id"]])
			continue
		var key := "%s_%d_%d" % [c["look"], int(c["i"]) % CUTS, 1 if d < NEAR_M else 0]
		var j: int = _n[key]
		var mm: MultiMesh = _mm[key]
		_n[key] = j + 1
		drawn += 1
		var b := Basis(Vector3.UP, float(s["yaw"])) * float(s["tall"])
		var how := Color(s["walk"], fposmod(float(s["stride"]), TAU), s["bow"], s["pose"])
		mm.set_instance_transform(j, Transform3D(b, s["at"]))
		mm.set_instance_custom_data(j, how)
		mm.set_instance_color(j, s["tone"])
		if d < SHADE_M:
			_shade(c["id"], key.left(-2), Transform3D(b * Basis.from_scale(SLIM), s["at"]), how)
		if d < PACK_M:
			_draw_pack(c, s, b)
			_draw_load(c, s, b)
		if d < 6.0:
			near.append([d, s["at"], float(s["pose"]), c["id"]])
	for k: String in _mm:
		(_mm[k] as MultiMesh).visible_instance_count = _n[k]
	for j in LOADS:
		(_packs[j] as MultiMesh).visible_instance_count = _pack_n[j]
	for id: String in _shades.keys():
		var q: Array = _shades[id]
		if q[4] != _frame:      # (gone in, gone off, or behind a door)
			(q[0] as Node3D).visible = false
			(_idle[q[3]] as Array).append(q[0])
			_shades.erase(id)
	_solids(near, eye, dt)
	sim.call("step_bodies", eye, dt)


## a dressed body's hands on what it carries ({}: on nothing). It holds the near pose for as long as it does
func _hands(body: Dictionary, held: Dictionary) -> void:
	var fig: Object = body.get("fig")
	if fig == null or (held.is_empty() and (fig.get("hands_on") as Dictionary).is_empty()):
		return
	fig.set("hands_on", held)
	body["near_pose"] = not held.is_empty()


func _pose(c: Dictionary, cp: Dictionary, s: Dictionary, dt: float, still: bool, clock: float, seats: RefCounted) -> void:
	var to: Vector3 = cp["pos3"]
	var moving: bool = cp["moving"] and not still
	var want := 0.0
	var q: Dictionary = (seats.get("by_id") as Dictionary)[str(cp["seat"])] if cp.has("seat") else {}
	if not q.is_empty():
		want = -1.0 if float(q["h"]) < 0.2 else 1.0      # (on a mat one kneels)
	elif not moving and c.has("file") and int((c["file"] as Array)[1]) < 3 and clock >= float(c["t1"]):
		want = -1.0
	s["pose"] = move_toward(float(s["pose"]), want, dt / (1.15 if want >= 0.0 else 1.6))
	var p: float = s["pose"]
	s["gy"] = to.y
	if p != 0.0 and not q.is_empty():
		# hips on the seat: from where he stood to sit down, back over it
		var on := Vector3((q["at"] as Vector3).x, float(q["floor_y"]) + float(q["h"]) - (0.45 if p > 0.0 else 0.0), (q["at"] as Vector3).z)
		to = to.lerp(on, smoothstep(0.0, 1.0, absf(p)))
	var was: Vector3 = s["at"]
	s["at"] = to
	var go := Vector2(to.x - was.x, to.z - was.z).length()
	s["stride"] = float(s["stride"]) + minf(go, 1.0) * TAU / STRIDE_M
	s["walk"] = move_toward(float(s["walk"]), 1.0 if moving and absf(p) < 0.3 else 0.0, dt * 3.2)
	var yaw: float = cp["yaw"]
	var bow := 0.0
	var act := str(c["act"])
	if still:
		bow = 0.92
	elif c.has("greet") and clock < float(c["greet"]):
		var eye: Vector3 = host.call("eye_feet")
		if not cp.has("seat"):
			yaw = atan2(eye.x - to.x, eye.z - to.z)
		bow = 0.55
	elif moving:
		bow = 0.10 if act in ["FETCH", "DELIVER"] else 0.0
	else:
		var ph := float(s["ph"]) + clock * 3.0
		match act:
			"LEAN":
				bow = 0.34 + 0.05 * sin(ph * 0.31)
			"ASK":
				bow = 0.16 + 0.05 * sin(ph * 0.23) if p > -0.5 else 0.30 + 0.24 * smoothstep(0.2, 0.9, sin(ph * 0.5))
			"WORK", "SOCIALIZE":
				# (one talks, the other takes it in; then the other way about)
				bow = 0.05 + 0.13 * smoothstep(0.35, 0.95, sin(ph * 0.42)) if p < 0.5 else 0.10 + 0.05 * sin(ph * 0.7)
			"PAIL", "TEA", "EAT":
				bow = 0.22 + 0.08 * sin(ph * 0.6)
			"SIT":
				bow = 0.10 + 0.05 * sin(ph * 0.2)
	if str(c["age"]) == "elder":
		bow = maxf(bow, 0.17)
	s["bow"] = lerpf(float(s["bow"]), bow, clampf(dt * 2.6, 0.0, 1.0))
	s["yaw"] = lerp_angle(float(s["yaw"]), yaw, clampf(dt * (4.5 if moving else 3.0), 0.0, 1.0))


## the nearest are solid. One who has already walked into the walker is let through until they are apart; and so is one leaned upon: two
## in talk would otherwise hold a visitor between them for as long as they had something to say
const GIVES_S := 0.9
var _lean := {}              # citizen id -> how long the walker has been up against them
func _solids(near: Array, eye: Vector3, dt: float) -> void:
	near.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var lean := {}
	for j in BODIES:
		var b: StaticBody3D = _solid[j]
		if j < near.size():
			var at: Vector3 = near[j][1]
			var q := Vector2(at.x - eye.x, at.z - eye.z).length()
			var t := float(_lean.get(near[j][3], 0.0))
			t = minf(t + dt, 9.0) if q < 0.74 else (t if t >= GIVES_S and q < 1.15 else 0.0)
			lean[near[j][3]] = t
			if q > 0.62 and t < GIVES_S:
				b.position = at
				continue
		b.position = Vector3(0, -900.0 - 4.0 * j, 0)
	_lean = lean


## whom one is looking at, within reach: a citizen drawn here, or {}
func facing(eye: Vector3, fwd: Vector3, reach := 2.6) -> Dictionary:
	var best := {}
	var bs := 0.0
	for id: String in _st:
		var s: Dictionary = _st[id]
		if not bool(s.get("on", false)):
			continue
		var to: Vector3 = (s["at"] as Vector3) + Vector3(0, 1.35 if float(s["pose"]) == 0.0 else 1.0, 0) - eye
		var d := to.length()
		if d > reach or d < 0.05:
			continue
		var k := to.normalized().dot(fwd) - 0.12 * d
		if to.normalized().dot(fwd) > 0.80 and k > bs:
			bs = k
			best = sim.call("_cit", id)
	return best
