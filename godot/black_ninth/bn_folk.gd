extends "res://sanctum/sn_folk.gd"
## THE PEOPLE OF THE BLACK NINTH DRAWN (PLAN.md, section 6): the Sanctum's crowd (one mesh a dress with three poses in it, a MultiMesh a dress and a cut, the shader does
## the walking), in this house's wool (bn_sim_person.gd), and four things the Sanctum had no use for:
##   out of doors one sees a file on the road a long way off, and after dark one sees its lanterns;
##   what somebody carries is on his back as what it is: a pack, a sack, a bale, bars; and it weighs what the sim says;
##   who is asleep lies under his blanket on the bed he has (where the zone draws its own sleepers, nobody is drawn twice);
##   and who rides, once the stair is behind him, sits on his horse (bn_sim_beasts.gd, which this file keeps).
## WHERE somebody is comes from the sim, and nothing here moves anybody.
##
## THE LAMPS. A body that casts a shadow makes every shadowed lamp in reach draw its room again. So the figures cast none; the nearest dozen throw one that is a thing by
## itself (the Sanctum's shade()), and in the dojo it is in Kit.STANDS too: there the lamps on the floor throw everybody on the wall, four metres high. In the tower
## only those on one's own storey do: through a hatch one sees a lamp and a floor, and not whose shadow is on it.

const Man := preload("res://black_ninth/bn_sim_person.gd")
const Props := preload("res://black_ninth/bn_props.gd")
const Beasts := preload("res://black_ninth/bn_sim_beasts.gd")
const PEOPLE := 1 << 19
const OPEN := ["", "court", "gorge", "shell", "kora", "mouth"]      # where there is sky over them
const TOWER := ["s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9"]
const OUT_M := 330.0
const IN_M := 78.0
const FINE_N := 26                     # so many of the nearest are drawn finely
const SHADES := 12
const SHADE_NEAR := 26.0      # whose shadow is drawn (the Sanctum: 45 m): nobody sees one at thirty, and the lamp it is thrown by draws all that is in its reach again for it
const THINGS_M := 70.0
const LIGHT_M := 330.0
const LAMPS := 5
const OWN := [[1.0, 0.0, 1.0], [0.35, 0.0, 0.5], [0.8, 0.30, 0.8], [1.25, 0.10, 1.4], [0.6, 0.16, 1.7]]      # how one kneels: how much of what the others do with their backs, how bent besides, how askew
const OIL := Color(1.0, 0.62, 0.30)
## what is in somebody's hands or on his back: the numbers of their meshes. In the figure's own axes; but the lantern hangs from its origin, and the last four are for the
## beasts: a pack, a sack and a bale on their origin, and a rope one metre long toward +z
enum { PACK, SACK, BALE, BARS, TRAY, SKINS, BOWL, BROOM, LAMP, STAFF, COFFER, HIDE, FULL, BOLT, ROPE }
const HANDS_N := 15
const AS := {"barley": SACK, "charcoal": SACK, "salt": SACK, "dung": SACK, "cloth": BALE, "iron": BARS, "ironwork": BARS, "water": SKINS, "gold": COFFER}

var beasts: Node3D = null
var _zone := {}                        # citizen id -> [the zone he is in, when that was looked up, where]
var _bed := {}                         # "variant_lod" -> MultiMesh
var _bed_n := {}
var _lamps: Array = []
var _hung: Array = []                  # where a lantern burns this frame


func setup(p_sim: Node3D, p_host: Node3D, p_mats: Object, _all: int) -> void:
	sim = p_sim
	if sim.get("citizens") is Array and "folk" in sim:
		sim.set("folk", self)
	host = p_host
	mats = p_mats
	_layers = PEOPLE
	name = "Residents"
	Man.materials(mats)
	var most := {}
	for c: Dictionary in sim.get("citizens"):
		for look: String in ([c["look"]] + (["bnpilgrim"] if str(c["role"]) == "shadow" else []) + (["bnabbot"] if str(c["role"]) == "abbot" else [])):
			var k := "%s_%d" % [look, int(c["i"]) % CUTS]
			most[k] = int(most.get(k, 0)) + 1
	for k: String in most:
		for lod in [1, 0]:
			var mm := _many(form(k.get_slice("_", 0), int(k.get_slice("_", 1)), lod, mats), int(most[k]), "%s_%s" % [k, ["far", "near"][lod]], true)
			_mm["%s_%d" % [k, lod]] = mm
	for v in 3:
		for lod in 2:
			_bed["%d_%d" % [v, lod]] = _many(_plain(Man.sleeper(v, lod == 1)), 40, "Asleep%d_%d" % [v, lod], false)
	for j in HANDS_N:
		_packs.append(_many(_plain(thing(j)), 60, "Thing%d" % j, false))
	_pack_n.resize(HANDS_N)
	for j in BODIES:
		var b := StaticBody3D.new()
		b.name = "Person%d" % j      # (the walk test looks for these: a man at his post is not a wall)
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
	for j in LAMPS:
		var l := OmniLight3D.new()
		l.light_color = OIL
		l.light_energy = 2.2
		l.omni_range = 8.0
		l.omni_attenuation = 1.2
		l.light_specular = 0.2
		l.light_volumetric_fog_energy = 0.5
		l.shadow_enabled = false
		l.visible = false
		add_child(l)
		_lamps.append(l)
	beasts = Beasts.new()
	beasts.call("setup", sim, host, mats)
	add_child(beasts)


