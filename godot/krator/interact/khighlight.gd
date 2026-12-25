extends Node3D
## HOLD A KEY, SEE WHAT IS THERE (2026-12-24, the owner's rule for every interior): while `k_reveal` (Alt) is held, everything [E] works on is
## outlined, what can be used, read, looked at, opened or taken and who can be spoken to; while `k_goods` (Ctrl) is held, only what holds things
## and what can be taken. What is near is drawn strongly, what is far faintly, what is behind a wall not at all; the one [E] would act on now
## stands out; a line at the foot of the screen says what the colours mean, and the thing one looks straight at is named.
##   const KHighlight := preload("res://krator/interact/khighlight.gd")
##   var hl := KHighlight.new(); add_child(hl)
##   hl.gain = func() -> float: return 1.0 / env.tonemap_exposure            # (so an outline is as bright in every room)
##   hl.add("nodes", KHighlight.nodes_provider(get_tree()))                  # every KInteractable of the scene, by its parent's meshes
##   hl.add("yard", func(ctx: Dictionary) -> Array: return [ {...}, ... ])
##   each frame: hl.step(dt, ctx, KHighlight.asked())                        # ctx: KInteract.ctx, with "eye" (the camera's place) if it is not the feet
## A RECORD, one thing a hand can do something with where it stands:
##   {id, kind: "use" | "read" | "look" | "talk" | "store" | "take", at: Vector3 (world), name, shapes: Array, far: metres (48)}
## shapes: what is to be outlined, each a Node3D (it and every mesh under it, followed as it moves, a body in its pose), [Mesh, Transform3D], or {v, n, i, xf}
## (corners, joined normals and triangles worked out before: cut_ready()); `make`: a Callable(KHighlight, ref) -> Node3D instead, for a shape that
## poses itself (a figure). `shapes` may be a Callable that gives them, asked once, when the outline is first drawn. A thing without any gets a
## small mark in the air where it is.
## The world goes a step darker meanwhile (`dusk`) and the things stay in their own light, so that a line can be read on marble in the sun as well as
## in a cellar. Two records may not be of one shape (a heap one can look at, and lay something on): give both the same id, and leave one of them out.
## The shapes are drawn a second time over what is there (shaders/khl_*.gdshader): no material of the world is touched, nothing is left on when the
## key is let go, and while it is not held the whole of this costs nothing. Off for a picture: `KFxSwitch` name "khighlight".

const FILL := preload("res://krator/interact/shaders/khl_fill.gdshader")
const LINE := preload("res://krator/interact/shaders/khl_line.gdshader")
const DUSK := preload("res://krator/interact/shaders/khl_dusk.gdshader")
const KI := preload("res://krator/interact/kinteract.gd")

const GOLD := Color(1.0, 0.80, 0.30)
const CELADON := Color(0.42, 0.95, 0.70)
const IVORY := Color(0.97, 0.96, 0.92)
const ICE := Color(0.44, 0.71, 1.0)
const APRICOT := Color(1.0, 0.60, 0.36)
const COLOURS := {"use": GOLD, "read": CELADON, "look": CELADON, "talk": IVORY, "store": ICE, "take": APRICOT}
## the line at the foot of the screen, by what is held
const LEGEND := {
	"all": [["use", "to use"], ["read", "to read, or look at"], ["talk", "to speak to"], ["store", "holds things"], ["take", "can be taken"]],
	"goods": [["store", "holds things"], ["take", "can be taken"]],
}
const GOODS := ["store", "take"]
const REFS := 4                        # how many numbers in the stencil: things that stand before one another get different ones
const REF0 := 71
const AGAIN := 0.2                     # seconds between two looks at what there is
const FAR := 48.0
const MOST := 90                       # things outlined at once
const BUDGET_US := 3500                # what one frame may spend on shapes it has not drawn before
const COARSE := 9000                   # triangles: a shape finer than this keeps its own normals
const FIRST := 20                      # render priorities from here on, three a rank ...
const RANKS := 35                      # ... the largest thing before the smaller: what lies on a table is drawn, line and all, after the table

