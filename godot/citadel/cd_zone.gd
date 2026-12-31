extends "res://sanctum/sn_zone.gd"
## ONE ZONE OF THE CITADEL (2026-12-24): the Sanctum's zone (godot/sanctum/sn_zone.gd, in place) with the citadel's plan and kit, and three things more:
##   the clock       a lamp made with {"role": "day"} follows the daylight, {"role": "eve"} is lit at dusk (its `by`: how much of it burns by day), {"role": "soon"} an hour before
##   the shade       `sh`, a second kit whose faces are never seen: they keep the real sun out of a room, but for the openings cut in them. They lie on
##                   layer 0, which no lamp of a zone looks at
##   the glass sun   `glass_sun`: what the sun throws through a stained window. A lamp far off along the sun's own line, the window's picture in it
##                   (pressed together as the window is seen from up there), its beam drawn in the air (shaders/cd_shaft.gdshader), the light of the
##                   patch on the floor given back by a lamp that wanders with it
const CdPlan := preload("res://citadel/cd_plan.gd")
const CdKit := preload("res://citadel/cd_kit.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Plants := preload("res://citadel/cd_plants.gd")
const Joiner := preload("res://citadel/cd_joiner.gd")
const Cabinet := preload("res://citadel/cd_cabinet.gd")
const Perf := preload("res://citadel/cd_perf.gd")
const FAR := 150.0
const FOLK := 1 << 19               # the layer of people and of whatever moves between zones: every lamp lights it

var sh: CdKit = null
var clock: Array = []               # [lamp, energy, role, by, its own colour]
var glass: Array = []
var panes: Array = []             # its windows, in the world: {p: the middle of the sill in the inner face, n: outward, w, h, head, fill}
var things: Array = []              # what one can use, read, open and take (cd_things.gd)
var wants: Array = []               # stuffs used by what is not in the kit (a mover's, a doorway's): to be read with the rest
var more: Array = []                # [{kit, y, bit}]: kits drawn a second time, upside down under still water (`mirrored`)
var _hour := [1.0, 0.0]
var cut: Variant = null             # how its meshes are cut so that each room has its own light box (cd_kit.gd `parting`), if it has several
var plants: RefCounted = null       # what grows here (cd_plants.gd), drawn when the zone is done


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super(p_id, xform, p_mats, p_host, p_bit)
	spec = (CdPlan.ZONES.get(id, {}) as Dictionary).duplicate(true)
	k = CdKit.new()
	sh = CdKit.new()


## what stands for the zone `id` while that zone is not drawn: a kit to draw it with (citadel.gd shows one or the other)
var stands: Dictionary = {}
func stand_in(nm: String) -> CdKit:
	if not stands.has(nm):
		stands[nm] = CdKit.new()
	return stands[nm]


## a zone may ask for several boxes of bounced light, one after the other. (The Sanctum's `bounce` keeps the last one only, unless it is told
## `more`: the Dome's hall, the council and half the Waiting stood without any until that was seen.)
func bounce(c: Vector3, s: Vector3, o := {}) -> void:
	var q: Dictionary = o.duplicate()
	if not (gi_spec as Dictionary).is_empty():
		q["more"] = true
	super(c, s, q)


## the zone's garden: z.grow().put("cherry", at), .bed([...], poly, y) ...
func grow() -> RefCounted:
	if plants == null:
		plants = Plants.new(hash(id))
	return plants


var kept_all: Array = []         # (all of its kits, when a tool has asked for them: Things.keep)
func finish(static_root: Node3D) -> void:
	if Things.keep:
		kept_all = kits()
	if not (gi_more as Array).is_empty() and KFxSwitch.on("cd_cut"):      # each room of it in its own light box (cd_kit.gd `build`)
		var b: Array = []
		for g: Dictionary in [gi_spec] + (gi_more as Array):
			b.append(AABB((g["c"] as Vector3) - (g["s"] as Vector3) * 0.5, g["s"]))
		cut = CdKit.parting(b)
	if not (gi_spec as Dictionary).is_empty() and KFxSwitch.on("cd_meet"):
		_meet()
	if k != null:
		_sills()
		_heed()
	super(static_root)
	if plants != null:
		var got: Dictionary = plants.build(self, layers(), body, float(get_meta("plants_far", 1.0)), float(get_meta("plants_off", 0.0)))
		stats["plants"] = got["plants"]
		plants = null
	if (gi_spec as Dictionary).is_empty():      # a place under the sky is baked into nobody's box. (It is still lit by a box that reaches it: citadel.gd `_trim` cuts the boxes back to their rooms)
		for c: Node in find_children("*", "GeometryInstance3D", true, false):
			(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	if not sh.bufs.is_empty():
		var n := Node3D.new()
		n.name = "Shade"
		add_child(n)
		sh.build(n, mats, null, 1)
		for c: Node in n.get_children():
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	sh = null
	for nm: String in stands:
		var n := Node3D.new()
		n.name = "StandIn_" + nm
		add_child(n)
		(stands[nm] as CdKit).build(n, mats, null, layers())
		stands[nm] = n
	var h := 0
	for m: Dictionary in more:
		var n: Node3D = m.get("node")
		if n == null:
			n = Node3D.new()
			n.name = "Room"
			n.set_meta("room", true)
			add_child(n)
		var st: Dictionary = (m["kit"] as CdKit).build(n, mats, body, layers())
		for q: String in st:
			stats[q] = int(stats.get(q, 0)) + int(st[q])
		for c: Node in n.get_children():
			if c is MeshInstance3D and c.has_meta("key") and (c as MeshInstance3D).mesh is ArrayMesh:
				var am: ArrayMesh = (c as MeshInstance3D).mesh
				h = hash([h, str(c.get_meta("key")), am.get_aabb().size.snappedf(0.01), am.surface_get_array_len(0) if am.get_surface_count() > 0 else 0])
		if m.has("bit"):
			upside_down(n, float(m["y"]), int(m["bit"]))
		m.erase("kit")
	if h != 0 and not (gi_spec as Dictionary).is_empty():      # (the bake's name is made of what hangs under the zone itself: a room under a node of its own has to say that it has changed)
		for g: Dictionary in [gi_spec] + (gi_more as Array):
			g["rooms"] = h
	if KFxSwitch.on("cd_still"):
		stats["still"] = _still_twins()


## WHAT THERE IS TO HEAR IN IT (cd_audio.gd), kept from the kits before they are put away: the water that runs, what one treads on where it is no stone, the trees a bird may sit in.
## Whatever else sounds for ever at one place says so with `hears`: "fire", a hearth's middle, how loud it is a metre off
func hears(kind: String, p: Vector3, spl: float, o := {}) -> void:
	var l: Array = get_meta("hums", [])
	l.append([kind, p if k == null or o.has("here") else k.xf * p, spl, o])
	set_meta("hums", l)


func _heed() -> void:
	const Cats := preload("res://citadel/cd_cats.gd")
	var st: Array = []
	var tr: Array = []
	var cats: Array = []
	var kit_pairs: Array = [[k, Transform3D.IDENTITY]]
	for m: Dictionary in more:
		var mnode: Node3D = m.get("node")
		kit_pairs.append([m["kit"], mnode.transform if mnode != null else Transform3D.IDENTITY])
	for pair: Array in kit_pairs:
		var q: CdKit = pair[0]
		var kxf: Transform3D = pair[1]
		st.append_array(q.streams)
		tr.append_array(q.treads)
		for nm: String in q.puts:
			if nm.begins_with("rug_"):      # (cd_parts.gd `rug`: its name says how large it is)
				var l := nm.split("_")
				var half := Vector2(float(l[-2]), float(l[-1])) * 0.005
				for t: Transform3D in (q.puts[nm] as Array):
					var wt := kxf * t
					var c := PackedVector2Array()
					for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
						var w := wt * Vector3(e.x * half.x, 0.02, e.y * half.y)
						c.append(Vector2(w.x, w.z))
					tr.append(["soft", c, wt.origin.y + 0.02])
			elif nm.begins_with("cat_") or nm == "vz_cat":
				var pose := "sits"
				var coat := 1
				var mesh: ArrayMesh = null
				if nm.begins_with("cat_"):
					var parts := nm.split("_")
					if parts.size() >= 3:
						pose = str(parts[1])
						coat = int(parts[2])
					mesh = Cats.mesh_of(pose)
				else:
					mesh = Cats.mesh_from_part("vz_cat", q.parts.get("vz_cat"))
				var local_box := mesh.get_aabb() if mesh != null else AABB(Vector3(-0.16, 0.0, -0.22), Vector3(0.32, 0.28, 0.44))
				for t: Transform3D in (q.puts[nm] as Array):
					var wt := kxf * t
					var cid := "cat/%s/%d" % [id, cats.size()]
					cats.append({
						"id": cid,
						"part": nm,
						"pose": pose,
						"coat": coat,
						"sub": Cats.describe(pose, coat),
						"xf": wt,
						"p": wt * local_box.get_center(),
						"head": wt * Vector3(0.0, local_box.end.y + 0.06, 0.0),
						"box": wt * local_box.grow(0.04),
						"mesh": mesh,
					})
	set_meta("streams", st)
	set_meta("treads", tr)
	if not cats.is_empty():
		set_meta("cats", cats)
	_embers()
	if plants != null:
		var on := PackedVector3Array()
		for key: String in plants.at:
			if Plants.TREES.has(key):
				for t: Transform3D in (plants.at[key] as Array):
					on.append(t.origin + Vector3(0, clampf(6.0 * t.basis.y.length(), 1.6, 12.0), 0))
		if not on.is_empty():
			set_meta("perches", on)


## wherever embers lie a fire is heard, and the louder the more of them there are. (A lamp's red glass is no ember)
func _embers() -> void:
	var found: Array = []      # [middle, m2]
	for q: CdKit in kits():
		for key: String in ["g.ember", "g.coal"]:
			if q.bufs.has(key):
				_glow_of(q.bufs[key], [Transform3D.IDENTITY], found)
		for nm: String in q.puts:
			if q.parts.has(nm) and not nm.begins_with("glass") and not nm.begins_with("star") and not nm.contains("lamp"):
				for key: String in ["g.ember", "g.coal"]:
					if (q.parts[nm] as RefCounted).get("bufs").has(key):
						_glow_of((q.parts[nm] as RefCounted).get("bufs")[key], q.puts[nm], found)
	for q: Dictionary in props:
		if str(q["key"]).get_slice("_", 2) in ["hearth", "fire", "forge", "bread"]:
			found.append([(q["p"] as Vector3) + Vector3(0, 0.4, 0), 0.16])
	for q: Array in found:
		if float(q[1]) > 0.022:
			hears("fire", q[0], clampf(47.0 + 9.0 * log(float(q[1]) / 0.3) / log(10.0), 37.0, 54.0), {"here": true, "pitch": clampf(1.1 - 0.1 * log(float(q[1]) / 0.05), 0.75, 1.15)})


static func _glow_of(b: RefCounted, where: Array, found: Array) -> void:
	var v: PackedVector3Array = b.get("v")
	var i: PackedInt32Array = b.get("i")
	var mine: Array = []
	for t in range(0, i.size(), 3):
		var a := v[i[t]]
		var n := (v[i[t + 1]] - a).cross(v[i[t + 2]] - a).length() * 0.5
		var c := (a + v[i[t + 1]] + v[i[t + 2]]) / 3.0
		var got := false
		for q: Array in mine:
			if (q[0] as Vector3).distance_squared_to(c) < 1.7:
				q[1] = float(q[1]) + n
				got = true
				break
		if not got:
			mine.append([c, n])
	for t: Transform3D in where:
		var s := t.basis.get_scale().x
		for q: Array in mine:
			found.append([t * (q[0] as Vector3), float(q[1]) * s * s])


## A LAMP KEEPS ITS SHADOW FROM FRAME TO FRAME for as long as nothing stirs in its light; and to the renderer a stuff whose shader moves its threads by the clock stirs always. One
## curtain, and every lamp near it drew its whole room anew, six faces of it, in every frame: in a furnished room five draws of every six were that (measured 2026-12-27). So such
## a stuff casts no shadow itself any more. Beside it hangs a twin that is nothing but a shadow, drawn by the same shader with its clock stopped. (People do stir: theirs stay.)
func _still_twins() -> int:
	var n := 0
	for c: Node in find_children("*", "GeometryInstance3D", true, false):
		var g := c as GeometryInstance3D
		if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			continue
		var mm: MultiMesh = (g as MultiMeshInstance3D).multimesh if g is MultiMeshInstance3D else null
		var m: Mesh = mm.mesh if mm != null else ((g as MeshInstance3D).mesh if g is MeshInstance3D else null)
		if m == null or m.get_surface_count() == 0:
			continue
		var some := stirs(g.material_override)
		if g.material_override == null:
			for j in m.get_surface_count():
				some = some or stirs(m.surface_get_material(j))
		if not some:
			continue
		var t: GeometryInstance3D
		if mm != null:
			t = MultiMeshInstance3D.new()
			var q := mm
			if g.material_override == null:      # (its stuffs are the mesh's own: the twin needs a mesh of its own, and the same places)
				q = Perf.clone_multimesh(mm, _stopped_mesh(m))
			(t as MultiMeshInstance3D).multimesh = q
		else:
			t = MeshInstance3D.new()
			(t as MeshInstance3D).mesh = m if g.material_override != null else _stopped_mesh(m)
		if g.material_override != null:
			t.material_override = stopped(g.material_override)
		t.name = str(g.name) + "_shade"
		t.layers = g.layers
		t.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		t.visibility_range_begin = g.visibility_range_begin
		t.visibility_range_end = g.visibility_range_end
		t.add_to_group("no_twin")
		t.set_meta("shade", true)
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(t)
		n += 1
	twins += n
	return n


## does this stuff's shader move what it draws by the clock?
static var twins := 0
static var _stir := {}      # a shader -> true or false
static var _stop := {}      # a shader or a stuff -> the same with its clock stopped
static func stirs(m: Material) -> bool:
	if not m is ShaderMaterial or (m as ShaderMaterial).shader == null:
		return false
	var sh := (m as ShaderMaterial).shader
	if not _stir.has(sh):
		var v := _body_of(sh.code, "vertex")
		var f := _body_of(sh.code, "fragment")
		_stir[sh] = _clock().search(v) != null or _clock().search(f) != null and (f.contains("discard") or f.contains("ALPHA_SCISSOR"))
	return _stir[sh]


static func _body_of(code: String, nm: String) -> String:
	var at := code.find("void " + nm + "()")
	if at < 0:
		return ""
	var i := code.find("{", at)
	var deep := 1
	var j := i + 1
	while deep > 0 and j < code.length():
		var c := code[j]
		deep += 1 if c == "{" else (-1 if c == "}" else 0)
		j += 1
	return code.substr(i, j - i)


static var _clock_re: RegEx = null
static func _clock() -> RegEx:
	if _clock_re == null:
		_clock_re = RegEx.new()
		_clock_re.compile("\\bTIME\\b")
	return _clock_re


static func stopped(m: Material) -> Material:
	if not stirs(m):
		return m
	if not _stop.has(m):
		var sh := (m as ShaderMaterial).shader
		if not _stop.has(sh):
			var o := Shader.new()
			o.code = _clock().sub(sh.code, "0.0", true)
			_stop[sh] = o
		var q := m.duplicate() as ShaderMaterial
		q.shader = _stop[sh]
		_stop[m] = q
	return _stop[m]


static func _stopped_mesh(m: Mesh) -> Mesh:
	var q := m.duplicate() as Mesh
	for j in q.get_surface_count():
		q.surface_set_material(j, stopped(q.surface_get_material(j)))
	return q


## TWO ROOMS' BOXES OF BOUNCED LIGHT HAVE TO MEET inside the wall between them. Where they do not, the reveal of the door has the sky's light on it: a blue seam in a
## lamplit house (tools/gi_gaps.gd walks through every door and says so). So each box is made to reach a hand's breadth past the middle of every passage that leaves it.
## Only sideways, and not more than FAR on a side: a longer passage needs a light of its own
func _meet() -> void:
	const FAR := 2.8
	const P := preload("res://citadel/cd_plan.gd")
	var rooms := {}
	for r: Dictionary in P.rooms():
		rooms[r["id"]] = r
	var home := P.frame(id).affine_inverse()
	var boxes: Array = [gi_spec] + (gi_more as Array)
	var was: Array = boxes.map(func(g: Dictionary) -> AABB: return AABB((g["s"] as Vector3) * -0.5, g["s"]))
	var now: Array = was.duplicate()
	for q: Array in P.LINKS:
		if str(q[6]) == "hoist" or not rooms.has(q[0]) or not rooms.has(q[1]):
			continue
		for e in 2:
			var a: Dictionary = rooms[q[e]]
			var b: Dictionary = rooms[q[1 - e]]
			if str(a["zone"]) != id or bool(a.get("open", false)) or bool(b.get("open", false)) or bool((P.ZONES.get(b["zone"], {}) as Dictionary).get("out", false)):
				continue
			var c := Vector2(float(q[2]), float(q[3]))
			var pa := _nearest(a["poly"], c)
			var pb := _nearest(b["poly"], c)
			if pa.distance_to(pb) < 0.05:
				continue
			var t := (pb - pa).normalized()
			var m := (pa + pb) * 0.5 + t * 0.12
			var n := Vector2(-t.y, t.x) * float(q[4]) * 0.5
			var y := float(a["y"])
			# whose is it: the box this side's threshold lies deepest in
			var j := -1
			var most := -0.75
			for i in boxes.size():
				var g: Dictionary = boxes[i]
				var to := (Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"]) as Transform3D).affine_inverse() * home
				var p := to * Vector3(pa.x - t.x * 0.3, y + 1.0, pa.y - t.y * 0.3)
				var s: Vector3 = (was[i] as AABB).size * 0.5
				var into := minf(s.x - absf(p.x), minf(s.y - absf(p.y), s.z - absf(p.z)))
				if into > most:
					most = into
					j = i
			if j < 0:
				continue
			var h: Dictionary = boxes[j]
			var fr := (Transform3D(Basis(Vector3.UP, float(h.get("yaw", 0.0))), h["c"]) as Transform3D).affine_inverse() * home
			for p2: Vector2 in [pa + n, pa - n, m + n, m - n]:
				var p := fr * Vector3(p2.x, y + 1.0, p2.y)
				var w: AABB = was[j]
				var lo := Vector3(maxf(p.x, w.position.x - FAR), w.position.y, maxf(p.z, w.position.z - FAR))
				var hi := Vector3(minf(p.x, w.end.x + FAR), w.end.y, minf(p.z, w.end.z + FAR))
				now[j] = (now[j] as AABB).expand(Vector3(minf(lo.x, w.end.x + FAR), w.position.y, minf(lo.z, w.end.z + FAR))).expand(Vector3(maxf(hi.x, w.position.x - FAR), w.end.y, maxf(hi.z, w.position.z - FAR)))
	# but never out into the open. (2026-12-26: the valets' stair goes down under the wall of the Court of Cups, and the box that followed it took the sky from that wall: in the
	# shade it was black.) A place without a roof beyond a side of the box: there it ends within the wall
	for i in boxes.size():
		if now[i] == was[i]:
			continue
		var w: AABB = was[i]
		var g: Dictionary = boxes[i]
		var fr := (Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"]) as Transform3D).affine_inverse() * home
		var a := (now[i] as AABB).position
		var b := (now[i] as AABB).end
		for r: Dictionary in rooms.values():
			if not (bool(r.get("open", false)) or bool((P.ZONES.get(r["zone"], {}) as Dictionary).get("out", false))):
				continue
			var lo := Vector3.INF
			var hi := -Vector3.INF
			for p: Vector2 in r["poly"]:
				var p3 := fr * Vector3(p.x, float(r["y"]), p.y)
				lo = lo.min(p3)
				hi = hi.max(p3)
			if lo.y > w.end.y or lo.y + float(r.get("h", 20.0)) < w.position.y:
				continue
			for ax: int in [0, 2]:
				var o := 2 - ax
				if hi[o] < w.position[o] + 0.1 or lo[o] > w.end[o] - 0.1:
					continue
				if hi[ax] <= w.position[ax] + 0.05:
					a[ax] = maxf(a[ax], hi[ax] + minf(0.45, (w.position[ax] - hi[ax]) * 0.5))
				if lo[ax] >= w.end[ax] - 0.05:
					b[ax] = minf(b[ax], lo[ax] - minf(0.45, (lo[ax] - w.end[ax]) * 0.5))
		now[i] = AABB(a, b - a)
	for i in boxes.size():
		if now[i] != was[i]:
			var g: Dictionary = boxes[i]
			g["c"] = Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"]) * (now[i] as AABB).get_center()
			g["s"] = (now[i] as AABB).size


## THE FLOOR IN A DOORWAY (2026-12-25): a room's floor ends at its wall and the next one's begins behind it. What lies between them the jambs draw, and nobody had laid anything
## there to stand on: a visitor went through the kitchens' doors and down into the water under the house (tests/citadel_walk_test.gd). Between any two rooms of one level
func _sills() -> void:
	const P := preload("res://citadel/cd_plan.gd")
	var rooms := {}
	for r: Dictionary in P.rooms():
		rooms[r["id"]] = r
	var home := P.frame(id).affine_inverse()
	for q: Array in P.LINKS:
		if str(q[6]) == "hoist" or not rooms.has(q[0]) or not rooms.has(q[1]):
			continue
		var a: Dictionary = rooms[q[0]]
		var b: Dictionary = rooms[q[1]]
		var high: Variant = (q[8] as Dictionary).get("at_y", null)      # (a door up on a landing)
		var ya := float(a["y"] if high == null else high)
		var yb := float(b["y"] if high == null else high)
		if str(a["zone"]) != id and str(b["zone"]) != id:
			continue
		for e in 2:      # (each room's floor runs on through its own wall, where the plan says so)
			var on: float = ((q[8] as Dictionary).get("sill", [0.0, 0.0]) as Array)[e]
			var own: Dictionary = [a, b][e]
			if on > 0.0 and str(own["zone"]) == id:
				var c0 := Vector2(float(q[2]), float(q[3]))
				var p0 := _nearest(own["poly"], c0)
				var u := (c0 - p0).normalized()
				var s0 := Vector2(-u.y, u.x) * float(q[4]) * 0.5
				var h := PackedVector3Array()
				for w: Vector2 in [p0 - u * 0.2 - s0, p0 - u * 0.2 + s0, p0 + u * on - s0, p0 + u * on + s0]:
					h.append(home * Vector3(w.x, [ya, yb][e], w.y))
					h.append(home * Vector3(w.x, float([ya, yb][e]) - 0.3, w.y))
				k.sol_hull(h)
		var c := Vector2(float(q[2]), float(q[3]))
		var pa := _end(a, c)
		var pb := _end(b, c)
		for e in 2:      # (a ground has its houses standing in it: it ends at their doors)
			if Geometry2D.is_point_in_polygon(c, ([a, b][e] as Dictionary)["poly"]) and not ([a, b][e] as Dictionary).has("hole"):
				if e == 0:
					pa = c + (c - pb).normalized() * 0.25
				else:
					pb = c + (c - pa).normalized() * 0.25
		var d := pa.distance_to(pb)
		var o: Dictionary = q[8]
		if o.get("own", false):
			continue
		if absf(ya - yb) > maxf(0.13, minf(0.32, d * 0.12)):      # (a hand's difference is a slope no one notices)
			continue
		if d < 0.02 or d > maxf(8.0 if str(q[6]) in ["arch", "door", "secret"] else 4.0, float(o.get("deep", 0.0)) + 0.6):      # (a longer way is somebody's own work)
			continue
		var t := (pb - pa) / d
		var n := Vector2(-t.y, t.x) * float(q[4]) * 0.5
		var pts := PackedVector3Array()
		for e: Array in [[pa - t * 0.2, ya], [pb + t * 0.2, yb]]:
			for s: float in [-1.0, 1.0]:
				var p2: Vector2 = (e[0] as Vector2) + n * s
				pts.append(home * Vector3(p2.x, e[1], p2.y))
				pts.append(home * Vector3(p2.x, float(e[1]) - 0.3, p2.y))
		k.sol_hull(pts)
		if str(q[6]) in ["arch", "door", "secret"] and str(a["zone"]) == id and KFxSwitch.on("cd_under"):
			# and something to be seen there, a finger's breadth under whatever sill the two rooms have laid (where neither has, one looked into the ground: 2026-12-26)
			var w := n * (1.0 + 0.06 / float(q[4]))
			var lie := PackedVector3Array()
			for e: Array in [[pa, ya, 1.0], [pa, ya, -1.0], [pb, yb, -1.0], [pb, yb, 1.0]]:
				var p4: Vector2 = (e[0] as Vector2) + w * float(e[2])
				lie.append(home * Vector3(p4.x, float(e[1]) - 0.0095, p4.y))
			k.face("old.d", lie, Vector3.UP)
		if d < 1.3 or not (str(q[6]) in ["arch", "door", "secret"]):
			continue
		for s: float in [-1.0, 1.0]:      # (a passage longer than its two walls are thick has sides, or one walks off its floor into nothing)
			var side := PackedVector3Array()
			for p: Vector2 in [pa, pb]:
				for w: float in [1.0, 1.0 + 0.4 / float(q[4])]:
					var p3 := p + n * s * w
					side.append(home * Vector3(p3.x, minf(ya, yb) - 0.3, p3.y))
					side.append(home * Vector3(p3.x, maxf(ya, yb) + float(q[5]), p3.y))
			k.sol_hull(side)


## where a room ends towards a door: on its outline, or on that of what it goes round
static func _end(r: Dictionary, c: Vector2) -> Vector2:
	var p := _nearest(r["poly"], c)
	if r.has("hole"):
		var q := _nearest(r["hole"], c)
		if q.distance_squared_to(c) < p.distance_squared_to(c):
			return q
	return p


static func _nearest(poly: PackedVector2Array, c: Vector2) -> Vector2:
	var best := poly[0]
	for j in poly.size():
		var p := Geometry2D.get_closest_point_to_segment(c, poly[j], poly[(j + 1) % poly.size()])
		if p.distance_squared_to(c) < best.distance_squared_to(c):
			best = p
	return best


## (sanctum/sn_things.gd asks: whatever this zone is drawn with, the storeys of their own too, and the rooms that stand in black water)
func kits() -> Array:
	return [k] + without + more.filter(func(m: Dictionary) -> bool: return m.has("kit")).map(func(m: Dictionary) -> RefCounted: return m["kit"])


# ------------------------------------------------------------------ still water
## ROOMS THAT STAND IN BLACK WATER see themselves in it whole. The screen's own reflections lose whatever the frame cuts off, so here what stands over the
## water is drawn again under it, upside down, in the layer of some zone far off (`bit`), with lamps of its own (`lamp_under`); the water's surface
## (cd_still.gdshader) lets it be seen the more the flatter one looks. -> the kit for all that is to be seen in it
func mirrored(y: float, bit: int) -> CdKit:
	var q := CdKit.new()
	more.append({"kit": q, "y": y, "bit": bit})
	return q


## A STOREY OF ITS OWN: draw() fills z.k as ever, but all it draws, its lamps and whatever else it makes hang under one node, to be put out of sight as a whole (where
## a world under still water lies in the room below: cd_z_tower.gd). -> the node
func apart(nm: String, draw: Callable) -> Node3D:
	var keep := k
	var had := get_child_count()
	k = CdKit.new()
	draw.call()
	var n := Node3D.new()
	n.name = nm
	n.set_meta("room", true)
	more.append({"kit": k, "node": n})
	k = keep
	var own: Array = []
	for j in range(had, get_child_count()):
		own.append(get_child(j))
	for c: Node in own:
		remove_child(c)
		n.add_child(c)
	add_child(n)
	return n


## for the bake: what stands over still water hangs under nodes of its own, where the Sanctum's bake (sn_light.gd) does not think to look; in its own shaders it
## would be taken for bright white
func plain(on: bool) -> void:
	for n: Node in get_children():
		if n.has_meta("room"):
			for c: Node in n.get_children():
				if c is MeshInstance3D and c.has_meta("key"):
					(c as MeshInstance3D).material_override = mats.call("gi", str(c.get_meta("key"))) if on else null


## the meshes under n once more, turned over about the level y of n's own axes
func upside_down(n: Node3D, y: float, bit: int) -> Node3D:
	var r := Node3D.new()
	r.name = "Under"
	r.transform = Transform3D(Basis.from_scale(Vector3(1, -1, 1)), Vector3(0, 2.0 * y, 0))
	for c: Node in n.get_children():
		if not c is GeometryInstance3D:
			continue
		var d := c.duplicate() as GeometryInstance3D
		d.layers = 1 << bit
		d.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r.add_child(d)
	n.add_child(r)
	return r


## a lamp's own reflection: it lights what is under the water as the lamp lights what is over it
func lamp_under(l: Light3D, y: float, bit: int) -> Light3D:
	var d := l.duplicate() as Light3D
	d.name = l.name + "Under"
	d.position = Vector3(l.position.x, 2.0 * y - l.position.y, l.position.z)
	if not l is OmniLight3D:
		var f := -l.basis.z
		var v := Vector3(f.x, -f.y, f.z)
		d.basis = Basis.looking_at(v, Vector3.UP if absf(v.y) < 0.95 else Vector3.RIGHT)
	d.light_cull_mask = 1 << bit
	d.shadow_enabled = false
	d.shadow_caster_mask = 1 << bit
	d.light_volumetric_fog_energy = 0.0
	d.light_bake_mode = Light3D.BAKE_DISABLED
	l.get_parent().add_child(d)
	for q: Array in clock:
		if q[0] == l:
			clock.append([d, q[1], q[2], q[3], q[4]])
			break
	return d


## what a room of the plan is in this zone's own axes
func rec(rid: String) -> Dictionary:
	return preload("res://citadel/cd_rooms.gd").rec(self, rid if rid.contains(".") else id + "." + rid)


## AN EYE GETS USED TO LAMPLIGHT. A flame by itself is orange, and as it was written down every lamplit room of the first draft was orange too: purple coats went brown and no blue was
## left in any of them. Whoever has sat in such a room for a minute sees a white cloth as white, only warm. So a flame's colour goes PALE of the way to white, and is a little
## brighter for it. Fires, braziers, coloured glass and the daylight stay what they are. `--fx-off=cd_used`
const PALE := 0.40
static func used_to(col: Color) -> Array:
	if not (col.r >= col.g and col.g > col.b and col.g > 0.62 and col.b < 0.86 and col.b > 0.30):
		return [col, 1.0]
	var c := col.lerp(Color(col.r, col.r, col.r), PALE)
	return [c, 1.08 * col.srgb_to_linear().get_luminance() / c.srgb_to_linear().get_luminance()]


# ------------------------------------------------------------------ the clock
func _lamp(l: Light3D, col: Color, e: float, o: Dictionary) -> void:
	if not o.get("raw", false) and KFxSwitch.on("cd_used"):
		var q := used_to(col)
		col = q[0]
		e *= float(q[1])
	super(l, col, e, o)
	if o.get("out", false):      # (a lamp under a porch: it lights what stands under the sky as well)
		l.light_cull_mask |= 1
		l.shadow_caster_mask |= 1
	Perf.tune_lamp(l, o)
	if o.has("role"):
		clock.append([l, e, str(o["role"]), float(o.get("by", 0.0)), col])


func area(p: Vector3, d: Vector3, w: float, h: float, col: Color, e: float, r: float, o := {}) -> Light3D:
	if KFxSwitch.on("cd_fast_area") and not bool(o.get("shadow", false)) and not bool(o.get("ltc", false)):
		return Perf.fast_area(self, p, d, w, h, col, e, r, o)
	return super(p, d, w, h, col, e, r, o)


## WHICH OF ITS LAMPS BOUNCE. The engine takes 32 of them into a box and no more; the Sanctum's rule (sn_light.gd `choose`) keeps some twenty and lets each of them carry the
## light of the others near it. There no hour changes a lamp. Here a lamp of the evening could be made to stand for the daylight beside it: by day it was nothing, and by
## night the walls round it shone with a noon's bounce (the bath's hall and its rest room were white at nine in the evening). So the lamps of the day, those of the evening
## and those that always burn choose among themselves, and only so many as are ever lit together count against the places
func choose() -> void:
	var all := lamps
	var of := {"day": [], "eve": [], "": []}
	for l: Light3D in all:
		var who := ""
		for q: Array in clock:
			if q[0] == l:
				who = "day" if str(q[2]) == "day" else ("eve" if float(q[3]) < 0.3 else "")      # ("soon" with the evening's)
				l.set_meta("e", q[1])      # (as strong as it ever is, whatever the hour is now)
		for g: Dictionary in glass:
			if g["back"] == l:      # (what the sun's patch gives back)
				who = "day"
		(of[who] as Array).append(l)
	var had: Variant = spec.get("bounces")
	var places := int(spec.get("bounces", Light.MOST))
	var n := {}
	for who: String in of:
		n[who] = (of[who] as Array).filter(func(l: Light3D) -> bool: return l.light_bake_mode != Light3D.BAKE_DISABLED).size()
	var some := maxi(int(n["day"]), int(n["eve"]))
	var ever := mini(int(n[""]), maxi(places - some, roundi(places * float(n[""]) / maxf(1.0, n[""] + some))))
	for who: String in of:
		lamps = of[who]
		spec["bounces"] = ever if who == "" else places - ever
		Light.choose(self)
	lamps = all
	if had == null:
		spec.erase("bounces")
	else:
		spec["bounces"] = had


## what an indoor zone shows the weather, drawn into a kit of its own by draw(kit): the bounced light of its rooms would come out through the walls and make the towers glow.
## `shut`: and none of its lamps reach it either (most of them cast no shadow, and so go through a wall), but for those that say they are `out`
var without: Array = []
func outside(draw: Callable, shut := false) -> void:
	var keep := k
	var o := CdKit.new()
	o.weather = true
	k = o
	draw.call(o)
	k = keep
	k.cols.append_array(o.cols)
	o.cols = []
	without.append(o)
	var n := mover("Outside", o)
	n.remove_meta("moves")
	if shut:
		for c: Node in n.get_children():
			if c is VisualInstance3D:
				(c as VisualInstance3D).layers = 1


## day: 0 at night, 1 in full daylight; dark: 1 when the lamps are lit; tint: the colour of the light outside
func hour(day: float, dark: float, tint: Color) -> void:
	_hour = [day, dark]
	for q: Array in clock:
		var l: Light3D = q[0]
		if str(q[2]) == "day":
			l.light_energy = float(q[1]) * day
			l.light_color = (q[4] as Color) * tint
		else:
			l.light_energy = float(q[1]) * (lerpf(float(q[3]), 1.0, dark) if str(q[2]) != "soon" else maxf(dark, smoothstep(0.82, 0.60, day)) * (1.0 + 1.1 * smoothstep(0.15, 0.55, day)))      # (against what is left of the day)
		l.set_meta("e", l.light_energy)
		l.visible = l.light_energy > 0.002
	for q: Array in still:
		(q[0] as Node3D).visible = day > 0.02
		var c: Color = (q[1] as Color) * tint
		((q[0] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("col", Vector3(c.r, c.g, c.b) * float(q[2]) * day)


var still: Array = []      # [the beam, its colour, its strength]


## a beam of daylight that stands still (sent down a shaft by a mirror): its mouth's frame (z the way it goes), w by h across, long; e: how bright in the air
func beam(nm: String, fr: Transform3D, w: float, h: float, long: float, e: float, o := {}) -> void:
	var c := fr * Vector3(0, 0, long * 0.5)
	var half := (fr.basis.x * w * 0.5).abs() + (fr.basis.y * h * 0.5).abs() + (fr.basis.z * long * 0.5).abs()
	var m := ShaderMaterial.new()
	m.shader = load("res://citadel/shaders/cd_shaft.gdshader")
	if o.has("art"):
		m.set_shader_parameter("pic", mats.call("art", str(o["art"])))
	m.set_shader_parameter("half_size", Vector2(w, h) * 0.5)
	m.set_shader_parameter("round_", o.get("round", true))
	m.set_shader_parameter("to_win", Projection(fr.affine_inverse() * Transform3D(Basis.IDENTITY, c)))
	m.set_shader_parameter("sun", Vector3(0, 0, -1))
	m.set_shader_parameter("lo", -half)
	m.set_shader_parameter("hi", half)
	m.set_shader_parameter("k", o.get("k", 0.02))
	m.set_shader_parameter("dust", o.get("dust", 0.55))
	var cube := BoxMesh.new()
	cube.size = half * 2.0
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = cube
	mi.material_override = m
	mi.position = c
	mi.layers = layers()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(mi)
	still.append([mi, o.get("col", Color(1.0, 0.95, 0.84)), e])


# ------------------------------------------------------------------ the sun through a dome of glass stars
var beams: Array = []      # what follows the sun there

## From every star the sun stands on a beam goes down through the steam to the floor or a wall, and lies there as a star, and goes round as the day does.
## list: [[place, its glass's way into the room, its radius, its Color]...]; room: {mid: Vector2, floor: y, n: how many walls, ap: how far they are from the middle,
## turn: the way the first one lies, top: the highest star}; o: air, spot, breath: how bright the beams are, the stars they make, the short glow below each glass
func stars(nm: String, list: Array, room: Dictionary, o := {}) -> void:
	var vs := PackedVector3Array()
	var ns := PackedVector3Array()
	var uv := PackedVector2Array()
	var u2 := PackedVector2Array()
	var cs := PackedColorArray()
	var ix := PackedInt32Array()
	for j in list.size():
		var q: Array = list[j]
		var n := vs.size()
		for c: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(1, 1), Vector2(-1, 1)]:
			vs.append(q[0])
			ns.append(q[1])
			uv.append(c)
			u2.append(Vector2(q[2], j * 0.618))
			cs.append(q[3])
		ix.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = vs
	a[Mesh.ARRAY_NORMAL] = ns
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_TEX_UV2] = u2
	a[Mesh.ARRAY_COLOR] = cs
	a[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mid: Vector2 = room["mid"]
	var ap: float = room["ap"]
	mesh.custom_aabb = AABB(Vector3(mid.x - ap * 1.1, room["floor"], mid.y - ap * 1.1), Vector3(ap * 2.2, float(room["top"]) - float(room["floor"]) + 1.0, ap * 2.2))
	var goal: Vector4 = o.get("goal", Vector4.ZERO)      # (they do not follow the sun: each brings its bit of sky to one place, `goal.w` wide)
	for q: Array in ([["Beams", "cd_starbeam", o.get("air", 0.10), 0.0]] if goal.w > 0.0 else [["Beams", "cd_starbeam", o.get("air", 0.10), 0.0], ["Lands", "cd_starspot", o.get("spot", 0.5), 0.0], ["Breath", "cd_starbeam", o.get("breath", 0.05), 1.0]]):
		var m := ShaderMaterial.new()
		m.shader = load("res://citadel/shaders/%s.gdshader" % q[1])
		m.set_shader_parameter("energy", q[2])
		m.set_shader_parameter("floor_y", room["floor"])
		m.set_shader_parameter("mid", mid)
		m.set_shader_parameter("ap", ap)
		m.set_shader_parameter("sides", int(room.get("n", 8)))
		m.set_shader_parameter("turn", float(room.get("turn", 0.0)))
		m.set_shader_parameter("half_", room.get("half", Vector2.ZERO))
		if str(q[1]) == "cd_starspot":
			m.set_shader_parameter("kind", int(o.get("kind", 0)))
			m.set_shader_parameter("tent", o.get("tent", Vector3.ZERO))
		if float(q[3]) > 0.0:
			m.set_shader_parameter("own", 1.0)
		m.render_priority = 2
		var mi := MeshInstance3D.new()
		mi.name = nm + str(q[0])
		mi.mesh = mesh
		mi.material_override = m
		mi.layers = layers()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(mi)
		if goal.w > 0.0:
			m.set_shader_parameter("goal", goal)
			still.append([mi, o.get("col", Color(0.86, 0.95, 1.0)), 1.0])
			continue
		beams.append(m)


# ------------------------------------------------------------------ the sun through stained glass
## fr: the window's frame in the zone: x along the wall as one faces it from inside, y up, z into the room, the origin at the middle of the glass.
## w, h: the picture's size; art: its name in data/art; e: the light on the floor; lo, hi: the room (for its air and the patch), o: k (how thick the
## air), round (the window is a circle), back (how much the floor gives back), floor (its height), mean (the picture's colour)
func glass_sun(nm: String, fr: Transform3D, w: float, h: float, art: String, e: float, lo: Vector3, hi: Vector3, o := {}) -> Dictionary:
	var ang := rad_to_deg(atan(maxf(w, h) * 0.5 * 1.12 / FAR))
	var l := spot(fr.origin + fr.basis.z * -FAR, fr.origin, Color(1, 1, 1), e, FAR * 1.75, ang, {"shadow": true, "att": 0.0, "edge": 14.0, "size": 0.0093 * FAR, "fog": 0.0, "nogi": true, "spec": float(o.get("spec", 0.5)), "name": nm, "blur": 1.0})
	if o.get("blind", false):      # (stopped also by what is drawn in `sh` of the stuff "blind", which lies in the open air's layer)
		l.shadow_caster_mask |= 1
	var mean: Color = o.get("mean", Color(1.0, 0.62, 0.42))
	var back := omni(fr.origin, mean, 1.0, float(o.get("back_r", 16.0)), {"name": nm + "Back", "att": 1.0, "spec": 0.0, "fog": 0.0})
	var g := {"lamp": l, "back": back, "fr": fr, "w": w, "h": h, "art": art, "e": e, "lo": lo, "hi": hi, "o": o, "at": Vector3.ZERO, "air": null, "img": null}
	if o.get("k", 0.0) > 0.0:
		var b := AABB(lo, hi - lo)
		var cube := BoxMesh.new()
		cube.size = b.size
		var m := ShaderMaterial.new()
		m.shader = load("res://citadel/shaders/cd_shaft.gdshader")
		m.set_shader_parameter("pic", mats.call("art", art))
		m.set_shader_parameter("half_size", Vector2(w, h) * 0.5)
		m.set_shader_parameter("round_", bool(o.get("round", false)))
		m.set_shader_parameter("to_win", Projection(fr.affine_inverse() * Transform3D(Basis.IDENTITY, b.get_center())))
		m.set_shader_parameter("lo", -b.size * 0.5)
		m.set_shader_parameter("hi", b.size * 0.5)
		m.set_shader_parameter("k", o["k"])
		var mi := MeshInstance3D.new()
		mi.name = nm + "Air"
		mi.mesh = cube
		mi.material_override = m
		mi.position = b.get_center()
		mi.layers = layers()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(mi)
		g["air"] = mi
	glass.append(g)
	return g


## to: the way to the sun (in the citadel's axes); bright: how strong it is now; col: its colour. The picture is drawn again when the sun has gone
## half a degree on
func sun_at(to: Vector3, bright: float, col: Color) -> void:
	if not beams.is_empty():
		var way := (transform.basis.inverse() * to).normalized()
		for m: ShaderMaterial in beams:
			m.set_shader_parameter("to", way)
			m.set_shader_parameter("col", Vector3(col.r, col.g, col.b) * bright)
	for g: Dictionary in glass:
		var fr: Transform3D = g["fr"]
		var s := (transform.basis.inverse() * to).normalized()
		var in_front := -s.dot(fr.basis.z)      # (1: the sun stands square before the window; the glass takes it from about 80 degrees off)
		var on := bright * smoothstep(0.06, 0.24, in_front) if s.y > 0.02 else 0.0
		if on > 0.0 and (g["o"] as Dictionary).has("veil"):
			on *= _past((g["o"] as Dictionary)["veil"], fr, s, float(g["w"]))
		g["on"] = on
		var l: SpotLight3D = g["lamp"]
		var back: OmniLight3D = g["back"]
		l.visible = on > 0.004
		back.visible = l.visible
		if g["air"] != null:
			(g["air"] as Node3D).visible = l.visible
		if not l.visible:
			continue
		l.light_energy = float(g["e"]) * on
		l.light_color = col
		if (g["at"] as Vector3).dot(s) < cos(deg_to_rad(0.4)) or g["img"] == null:
			g["at"] = s
			l.transform = Transform3D(Basis.looking_at(-s, Vector3.UP), fr.origin + s * FAR)
			_press(g, l)
			var lo: Vector3 = g["lo"]
			var hi: Vector3 = g["hi"]
			var fl: float = (g["o"] as Dictionary).get("floor", lo.y)
			var p := fr.origin - s * ((fr.origin.y - fl) / maxf(0.05, s.y))
			var t := 1.0      # (where the beam's middle meets the floor, or before that a wall)
			for ax in [0, 2]:
				var d: float = p[ax] - fr.origin[ax]
				if d > 0.0 and p[ax] > hi[ax] - 0.4:
					t = minf(t, (hi[ax] - 0.4 - fr.origin[ax]) / d)
				elif d < 0.0 and p[ax] < lo[ax] + 0.4:
					t = minf(t, (lo[ax] + 0.4 - fr.origin[ax]) / d)
			p = fr.origin.lerp(p, t)
			g["spot"] = p
			back.position = p + (s * 0.9 + Vector3(0, 0.5, 0) if t >= 1.0 else s * 1.4)
			if g["air"] != null:
				((g["air"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("sun", fr.basis.inverse() * s)
		back.light_energy = float((g["o"] as Dictionary).get("back", 0.6)) * on
		if g["air"] != null:
			((g["air"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("col", Vector3(col.r, col.g, col.b) * float(g["e"]) * on)


## how much of a window the sun reaches past the houses that stand before it (`veil`: boxes, in the zone's axes)
static func _past(veil: Array, fr: Transform3D, s: Vector3, w: float) -> float:
	var free := 0
	for j in 7:
		var p := fr * Vector3(w * (j / 6.0 - 0.5), 0.0, 0.0)
		var hit := false
		for b: AABB in veil:
			hit = hit or b.intersects_ray(p, s) != null
		free += 0 if hit else 1
	return free / 7.0


## the window's picture as the lamp sees it: turned about (it looks at the glass from outside), pressed and slanted, black round it
const PRESS := 512
func _press(g: Dictionary, l: SpotLight3D) -> void:
	if not g.has("src"):
		var im: Image = (mats.call("art", g["art"]) as Texture2D).get_image().duplicate()
		if im.is_compressed():
			im.decompress()
		im.clear_mipmaps()
		im.convert(Image.FORMAT_RGBA8)
		if (g["o"] as Dictionary).get("flip", true):
			im.flip_x()
		if (g["o"] as Dictionary).get("flip_y", false):      # (a pane that lies: its north is the lower edge of what the sun sees)
			im.flip_y()
		im.resize(PRESS, PRESS, Image.INTERPOLATE_LANCZOS)
		im.adjust_bcs(1.0, 1.08, float((g["o"] as Dictionary).get("sat", 1.45)))      # (what the marble gives back is paler than the glass)
		var lead: float = (g["o"] as Dictionary).get("pale", 0.0)
		if lead > 0.0:
			im.adjust_bcs(1.0 + lead, 1.0, 1.0 - lead * 0.5)
		g["src"] = im
	var fr: Transform3D = g["fr"]
	var r := l.basis.x
	var u := l.basis.y
	var half := FAR * tan(deg_to_rad(l.spot_angle))
	# (a point of the glass (a, b), metres along its own x and y, is seen at (a x.r + b y.r, a x.u + b y.u); y.r is 0 where the wall is upright)
	var ax := fr.basis.x.dot(r)
	var au := fr.basis.x.dot(u)
	var bu := fr.basis.y.dot(u)
	var W: float = g["w"]
	var H: float = g["h"]
	var pw := clampi(roundi(absf(ax) * W / (2.0 * half) * PRESS), 2, PRESS)
	var ph := clampi(roundi(absf(bu) * H / (2.0 * half) * PRESS), 2, PRESS)
	var s := (g["src"] as Image).duplicate() as Image
	s.resize(pw, ph, Image.INTERPOLATE_BILINEAR)
	var out := Image.create_empty(PRESS, PRESS, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 1))
	var slant := au / ax if absf(ax) > 1e-3 else 0.0
	var x0 := (PRESS - pw) / 2
	for j in pw:
		var off := (j + 0.5 - pw * 0.5) * slant      # (pixels up)
		out.blit_rect(s, Rect2i(j, 0, 1, ph), Vector2i(x0 + j, roundi((PRESS - ph) * 0.5 - off)))
	out.generate_mipmaps()
	g["was"] = g["img"]      # (the lamp still holds it: freed first, the renderer complains)
	g["img"] = ImageTexture.create_from_image(out)
	l.light_projector = g["img"]


# ------------------------------------------------------------------ doors on hinges
## two leaves (or one: `one`) hung at the sides of a way w wide: make(kit, side) draws a leaf from its hinge at x = 0 toward the middle (side -1: the left
## one as one stands on the frame's +z). They swing to the frame's -z (`way` -1: to +z) for whoever comes: the visitor, one of the house, or a use. o: near,
## full (how far, in radians), speed, sound, own ([keys] they wear), when (Callable -> bool), stay (they stand open), solid
func leaves(nm: String, xform: Transform3D, w: float, h: float, make: Callable, o := {}) -> Dictionary:
	var hinge: Array = []
	var leaf: Array = []
	var way: float = o.get("way", 1.0)
	for s: float in ([-1.0] if o.get("one", false) else [-1.0, 1.0]):
		var q := CdKit.new()
		make.call(q, s)
		if o.get("solid", true):
			var off: float = o.get("split", 0.0)      # (how far to the right of the middle the two leaves meet)
			q.sol_box(0.0 if s < 0.0 else -w * 0.5 + off, 0.0, -0.05, w * 0.5 + off if s < 0.0 else 0.0, h, 0.05)
		hinge.append([xform * Transform3D(Basis.IDENTITY, Vector3(s * w * 0.5, 0, 0)), s])
		var m := mover("%s%s" % [nm, "L" if s < 0.0 else "R"], q, hinge[-1][0], bool(o.get("solid", true)))
		for c: Node in m.get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).layers = FOLK
		leaf.append(m)
	var d := {"name": nm, "open": -1.0, "held": 0.0, "look": 0.0, "folk": false, "want": o.get("stay", false), "xf": xform, "w": w, "h": h}
	var full: float = o.get("full", 1.72)
	var near: float = o.get("near", 1.9)
	var set_at := func(e: float) -> void:
		for i in leaf.size():
			(leaf[i] as Node3D).transform = (hinge[i][0] as Transform3D) * Transform3D(Basis(Vector3.UP, -float(hinge[i][1]) * way * full * e), Vector3.ZERO)
	set_at.call(0.0)
	tick(func(dt: float) -> void:
		var lp: Vector3 = (transform * xform).affine_inverse() * (host.call("eye_feet") as Vector3)
		d["look"] = float(d["look"]) - dt
		if float(d["look"]) <= 0.0:
			d["look"] = 0.2
			d["folk"] = host.call("someone_near", transform * xform, w * 0.5 + 0.5, near)
		var may: bool = not o.has("when") or bool((o["when"] as Callable).call())
		if d["want"] or d["folk"] or may and absf(lp.x) < w * 0.5 + 0.7 and absf(lp.z) < near and absf(lp.y) < 2.5:
			d["held"] = 1.2
		d["held"] = maxf(0.0, float(d["held"]) - dt)
		var was: float = maxf(0.0, d["open"])
		var now := move_toward(was, 1.0 if float(d["held"]) > 0.0 else 0.0, dt * float(o.get("speed", 1.1)))
		if now == float(d["open"]):
			return
		if was == 0.0 and now > 0.0:
			host.call("sound", "door", transform * xform.origin, o.get("sound", 0.5))
		d["open"] = now
		set_at.call(now * now * (3.0 - 2.0 * now)))
	doors.append(d)
	return d


# ------------------------------------------------------------------ furniture in the house's own colours
## pal: which colours a piece's own are exchanged for: {"cr": "gr"} makes its crimson parts green (cd_mats.gd HUES)
func prop(key: String, p: Vector3, yaw := 0.0, s := 1.0, pal := {}) -> void:
	if key == "xanadu_common_bed":
		var feet := Vector3(sin(yaw), 0, cos(yaw))
		beds.append([p + Vector3(0, 0.49, 0) + feet * 0.02, feet, {}])
	if KFxSwitch.on("cd_joiner") and (Joiner.make(self, k, key, p, yaw, s, pal) or Cabinet.make(self, k, key, p, yaw, s, pal)):      # (made here: cd_joiner.gd)
		return
	props.append({"key": "xanadu_common_stool" if key == "jn_high_stool" else key, "p": p, "ry": yaw, "s": s, "pal": pal})


## a place to sleep, in the kit's frame of the moment: the middle of whoever lies there, on the mattress, and which way the feet point. Every bed that is drawn says
## so, and every resident has one of them (tools/make_walk.gd counts them, cd_sim_plan.gd gives them out)
var beds: Array = []
func bed(at: Vector3, feet: Vector3, o := {}) -> void:
	beds.append([k.xf * at, (k.xf.basis * feet).normalized(), o])


func thing(o: Dictionary) -> Dictionary:
	things.append(o)
	return o


## what one can do here. (The Sanctum's hand gives every act the moment's circumstances: krator/interact; most of ours do not ask for them)
func use(p: Vector3, prompt: String, act: Callable, o := {}) -> Dictionary:
	if act.is_valid() and act.get_argument_count() == 0:
		return super(p, prompt, func(_c: Variant = null) -> Variant: return act.call(), o)
	return super(p, prompt, act, o)


func sim_town() -> RefCounted:
	return null


func stores() -> void:
	pass


func portieres(_kit: Kit, _o: Dictionary) -> void:
	pass