func _many(mesh: Mesh, n: int, p_name: String, posed: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = posed
	mm.use_custom_data = posed
	mm.mesh = mesh
	mm.instance_count = n
	mm.visible_instance_count = 0
	mm.custom_aabb = AABB(Vector3(-200, -80, -200), Vector3(600, 220, 700))
	var mi := MultiMeshInstance3D.new()
	mi.name = p_name
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = PEOPLE
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(mi)
	return mm


func _plain(k: RefCounted) -> ArrayMesh:
	return Kit._mesh(k, mats, (k.get("bufs") as Dictionary).keys())


# ------------------------------------------------------------------ the figures
## a dress and a cut as one mesh with three poses in it (the parent's shape(), of this house's people), laid where the parent's shape(), its shade() and the outlines
## of sn_touch.gd look for it. From far off it is one thing in one cloth, whose colour is in its corners: a file of forty is then one stroke and not two hundred
static func form(kind: String, cut: int, lod: int, p_mats: Object) -> ArrayMesh:
	var key := "%s_%d_%d" % [kind, cut, lod]
	if _shapes.has(key) and is_instance_valid(_shapes[key]):
		return _shapes[key]
	var ks: Array = []
	var lit: Dictionary = {}
	for pose: String in ["stand", "sit", "kneel"]:
		var q: RefCounted = Man.form(kind, pose, cut, lod)
		ks.append((q.get("k") as RefCounted).get("bufs"))
		if pose == "stand":
			lit = q.get("ao")
	var am := ArrayMesh.new()
	var one := {}      # (the far one: everything in one bag)
	for mk: String in ks[0]:
		var b: Variant = ks[0][mk]
		if b.i.is_empty():
			continue
		var s: Variant = ks[1][mk]
		var k: Variant = ks[2][mk]
		assert(s.v.size() == b.v.size() and k.v.size() == b.v.size(), "a pose of %s has other vertices in %s" % [key, mk])
		var tint := Man.hue(mk) if lod == 0 else Color.WHITE
		var col := PackedColorArray()
		for a: float in (lit[mk] as PackedFloat32Array):
			col.append(Color(tint.r, tint.g, tint.b, a))
		if lod == 1:
			_surface(am, [b.v, b.n, b.t, b.u, b.i, col, s.v, k.v, s.n, k.n], p_mats.call("mat", mk))
			continue
		if one.is_empty():
			one = {"v": PackedVector3Array(), "n": PackedVector3Array(), "t": PackedFloat32Array(), "u": PackedVector2Array(), "i": PackedInt32Array(), "c": PackedColorArray(), "sv": PackedVector3Array(), "kv": PackedVector3Array(),
				"sn": PackedVector3Array(), "kn": PackedVector3Array()}
		var at: int = (one["v"] as PackedVector3Array).size()
		var ix: PackedInt32Array = one["i"]
		for q: int in b.i:
			ix.append(at + q)
		one["i"] = ix
		for q: Array in [["v", b.v], ["n", b.n], ["sv", s.v], ["kv", k.v], ["sn", s.n], ["kn", k.n]]:
			var a: PackedVector3Array = one[q[0]]
			a.append_array(q[1])
			one[q[0]] = a
		var t: PackedFloat32Array = one["t"]
		t.append_array(b.t)
		one["t"] = t
		var u: PackedVector2Array = one["u"]
		u.append_array(b.u)
		one["u"] = u
		var c: PackedColorArray = one["c"]
		c.append_array(col)
		one["c"] = c
	if not one.is_empty():
		_surface(am, [one["v"], one["n"], one["t"], one["u"], one["i"], one["c"], one["sv"], one["kv"], one["sn"], one["kn"]], p_mats.call("mat", "robe.far"))
	_shapes[key] = am
	if lod == 0:
		_shapes["%s_%d_shade" % [kind, cut]] = _merged(ks)
	return am


static func _surface(am: ArrayMesh, q: Array, mat: Material) -> void:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = q[0]
	arr[Mesh.ARRAY_NORMAL] = q[1]
	arr[Mesh.ARRAY_TANGENT] = q[2]
	arr[Mesh.ARRAY_TEX_UV] = q[3]
	arr[Mesh.ARRAY_INDEX] = q[4]
	arr[Mesh.ARRAY_COLOR] = q[5]
	var fl := 0
	for j in 4:
		arr[Mesh.ARRAY_CUSTOM0 + j] = _floats(q[6 + j])
		fl |= Mesh.ARRAY_CUSTOM_RGB_FLOAT << [Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT, Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT][j]
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fl)
	am.surface_set_material(am.get_surface_count() - 1, mat)