var layers := 1 << 18                  # the render layer the outlines are on (free in a world that has none of its own there)
var gain := Callable()                 # -> 1 / the camera's exposure
var sees := Callable()                 # (eye, at) -> bool, for the name of what one looks at; without one, nothing is asked
var focus := ""                        # the id of what [E] would do now
var legend := true
var dusk := 0.45                       # how much darker the world goes behind the outlines while the key is down (0: not at all)
var key := 0.0                         # how far the key is down, eased
var showing := ""                      # "all" | "goods" | "": what is shown (or is going out)
var _providers: Array = []             # [[name, Callable]]
var _made := {}                        # id -> {node, kind, ref, at, k, t, far, live: [[ghost, source]], name}
var _want: Array = []                  # the records of the last look
var _want_ids := {}
var _wait := 0.0
var _frame := 0
var _mats := {}                        # "family|ref|rank" -> [fill, line, dark]
var _families := {"": [FILL, LINE]}
var _veil: MeshInstance3D = null       # the dusk
var _welded := {}                      # mesh -> its joined twin
var _mark: ArrayMesh = null
var _hud: CanvasLayer = null
var _bar: HBoxContainer = null
var _bar_for := ""
var _tag: Label = null
var _tag_for := ""


## what the player holds down: "all", "goods" or ""
static func asked() -> String:
	if InputMap.has_action("k_goods") and Input.is_action_pressed("k_goods"):
		return "goods"
	if InputMap.has_action("k_reveal") and Input.is_action_pressed("k_reveal"):
		return "all"
	return ""


func _init() -> void:
	name = "KHighlight"


func add(p_name: String, provider: Callable) -> void:
	_providers.append([p_name, provider])


## shaders of its own for shapes that pose their corners (they include khl.gdshaderinc and end in khl_hull): "robe" -> [fill, line]
func family(p_name: String, fill: Shader, line: Shader) -> void:
	_families[p_name] = [fill, line]


# ------------------------------------------------------------------ each frame
func step(dt: float, ctx: Dictionary, asked_for: String) -> void:
	_frame += 1
	if not KFxSwitch.on("khighlight"):
		asked_for = ""
	if asked_for != "":
		if showing != asked_for:
			_wait = 0.0
		showing = asked_for
	key = move_toward(key, 1.0 if asked_for != "" else 0.0, dt / (0.12 if asked_for != "" else 0.18))
	_dim(key * key * (3.0 - 2.0 * key))
	if key <= 0.0:
		if showing != "":
			showing = ""
			for id: String in _made:
				(_made[id] as Dictionary)["k"] = 0.0
				((_made[id] as Dictionary)["node"] as Node3D).visible = false
			_want = []
			_want_ids = {}
		_show_words(ctx)
		return
	_wait -= dt
	if _wait <= 0.0 and asked_for != "":
		_wait = AGAIN
		look(ctx, asked_for)
	var eye: Vector3 = ctx.get("eye", ctx.get("viewer", Vector3.ZERO))
	var t0 := Time.get_ticks_usec()
	for r: Dictionary in _want:
		if not _made.has(r["id"]):
			if Time.get_ticks_usec() - t0 > BUDGET_US:
				break
			_make(r)
	var g := float(gain.call()) if gain.is_valid() else 1.0
	for f: String in _mats:
		for m: ShaderMaterial in (_mats[f] as Array):
			m.set_shader_parameter("fade", key * key * (3.0 - 2.0 * key))
			m.set_shader_parameter("gain", g)
			m.set_shader_parameter("veil", dusk * 0.95 * key * key * (3.0 - 2.0 * key))
	for id: String in _made:
		var q: Dictionary = _made[id]
		var on: bool = _want_ids.has(id)
		q["k"] = move_toward(float(q["k"]), 1.0 if on else 0.0, dt / 0.16)
		var n: Node3D = q["node"]
		n.visible = float(q["k"]) > 0.0
		if not n.visible:
			continue
		if on:
			q["t"] = _frame
		_lay(q)
		var c: Color = COLOURS.get(q["kind"], GOLD)
		c.a = float(q["k"]) * smoothstep(float(q["far"]), float(q["far"]) * 0.8, (q["at"] as Vector3).distance_to(eye))
		var b := 1.0 if id == focus else 0.0
		for gi: GeometryInstance3D in (q["parts"] as Array):
			gi.set_instance_shader_parameter("tint", c)
			gi.set_instance_shader_parameter("boost", b)
	_show_words(ctx)