# ------------------------------------------------------------------ what they have with them
## one of the things above, in the kit's own strokes. What is carried is in the figure's axes (facing +z, his right hand at -x), standing
static func thing(kind: int) -> RefCounted:
	var k := Kit.new()
	var W := func(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
	match kind:
		PACK:      # forty-five kilograms sewn into a hide, and the band of it over the brow
			k.push(Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(0, 1.17, -0.205)))
			_hide(k)
			k.pop()
			_band(k, 0.20, 1.40)
		SACK:
			k.push(Transform3D(Basis(Vector3(0.10, 0.99, 0.0).normalized(), Vector3(0.0, 0.0, -1.0), Vector3(-0.99, 0.10, 0.0).normalized()), Vector3(0.02, 1.19, -0.17)))
			k.bufs.merge(_part(Props.sack(k, 1), k))
			k.pop()
			_band(k, 0.12, 1.50)
		BALE:
			_roll(k, Vector3(0, 1.10, -0.31), "c.black", 0.155, 0.86)
			_roll(k, Vector3(0, 1.38, -0.28), "c.rug", 0.125, 0.80)
			_band(k, 0.24, 1.44)
		BARS:      # on the right shoulder, one hand over them
			for j in 4:
				var x := -0.185 - 0.034 * (j % 2)
				var y := 1.485 + 0.024 * floorf(j / 2.0)
				k.bx("n.iron", x - 0.015, y, -0.62 + 0.03 * j, x + 0.015, y + 0.021, 0.58 - 0.02 * j, 0.002, "")
			k.bx("c.sack", -0.265, 1.452, -0.10, -0.135, 1.486, 0.12, 0.012, "")
		TRAY:
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.045, 0.315)))
			pack(k, 4)
			k.pop()
		SKINS:      # two of them, by a strap; they are never quite tight
			for s: float in [-1.0, 1.0]:
				var rows: Array = []
				for q: Array in [[0.0, 0.012], [0.03, 0.075], [0.11, 0.118], [0.22, 0.128], [0.33, 0.108], [0.42, 0.062], [0.47, 0.026], [0.52, 0.030]]:
					var row := PackedVector3Array()
					for i in 17:
						var a := TAU * (i % 16) / 16.0
						row.append(Vector3(s * 0.145 + cos(a) * float(q[1]) * 1.02, 0.86 + float(q[0]), -0.285 + sin(a) * float(q[1]) * 0.86 - 0.02 * sin(PI * float(q[0]) / 0.5)))
					rows.append(row)
				k.sheet("n.hide", rows, true, -1.0)
				k.tube("n.ropek", PackedVector3Array([W.call(s * 0.145, 1.34, -0.28), W.call(s * 0.16, 1.45, -0.13), W.call(s * 0.17, 1.47, 0.02), W.call(s * 0.13, 1.30, 0.17)]), 0.011, 5)
		BOWL:
			k.lathe("n.pale", PackedVector2Array([Vector2(0.0, 1.045), Vector2(0.030, 1.045), Vector2(0.034, 1.056), Vector2(0.062, 1.080), Vector2(0.070, 1.106), Vector2(0.066, 1.106), Vector2(0.056, 1.082), Vector2(0.0, 1.078)]), 14)
			for key: String in k.bufs:
				var b: Variant = k.bufs[key]
				for i in b.v.size():
					b.v[i] = b.v[i] + Vector3(0.0, 0.0, 0.285)
		BROOM:
			k.push(Transform3D(Basis(Vector3.RIGHT, -0.40) * Basis(Vector3.BACK, 0.10), Vector3(0.02, 0.0, 0.62)))
			k.bufs.merge(_part(Props.broom(k), k))
			k.pop()
		LAMP:
			_lantern(k, 0.075)
		STAFF:
			k.tube("n.tar", PackedVector3Array([W.call(-0.36, 0.0, 0.17), W.call(-0.335, 0.95, 0.19), W.call(-0.32, 1.86, 0.20)]), PackedFloat32Array([0.015, 0.017, 0.014]), 8, true)
			for y: float in [0.06, 1.80]:
				k.push(Transform3D(Basis.IDENTITY, Vector3(-0.36 + 0.021 * y, y, 0.17 + 0.016 * y)))
				k.lathe("n.iron", PackedVector2Array([Vector2(0.0, -0.04), Vector2(0.018, -0.04), Vector2(0.019, 0.05), Vector2(0.0, 0.05)]), 10)
				k.pop()
		COFFER:      # it is small, and he walks as if it were not
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.985, 0.315)))
			k.bx("n.lacr", -0.15, 0.0, -0.09, 0.15, 0.17, 0.09, 0.008, "")
			for x: float in [-0.10, 0.10]:
				k.bx("n.iron", x - 0.014, -0.003, -0.094, x + 0.014, 0.175, 0.094, 0.002, "")
			k.pop()
		HIDE:
			_hide(k)
		FULL:
			k.bufs.merge(_part(Props.sack(k, 0), k))
		BOLT:
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0.155, 0)))
			_roll(k, Vector3.ZERO, "c.black", 0.155, 0.80)
			k.pop()
		ROPE:
			var pts := PackedVector3Array()
			for j in 9:
				pts.append(Vector3(0, -0.16 * sin(PI * j / 8.0), j / 8.0))
			k.tube("n.ropek", pts, 0.0075, 5)
	k.parts.clear()
	k.puts.clear()
	return k