## the world a step darker, all but what is outlined
func _dim(k: float) -> void:
	if _veil == null:
		if k <= 0.0 or dusk <= 0.0:
			return
		var q := QuadMesh.new()
		q.size = Vector2(2, 2)
		var m := ShaderMaterial.new()
		m.shader = DUSK
		m.render_priority = FIRST + 3 * RANKS
		_veil = MeshInstance3D.new()
		_veil.name = "Dusk"
		_veil.mesh = q
		_veil.material_override = m
		_veil.layers = layers
		_veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_veil.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_veil.ignore_occlusion_culling = true
		_veil.custom_aabb = AABB(Vector3.ONE * -2e4, Vector3.ONE * 4e4)      # (it is wherever one looks)
		add_child(_veil)
	_veil.visible = k > 0.0 and dusk > 0.0
	(_veil.material_override as ShaderMaterial).set_shader_parameter("dusk", dusk * k)


## what there is, nearest first; called by itself every AGAIN seconds while the key is down
func look(ctx: Dictionary, what: String) -> Array:
	var eye: Vector3 = ctx.get("eye", ctx.get("viewer", Vector3.ZERO))
	var got: Array = []
	for p: Array in _providers:
		for r_v: Variant in ((p[1] as Callable).call(ctx) as Array):
			var r: Dictionary = r_v
			if r.is_empty() or (what == "goods" and not str(r["kind"]) in GOODS):
				continue
			r["d"] = (r["at"] as Vector3).distance_to(eye)
			if float(r["d"]) < float(r.get("far", FAR)):
				got.append(r)
	got.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	_want = got.slice(0, MOST)
	_want_ids = {}
	for r: Dictionary in _want:
		_want_ids[r["id"]] = r
		if _made.has(r["id"]):      # (what a thing is, and where, may change: a chest that has been emptied, a cup that was moved)
			var q: Dictionary = _made[r["id"]]
			q["kind"] = r["kind"]
			q["at"] = r["at"]
			q["name"] = r.get("name", "")
	return _want


## what is outlined now: [[id, kind, name]], nearest first (the tests ask this)
func shown() -> Array:
	return _want.map(func(r: Dictionary) -> Array: return [r["id"], r["kind"], r.get("name", "")]) if key > 0.0 else []


## a thing's outline thrown away: its shape has changed, or it is gone
func forget(id: String) -> void:
	if _made.has(id):
		((_made[id] as Dictionary)["node"] as Node3D).queue_free()
		_made.erase(id)
	_want_ids.erase(id)
	_want = _want.filter(func(r: Dictionary) -> bool: return str(r["id"]) != id)
	_wait = 0.0


## the outlines of a place one has just come into, drawn ahead of the key, a few a frame. True while there is something left to do
func prepare(records: Array) -> bool:
	var t0 := Time.get_ticks_usec()
	for r: Dictionary in records:
		if not _made.has(r["id"]):
			_make(r)
			if Time.get_ticks_usec() - t0 > BUDGET_US:
				return true
	return false