## a part of somebody else's, drawn once more in the frame one is in
static func _part(name: String, k: RefCounted) -> Dictionary:
	var out := {}
	var p: RefCounted = (k.get("parts") as Dictionary)[name]
	var xf: Transform3D = k.get("xf")
	for key: String in p.get("bufs"):
		var b: Variant = p.get("bufs")[key]
		var v := PackedVector3Array()
		for q: Vector3 in b.v:
			v.append(xf * q)
		var n := PackedVector3Array()
		for q: Vector3 in b.n:
			n.append((xf.basis * q).normalized())
		var t: PackedFloat32Array = b.t
		for i in t.size() / 4:
			var q := (xf.basis * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])).normalized()
			t[i * 4] = q.x
			t[i * 4 + 1] = q.y
			t[i * 4 + 2] = q.z
		b.v = v
		b.n = n
		b.t = t
		out[key] = b
	return out


## the house's own pack, as it lies in the lower court (bn_court_week.gd _pack): 0.66 by 0.52, 0.29 high
static func _hide(k: Kit) -> void:
	k.bx("n.hide", -0.33, 0.0, -0.26, 0.33, 0.29, 0.26, 0.045, "")
	for x: float in [-0.17, 0.17]:
		k.bx("n.ropek", x - 0.012, -0.004, -0.268, x + 0.012, 0.297, 0.268, 0.004, "")
	k.bx("n.ropek", -0.338, 0.13, -0.268, 0.338, 0.153, 0.268, 0.004, "")


## the band that goes over the brow of whoever carries on his back: from the load's shoulders, over the turban's edge
static func _band(k: Kit, x: float, y: float) -> void:
	for s: float in [-1.0, 1.0]:
		k.tube("n.ropek", PackedVector3Array([Vector3(s * x, y, -0.20), Vector3(s * 0.135, 1.55, -0.06), Vector3(s * 0.112, 1.665, 0.045)]), 0.009, 5)
	k.sheet("n.ropek", [PackedVector3Array([Vector3(-0.114, 1.645, 0.04), Vector3(-0.08, 1.655, 0.115), Vector3(0.0, 1.66, 0.145), Vector3(0.08, 1.655, 0.115), Vector3(0.114, 1.645, 0.04)]),
		PackedVector3Array([Vector3(-0.114, 1.69, 0.03), Vector3(-0.08, 1.70, 0.105), Vector3(0.0, 1.705, 0.133), Vector3(0.08, 1.70, 0.105), Vector3(0.114, 1.69, 0.03)])], false, 1.0, true)


static func _roll(k: Kit, p: Vector3, key: String, r: float, l: float) -> void:
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), p + Vector3(l * 0.5, 0, 0)))
	k.lathe(key, PackedVector2Array([Vector2(0.0, 0.0), Vector2(r * 0.5, 0.012), Vector2(r * 0.94, 0.0), Vector2(r, 0.02), Vector2(r, l - 0.02), Vector2(r * 0.94, l), Vector2(r * 0.5, l - 0.012), Vector2(0.0, l)]), 20)
	for y: float in [l * 0.22, l * 0.78]:
		k.lathe("n.ropek", PackedVector2Array([Vector2(r - 0.002, y - 0.010), Vector2(r + 0.008, y), Vector2(r - 0.002, y + 0.010)]), 18)
	k.pop()


## it hangs from its origin by a ring: oiled paper on five ribs, a foot and a lid of black tin
static func _lantern(k: Kit, r: float) -> void:
	k.lathe("p.oil", PackedVector2Array([Vector2(r * 0.72, -0.335), Vector2(r * 0.96, -0.30), Vector2(r, -0.235), Vector2(r * 0.96, -0.17), Vector2(r * 0.72, -0.135)]), 14)
	k.lathe("n.iron", PackedVector2Array([Vector2(0.0, -0.36), Vector2(r * 0.62, -0.36), Vector2(r * 0.80, -0.345), Vector2(r * 0.80, -0.33), Vector2(0.0, -0.33)]), 14)
	k.lathe("n.iron", PackedVector2Array([Vector2(r * 0.80, -0.14), Vector2(r * 0.80, -0.128), Vector2(r * 0.46, -0.10), Vector2(0.016, -0.088), Vector2(0.0, -0.088)]), 14)
	k.tube("n.iron", PackedVector3Array([Vector3(-r * 0.62, -0.13, 0), Vector3(-r * 0.42, -0.02, 0), Vector3(0, 0.0, 0), Vector3(r * 0.42, -0.02, 0), Vector3(r * 0.62, -0.13, 0)]), 0.0035, 5)


## a thing more this frame; false when there are none left. (bn_sim_beasts.gd asks as well)
func add(kind: int, xf: Transform3D) -> bool:
	var mm: MultiMesh = _packs[kind]
	if _pack_n[kind] >= mm.instance_count:
		return false
	mm.set_instance_transform(_pack_n[kind], xf)
	_pack_n[kind] += 1
	return true


func add_lamp(at: Vector3, yaw: float) -> void:
	if add(LAMP, Transform3D(Basis(Vector3.UP, yaw), at)):
		_hung.append(at + Vector3(0, -0.22, 0))


func same_floor(zone: String) -> bool:
	return not zone in TOWER or zone == str(host.get("active"))


## on what layers a shadow lies: his own zone's, and not the people's. A lamp hears of whatever moves on a layer its LIGHT is for (what its shadow leaves out does not count: measured), so on
## the people's layer one man turning over in his net had every lamp of the storey under him drawn again, with two hundred coats in their reach
func under_him(zone: String) -> int:
	var z: Node3D = (host.get("zones") as Dictionary).get(zone)
	return (int(z.call("layers")) if z != null else PEOPLE) | (Kit.STANDS if zone == "dojo" else 0)


## and a whole figure: the people's, but for the storeys of the tower, which one goes from one to the other in the dark of the wall
func round_him(zone: String) -> int:
	return under_him(zone) if zone in TOWER else PEOPLE | (Kit.STANDS if zone == "dojo" else 0)