# ------------------------------------------------------------------ the shapes
func _make(r: Dictionary) -> void:
	var ref := _ref_for(r["at"])
	var n: Node3D
	var live: Array = []
	var posed: Array = []
	var whole := AABB()
	var rank := rank_of(1.8)
	if r.get("make") is Callable:
		n = (r["make"] as Callable).call(self, ref)
	else:
		n = Node3D.new()
		var ss: Variant = r.get("shapes", [])
		for s: Variant in ((ss as Callable).call() if ss is Callable else ss):
			if s is Node3D and is_instance_valid(s):
				for mi: MeshInstance3D in _meshes(s):
					# a body on a skeleton is outlined on the same skeleton, in the pose it is in; with its corners joined it would have lost its bones
					# and stand there with its arms out
					var bones := mi.get_node_or_null(mi.skeleton) as Skeleton3D if mi.skin != null and not mi.skeleton.is_empty() else null
					var g := _ghost(mi.mesh if bones != null else welded(mi.mesh))
					if bones != null:
						g.skin = mi.skin
						for j in mi.get_blend_shape_count():
							g.set_blend_shape_value(j, mi.get_blend_shape_value(j))
						posed.append([g, bones])
					if mi.is_inside_tree():
						g.transform = mi.global_transform
					n.add_child(g)
					live.append([g, mi])
			elif s is Array and s[0] is Mesh:
				var g := _ghost(welded(s[0]))
				g.transform = s[1]
				n.add_child(g)
			elif s is Dictionary and not (s["i"] as PackedInt32Array).is_empty():
				var g := _ghost(from_ready(s))
				g.transform = s["xf"]
				n.add_child(g)
		if n.get_child_count() == 0:
			var g := _ghost(_a_mark())
			g.position = r["at"]
			n.add_child(g)
		for g: MeshInstance3D in n.get_children():
			var b := g.transform * g.mesh.get_aabb()
			whole = b if whole.size == Vector3.ZERO else whole.merge(b)
		rank = rank_of(whole.size.length())
		while rank < RANKS - 1 and _made.values().any(func(q: Dictionary) -> bool: return int(q["rank"]) == rank and (q["box"] as AABB).intersects(whole)):
			rank += 1                  # (two of one size that touch: one of them first, or each would run into the other)
		for g: MeshInstance3D in n.get_children():
			_dress(g, ref, "", rank)
	n.name = "O_" + str(r["id"]).validate_node_name()
	n.visible = false
	add_child(n)
	for q: Array in posed:
		(q[0] as MeshInstance3D).skeleton = (q[0] as Node).get_path_to(q[1] as Node)
	var parts: Array = []
	for g: Node in ([n] + n.find_children("*", "GeometryInstance3D", true, false)):
		if g is GeometryInstance3D:
			parts.append(g)
	_made[r["id"]] = {"node": n, "kind": r["kind"], "ref": ref, "rank": rank, "box": whole, "at": r["at"], "k": 0.0, "t": _frame, "far": float(r.get("far", FAR)), "live": live, "parts": parts,
		"name": r.get("name", ""), "pose": r.get("pose", Callable())}
	if _made.size() > 400:      # (a long walk through many rooms: the oldest go)
		var ids := _made.keys()
		ids.sort_custom(func(a: String, b: String) -> bool: return int(_made[a]["t"]) < int(_made[b]["t"]))
		for i in 120:
			if not _want_ids.has(ids[i]):
				((_made[ids[i]] as Dictionary)["node"] as Node3D).queue_free()
				_made.erase(ids[i])


## where the things that move are now
func _lay(q: Dictionary) -> void:
	for p: Array in (q["live"] as Array):
		if is_instance_valid(p[1]) and (p[1] as Node3D).is_inside_tree():
			(p[0] as Node3D).global_transform = (p[1] as Node3D).global_transform
			(p[0] as Node3D).visible = (p[1] as Node3D).is_visible_in_tree()
		else:
			(p[0] as Node3D).visible = false
	if (q["pose"] as Callable).is_valid():
		(q["pose"] as Callable).call(q["node"])