# ------------------------------------------------------------------ every frame, after the sim's
func draw(dt: float, eye: Vector3, _shows: Callable) -> void:
	_frame += 1
	for k: String in _mm:
		_n[k] = 0
	for k: String in _bed:
		_bed_n[k] = 0
	_pack_n.fill(0)
	_hung.clear()
	var pool: Dictionary = sim.call("in_pool")
	var clock: float = sim.get("clock_min")
	var hr := fposmod(clock / 60.0, 24.0)
	var dark := hr < 6.6 or hr > 17.6 or _planet() > 0.6
	var seen: Array = []
	drawn = 0
	for c: Dictionary in sim.get("citizens"):
		var cp: Dictionary = c["cp"]
		var at0: Vector3 = cp["pos3"]
		var d := at0.distance_to(eye)
		if not bool(cp["drawn"]) or d > OUT_M:
			_st.erase(c["id"])
			continue
		var z := zone_at(c["id"], at0, int(c["i"]))
		if d > IN_M and not z in OPEN or not shown(z):
			_st.erase(c["id"])
			continue
		var there := not bool(cp["moving"]) and clock >= float(c["t1"])
		if there and str((c["what"] as Dictionary).get("pose", "")) == "lie" and str(c["act"]) != "WAIT":
			_st.erase(c["id"])
			_asleep(c, at0, d)
			continue
		var s: Dictionary = _st.get(c["id"], {})
		var fresh := s.is_empty()
		if fresh:
			s = _begin(c, cp, there)
			s["t"] = _frame
			_st[c["id"]] = s
		if fresh or d < 45.0 or (_frame + int(c["i"])) % 3 == 0:
			_move(c, cp, s, dt * float(maxi(1, _frame - int(s["t"]))), clock, there, eye)
			s["t"] = _frame
		s["on"] = true
		s["zone"] = z
		seen.append([d, c, s])
	seen.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var near: Array = []
	var fine := 0
	var shades := int(sim.get("pool_shades")) if sim.get("pool_shades") != null else 0
	for q: Array in seen:
		var d: float = q[0]
		var c: Dictionary = q[1]
		var s: Dictionary = q[2]
		var b := Basis(Vector3.UP, float(s["yaw"])) * float(s["tall"])
		if not pool.has(c["id"]):
			var close := d < NEAR_M and fine < FINE_N
			fine += int(close)
			var kc := "%s_%d" % [c["look"], int(c["i"]) % CUTS]
			var key := "%s_%d" % [kc, int(close)]
			var j: int = _n[key]
			var mm: MultiMesh = _mm[key]
			if j < mm.instance_count:
				_n[key] = j + 1
				drawn += 1
				var how := Color(s["walk"], fposmod(float(s["stride"]), TAU), s["bow"], s["pose"])
				mm.set_instance_transform(j, Transform3D(b, s["at"]))
				mm.set_instance_custom_data(j, how)
				mm.set_instance_color(j, s["tone"])
				if d < (SHADE_NEAR + 3.0 if _shades.has(c["id"]) else SHADE_NEAR) and shades < SHADES and same_floor(str(s["zone"])):
					shades += 1
					_shade(c["id"], kc, Transform3D(b * Basis.from_scale(SLIM), s["at"]), how)
					var mi: VisualInstance3D = _shades[c["id"]][0]
					var on := under_him(str(s["zone"]))
					if mi.layers != on:
						mi.layers = on
		if d < THINGS_M or dark and str(s["zone"]) in OPEN:
			_with_him(c, s, b, clock, d, dark, pool.has(c["id"]))
		if d < 6.0:
			near.append([d, s["at"], float(s["pose"]), c["id"]])
	if beasts != null:
		beasts.call("draw", dt, eye, self, dark)
	for k: String in _mm:
		(_mm[k] as MultiMesh).visible_instance_count = _n[k]
	for k: String in _bed:
		(_bed[k] as MultiMesh).visible_instance_count = _bed_n[k]
	for j in HANDS_N:
		(_packs[j] as MultiMesh).visible_instance_count = _pack_n[j]
	for id: String in _shades.keys():
		var q: Array = _shades[id]
		if q[4] != _frame:
			(q[0] as Node3D).visible = false
			(_idle[q[3]] as Array).append(q[0])
			_shades.erase(id)
	_solids(near, eye, dt)
	_light(eye)


## how much of the sun is behind the ringed planet: every forenoon there is an hour of night, and one lights one's lantern for it
func _planet() -> float:
	var sky: Object = host.get("sky") if host != null else null
	return float((sky.get("state") as Dictionary).get("eclipse", 0.0)) if sky != null and sky.get("state") is Dictionary else 0.0


## which zone something is in: looked up when it has gone three metres, or once in a while
func zone_at(id: String, p: Vector3, i: int) -> String:
	var q: Array = _zone.get(id, [])
	if q.is_empty() or _frame > int(q[1]) or (q[2] as Vector3).distance_squared_to(p) > 9.0:
		q = [host.call("zone_of", p + Vector3(0, 0.8, 0)), _frame + 40 + i % 11, p]
		_zone[id] = q
	return q[0]


func shown(z: String) -> bool:
	var zones: Dictionary = host.get("zones")
	return z == "" or zones.has(z) and (zones[z] as Node3D).visible


## the five nearest lanterns give light. (Without shadows: they swing)
func _light(eye: Vector3) -> void:
	_hung.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(eye) < b.distance_squared_to(eye))
	for j in LAMPS:
		var l: OmniLight3D = _lamps[j]
		var on := j < _hung.size() and (_hung[j] as Vector3).distance_to(eye) < 90.0
		l.visible = on
		if on:
			l.position = _hung[j]


## one who is asleep: under his blanket, if it is for us to draw him
func _asleep(c: Dictionary, at: Vector3, d: float) -> void:
	var yaw := float(c["cp"]["yaw"])
	if str(c["on"]) == "bed":
		if str(c["bed_drawn"]) != "us":
			return
		at = c["bed"]
		yaw = float(c["bed_yaw"])
	var key := "%d_%d" % [int(c["i"]) % 3, int(d < 14.0)]
	var j: int = _bed_n[key]
	if j >= (_bed[key] as MultiMesh).instance_count or d > IN_M:
		return
	(_bed[key] as MultiMesh).set_instance_transform(j, Transform3D(Basis(Vector3.UP, yaw), at - Vector3(sin(yaw), 0, cos(yaw)) * 0.80))
	_bed_n[key] = j + 1