static func _meshes(root: Node3D) -> Array:
	var out: Array = []
	for g: Node in ([root] + root.find_children("*", "MeshInstance3D", true, false)):
		if g is MeshInstance3D and (g as MeshInstance3D).mesh != null and (g as MeshInstance3D).mesh.get_surface_count() > 0 and not g.has_meta("no_outline"):
			out.append(g)
	return out


func _ghost(m: Mesh) -> MeshInstance3D:
	var g := MeshInstance3D.new()
	g.mesh = m
	return g


## of a thing so many metres across, corner to corner: the largest is 0
static func rank_of(size: float) -> int:
	return clampi(int(RANKS * log(60.0 / maxf(size, 0.01)) / log(60.0 / 0.05)), 0, RANKS - 1)


## the outline's own passes on a shape (for `make`): over everything, on its own layer, with no shadow and no light. size: metres, corner to corner
func dress(g: GeometryInstance3D, ref: int, fam := "", size := 1.8) -> void:
	_dress(g, ref, fam, rank_of(size))


func _dress(g: GeometryInstance3D, ref: int, fam: String, rank: int) -> void:
	var m := _materials(fam, ref, rank)
	g.material_override = m[0]
	g.material_overlay = m[1]
	g.layers = layers
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED


func _materials(fam: String, ref: int, rank: int) -> Array:
	var id := "%s|%d|%d" % [fam, ref, rank]
	if not _mats.has(id):
		var sh: Array = _families[fam]
		var out: Array = []
		for j in 3:      # the thing itself, the line, the dark one round the line
			var m := ShaderMaterial.new()
			m.shader = _numbered(sh[0 if j == 0 else 1], ref)
			m.render_priority = FIRST + 3 * rank + j
			if j == 2:
				m.set_shader_parameter("under", 1.0)
			out.append(m)
		(out[1] as ShaderMaterial).next_pass = out[2]
		_mats[id] = out
	return _mats[id]


## the same shader with another number for the stencil (the engine takes only a number written in the shader)
static var _shaders := {}
static func _numbered(s: Shader, ref: int) -> Shader:
	var id := "%s|%d" % [s.resource_path, ref]
	if not _shaders.has(id):
		var o := Shader.new()
		o.code = s.code.replace(", 77;", ", %d;" % (REF0 + ref))
		_shaders[id] = o
	return _shaders[id]


## of the numbers there are, the one whose nearest holder is farthest from here: a book on a chest keeps the whole of its own outline
func _ref_for(at: Vector3) -> int:
	var near := PackedFloat32Array()
	near.resize(REFS)
	near.fill(1e9)
	for id: String in _made:
		var q: Dictionary = _made[id]
		near[int(q["ref"])] = minf(near[int(q["ref"])], (q["at"] as Vector3).distance_squared_to(at))
	var best := 0
	for j in REFS:
		if near[j] > near[best]:
			best = j
	return best


## a mesh with its corners joined: a box's own normals part at every edge, and an outline made by them would have a gap at each corner
func welded(m: Mesh) -> Mesh:
	if _welded.has(m):
		return _welded[m]
	var tris := 0
	if m is ArrayMesh:      # (an engine's own box or ball is a few triangles, and says no numbers)
		var am := m as ArrayMesh
		for si in am.get_surface_count():
			tris += maxi(am.surface_get_array_index_len(si), am.surface_get_array_len(si) if am.surface_get_array_index_len(si) == 0 else 0) / 3
	var out: Mesh = m
	if tris <= COARSE:
		var v := PackedVector3Array()
		var ix := PackedInt32Array()
		for si in m.get_surface_count():
			if m is ArrayMesh and (m as ArrayMesh).surface_get_primitive_type(si) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var a := m.surface_get_arrays(si)
			var at := v.size()
			var av: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			v.append_array(av)
			if a[Mesh.ARRAY_INDEX] == null:
				for j in av.size():
					ix.append(at + j)
			else:
				for j: int in (a[Mesh.ARRAY_INDEX] as PackedInt32Array):
					ix.append(at + j)
		out = from_ready({"v": v, "n": joined(v, ix), "i": ix})
	_welded[m] = out
	return out