# ------------------------------------------------------------------ how somebody stands, sits, kneels, bows
func _begin(c: Dictionary, cp: Dictionary, there: bool) -> Dictionary:
	var i := int(c["i"])
	var h: float = sim.call("_h", i, 501)
	var g: float = 0.93 + 0.12 * h if str(c["age"]) == "adult" else 0.91 + 0.06 * h
	var v := 0.88 + 0.20 * float(sim.call("_h", i, 502))
	var wm := 0.03 * (float(sim.call("_h", i, 503)) - 0.5)
	return {"yaw": float(cp["yaw"]), "walk": 0.0, "stride": TAU * h, "bow": 0.0, "pose": _pose_of(c) if there else 0.0, "at": cp["pos3"], "tall": g, "tone": Color(v * (1.0 + wm), v, v * (1.0 - wm)), "ph": 60.0 * h,
			"own": int(5.0 * float(sim.call("_h", i, 504))) % 5, "skew": 0.42 * (float(sim.call("_h", i, 505)) - 0.5)}


## 1 on a seat, -1 on the floor or a mat, 0 on his feet
static func _pose_of(c: Dictionary) -> float:
	var w: Dictionary = c["what"]
	if str(c["act"]) == "WAIT":
		return 0.0
	match str(w.get("pose", "stand")):
		"sit":
			return 1.0 if float(w.get("h", 0.0)) >= 0.3 else -1.0
		"kneel":
			return -1.0
	return 0.0


func _move(c: Dictionary, cp: Dictionary, s: Dictionary, dt: float, clock: float, there: bool, eye: Vector3) -> void:
	var to: Vector3 = cp["pos3"]
	var moving: bool = cp["moving"]
	var h := float((c["what"] as Dictionary).get("h", 0.0))
	var want := _pose_of(c) if there else 0.0
	var up: Dictionary = beasts.call("saddle", c) if beasts != null and not there else {}
	if not up.is_empty():
		want = 1.0
	s["pose"] = move_toward(float(s["pose"]), want, dt / (1.1 if want >= 0.0 else 1.5))
	var p: float = s["pose"]
	s["gy"] = to.y
	if p != 0.0:
		var k := smoothstep(0.0, 1.0, absf(p))
		if not up.is_empty():
			to = to.lerp(up["at"], k)
		else:
			to.y += (h - (0.45 if p > 0.0 else 0.0)) * k
	var was: Vector3 = s["at"]
	s["at"] = to
	var go := Vector2(to.x - was.x, to.z - was.z).length()
	s["stride"] = float(s["stride"]) + minf(go, 1.0) * TAU / STRIDE_M
	s["walk"] = move_toward(float(s["walk"]), 1.0 if moving and absf(p) < 0.3 else 0.0, dt * 3.2)
	var yaw: float = cp["yaw"] if up.is_empty() else up["yaw"]
	var bow := 0.0
	var act := str(c["act"])
	var d := Vector2(eye.x - to.x, eye.z - to.z).length()
	if c.has("greet") and clock < float(c["greet"]):
		if absf(p) < 0.3:
			yaw = atan2(eye.x - to.x, eye.z - to.z)
		bow = 0.10 if str(c["role"]) in ["abbot", "hand", "captive"] else 0.34
	elif not moving and d < 8.0 and bool(c["resident"]) and not str(c["role"]) in ["abbot", "captive", "keeper"] and absf(eye.y - to.y - 1.5) < 2.0 and (bool(host.call("has", "mask")) or bool(host.call("has", "guest.gone"))) \
			and not act in ["TRAIN", "PRESIDE", "SING"]:
		# whoever has that face on, or has let the Guest go: they do not look up
		if absf(p) < 0.3:
			yaw = atan2(eye.x - to.x, eye.z - to.z)
		bow = 0.72
	elif moving:
		bow = 0.16 if not (c["load"] as Dictionary).is_empty() else (0.22 if clock < float(c["hurt"]) else 0.0)
	else:
		bow = _busy(c, act, float(s["ph"]) + clock * 3.0, p)
	if str(c["age"]) == "elder":
		bow = maxf(bow, 0.15)
	if not moving and p <= -0.5:      # nobody kneels like his neighbour (a critic counted one man forty times): one bolt upright, one asleep on his chin, one with a bad hip
		var own: int = s["own"]
		bow = maxf(0.0, bow * OWN[own][0] + OWN[own][1])
		yaw += float(s["skew"]) * float(OWN[own][2])
	s["bow"] = lerpf(float(s["bow"]), bow, clampf(dt * 2.6, 0.0, 1.0))
	s["yaw"] = lerp_angle(float(s["yaw"]), yaw, clampf(dt * (4.5 if moving else 3.0), 0.0, 1.0))


## what one does with one's back all day
static func _busy(c: Dictionary, act: String, ph: float, p: float) -> float:
	match str((c["what"] as Dictionary).get("do", "")):
		"sweep", "shovel", "scrub":
			return 0.26 + 0.07 * sin(ph * 1.7)
		"stir", "dip", "dye", "pour", "wash", "lift", "feed", "cook":
			return 0.30 + 0.12 * sin(ph * 1.1)
		"work", "hammer", "forge", "grind", "mend", "write", "count", "fold", "light", "bellows":
			return 0.20 + 0.06 * sin(ph * 1.4)
		"sing", "chant":
			return 0.14 + 0.09 * sin(ph * 0.25)
		"form", "drill":
			return 0.05 + 0.22 * smoothstep(0.55, 0.95, sin(ph * 0.55))      # (all of them at once: it is the same clock)
		"spar":
			return 0.12 + 0.12 * sin(ph * 1.9)
		"pray", "bow":
			return 0.30 + 0.34 * smoothstep(0.2, 0.9, sin(ph * 0.5))
		"guard", "watch":
			return 0.0
	match act:
		"EAT", "DRINK":
			return 0.20 + 0.09 * sin(ph * 0.6)
		"TALK", "SELL", "BUY", "DICE", "PLAY":
			return 0.03 + 0.12 * smoothstep(0.35, 0.95, sin(ph * 0.42))
		"PRAY":
			return 0.34 + 0.30 * smoothstep(0.2, 0.9, sin(ph * 0.5))
	return 0.04 + 0.04 * sin(ph * 0.2) if p == 0.0 else 0.09 + 0.05 * sin(ph * 0.2)


## what he carries, and what he has in his hands for what he is doing
func _with_him(c: Dictionary, s: Dictionary, b: Basis, clock: float, d: float, dark: bool, dressed := false) -> void:
	var p: float = s["pose"]
	var at: Vector3 = s["at"]
	var lean := float(s["bow"]) * 0.62 + float(s["walk"]) * 0.045
	var hip := lerpf(0.95, 0.54, maxf(p, 0.0)) if p >= 0.0 else lerpf(0.95, 0.24, -p)
	var T := Transform3D(b, at) * Transform3D(Basis(Vector3.RIGHT, lean), Vector3(0, hip, 0)) * Transform3D(Basis.IDENTITY, Vector3(0, -hip, 0))
	var up := absf(p) < 0.3
	var full := false
	if up and d < THINGS_M:
		var L: Dictionary = c["load"]
		var g := ""
		var kg := 0.0
		for q: String in L:
			kg += float(L[q])
			if g == "" or float(L[q]) > float(L[g]):
				g = q
		if not (c["tray"] as Dictionary).is_empty():
			full = add(TRAY, T)
		elif kg > 1.5:
			full = add(int(AS.get(g, PACK)), T)
	var act := str(c["act"])
	var there := float(s["walk"]) < 0.2
	if d < 22.0 and not full and not dressed:      # (a dressed one has his own hands: bn_sim_bodies.gd)
		match str((c["what"] as Dictionary).get("do", "")) if act != "WAIT" else "":
			"sweep":
				if str(c["look"]) != "bnsweeper" and up:
					var a := 0.45 * sin(float(s["ph"]) + clock * 5.1)
					add(BROOM, Transform3D(b * Basis(Vector3.UP, a), at))
			"guard":
				if there and str(c["role"]) == "ronin" and up:
					add(STAFF, Transform3D(b, at))
		if act in ["EAT", "DRINK"] and there and clock >= float(c["t1"]):
			add(BOWL, T * Transform3D(Basis.IDENTITY, Vector3(0, -0.43 * maxf(p, 0.0) - 0.62 * maxf(-p, 0.0), 0.05 * absf(p))))
	# after dark whoever leads a beast, or goes about in the open by himself, has a lantern
	if dark and str(s["zone"]) in OPEN and float(s["walk"]) > 0.5 and not str(c["look"]) in ["bnshadow", "bnabbot", "bnsweeper"] and int(c["i"]) % 3 == 0 and not (str(c["role"]) == "spy"):
		var swing := 0.10 * sin(float(s["stride"]))
		var hand := Transform3D(b, at) * Vector3(0.29, 0.92, 0.10 + swing)
		add_lamp(hand, float(s["yaw"]))