## corners, joined normals and triangles, ready to be drawn; touches no server, so a worker may do it
static func cut_ready(v: PackedVector3Array, ix: PackedInt32Array, xf := Transform3D.IDENTITY) -> Dictionary:
	return {"v": v, "n": joined(v, ix), "i": ix, "xf": xf}


static func from_ready(s: Dictionary) -> ArrayMesh:
	var b := []
	b.resize(Mesh.ARRAY_MAX)
	b[Mesh.ARRAY_VERTEX] = s["v"]
	b[Mesh.ARRAY_NORMAL] = s["n"]
	b[Mesh.ARRAY_INDEX] = s["i"]
	var out := ArrayMesh.new()
	if not (s["i"] as PackedInt32Array).is_empty():
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, b)
	return out


## the normal of each corner over all the faces that meet in its PLACE (half a millimetre), each direction counted once however many triangles face it
static func joined(v: PackedVector3Array, ix: PackedInt32Array) -> PackedVector3Array:
	var by := {}
	for j in range(0, ix.size(), 3):
		var a := v[ix[j]]
		var fn := (v[ix[j + 2]] - a).cross(v[ix[j + 1]] - a).normalized()
		if fn == Vector3.ZERO:
			continue
		for q in 3:
			var l: PackedVector3Array = by.get(v[ix[j + q]].snappedf(0.0005), PackedVector3Array())
			var again := false
			for o: Vector3 in l:
				if o.dot(fn) > 0.999:
					again = true
					break
			if not again:
				l.append(fn)
				by[v[ix[j + q]].snappedf(0.0005)] = l
	var n := PackedVector3Array()
	n.resize(v.size())
	for j in v.size():
		var s := Vector3.ZERO
		for o: Vector3 in (by.get(v[j].snappedf(0.0005), PackedVector3Array()) as PackedVector3Array):
			s += o
		n[j] = s.normalized() if s.length_squared() > 1e-8 else Vector3.UP
	return n


func _a_mark() -> ArrayMesh:
	if _mark == null:
		var r := 0.08
		var v := PackedVector3Array([Vector3(r, 0, 0), Vector3(-r, 0, 0), Vector3(0, r * 1.5, 0), Vector3(0, -r * 1.5, 0), Vector3(0, 0, r), Vector3(0, 0, -r)])
		var ix := PackedInt32Array()
		for x: int in [0, 1]:
			for y: int in [2, 3]:
				for z: int in [4, 5]:
					ix.append_array(PackedInt32Array([x, y, z]))
		var n := PackedVector3Array()
		for p: Vector3 in v:
			n.append(p.normalized())
		_mark = from_ready({"v": v, "n": n, "i": ix})
	return _mark


# ------------------------------------------------------------------ the words
func _show_words(ctx: Dictionary) -> void:
	if not legend or DisplayServer.get_name() == "headless":
		return
	if _hud == null:
		if key <= 0.0:
			return
		_hud = CanvasLayer.new()
		_hud.layer = 17
		add_child(_hud)
		_bar = HBoxContainer.new()
		_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_bar.position.y -= 20.0
		_bar.add_theme_constant_override("separation", 22)
		_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hud.add_child(_bar)
		_tag = _word("", 15, IVORY)
		_hud.add_child(_tag)
	_hud.visible = key > 0.0
	if key <= 0.0:
		return
	if _bar_for != showing:
		_bar_for = showing
		for c: Node in _bar.get_children():
			c.queue_free()
		for q: Array in LEGEND[showing]:
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 7)
			h.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var sw := Panel.new()
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color((COLOURS[q[0]] as Color), 0.14)
			sb.border_color = COLOURS[q[0]]
			sb.set_border_width_all(2)
			sb.set_corner_radius_all(3)
			sw.add_theme_stylebox_override("panel", sb)
			sw.custom_minimum_size = Vector2(16, 12)
			sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
			h.add_child(sw)
			h.add_child(_word(q[1], 13, IVORY))
			_bar.add_child(h)
	_bar.modulate.a = key
	_name_it(ctx)


static func _word(t: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", 5)
	return l


## the name of the one thing that one looks straight at
func _name_it(ctx: Dictionary) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var eye := cam.global_position
	var fwd := -cam.global_transform.basis.z
	var best: Dictionary = {}
	var bs := 0.0
	for r: Dictionary in _want:
		if str(r.get("name", "")) == "":
			continue
		var to: Vector3 = (r["at"] as Vector3) - eye
		var d := maxf(to.length(), 0.1)
		var off := acos(clampf(to.dot(fwd) / d, -1.0, 1.0))
		var wide := maxf(0.055, atan(0.5 / d))
		if off < wide and 1.0 - off / wide + 0.4 / d > bs:
			bs = 1.0 - off / wide + 0.4 / d
			best = r
	if not best.is_empty() and sees.is_valid() and str(best["id"]) != _tag_for and not bool(sees.call(eye, best["at"])):
		best = {}
	_tag.visible = not best.is_empty()
	_tag_for = str(best.get("id", ""))
	if best.is_empty():
		return
	_tag.text = str(best["name"])
	_tag.modulate = Color(COLOURS.get(best["kind"], GOLD) as Color, key)
	_tag.reset_size()
	var vs := get_viewport().get_visible_rect().size
	var p := cam.unproject_position(best["at"])
	_tag.position = Vector2(clampf(p.x - _tag.size.x * 0.5, 8.0, vs.x - _tag.size.x - 8.0), clampf(p.y + 26.0, 8.0, vs.y * 0.74))


# ------------------------------------------------------------------ what every host has already
## the KInteractable nodes of the tree, each by the meshes of what it acts for (its parent). A node's own say: meta "hl_kind", meta "hl_name"
static func nodes_provider(tree: SceneTree) -> Callable:
	return func(_c: Dictionary) -> Array:
		var out: Array = []
		if tree == null:
			return out
		for n: Node in tree.get_nodes_in_group(KI.GROUP):
			if not (n is Node3D) or not n.is_inside_tree() or n.get("enabled") == false or not (n as Node3D).is_visible_in_tree():
				continue
			var p := n.get_parent() as Node3D
			var sub: Variant = n.get("sub")
			out.append({"id": "node:%d" % n.get_instance_id(), "kind": kind_of(n), "at": (n as Node3D).global_position, "shapes": [p] if p != null and _is_a_thing(p) else [],
				"name": str(n.get_meta("hl_name", sub if sub != null and str(sub) != "" else n.get("prompt")))})
		return out


static func kind_of(n: Node) -> String:
	if n.has_meta("hl_kind"):
		return str(n.get_meta("hl_kind"))
	if n.get("carry") == true:
		return "take"
	if n.get("loot") is Dictionary and not (n.get("loot") as Dictionary).is_empty():
		return "store"
	if n.get("readable") is Dictionary and not (n.get("readable") as Dictionary).is_empty():
		return "read"
	var k := str(n.get("kind"))
	return k if COLOURS.has(k) else "use"


## a parent that is a room or a whole town is nothing to outline
static func _is_a_thing(p: Node3D) -> bool:
	var ms := _meshes(p)
	if ms.is_empty() or ms.size() > 40:
		return false
	var b := AABB()
	var first := true
	for mi: MeshInstance3D in ms:
		var q := mi.global_transform * mi.mesh.get_aabb() if mi.is_inside_tree() else mi.mesh.get_aabb()
		b = q if first else b.merge(q)
		first = false
	return b.size.length() < 9.0
