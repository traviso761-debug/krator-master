class_name KDestructible
extends KRuin
## A real kit building that can burn and come down in whole or in part (krator/destruct/PLAN.md). Its prototype is cut
## into chunks (KDestructCut: footing, wall cells by storey band, roof cells; each with its materials from the pack), and
## each chunk keeps its own structure (0..1), warmth, fire and char. It extends KRuin so the fight takes it as a ruin
## (kparty_combat.add_ruin: its crush, its blasts; KNav: its standing wall chunks are the hidden boxes in `walls`, so a
## broken wall is a doorway at the next bake).
##
## What brings a chunk down, every one from inputs and the material's numbers (KDestructParams), never a factor per
## building:
##   blast(at, radius, force)     force in kPa at the centre, (1 - d/r)^2 out to r; a chunk loses p / rupture of itself
##   ram(at, dir, mass, speed, r, h)   a body's 1/2 m v^2 against the chunks in its path (break_j x the face it meets);
##                                it breaks through while its energy lasts and goes on slower, or stops at the wall
##   fire                         a burning cell under a low chunk, a burning chunk touching it, another building's radiant
##                                heat (heat_in, set by KDestructWorld); a chunk catches after ign_min of full heat, burns
##                                for fuel_min, losing `burn` of its structure a game minute; stone only chars
##   support                      a chunk stands while its support cost (free up through what holds it, one a sideways
##                                hop) is at most what it was whole plus its material's slack; else it falls
## A broken chunk falls (gravity, spin, a push from its cause) till its real support points (KDestructCut.rest_points: a
## post's foot, a slab's corner) meet the ground or the standing footing (support_at: steps, threshold), then tips over its
## edge till its weight is over what it stands on (settle_pose); landing hard it crushes (`crushed`, as a ruin's debris).
## Masonry that falls breaks up into loose rubble where it lies: the building's heap (KDestructHeap) grows round each
## piece, at rubble's angle of repose, and what falls later lands on it (support_at).
## Where it lies is a heightfield of its own faces: walked on below a step (floor_at), steered round above one (nav_blocks,
## which KNav reads); what lies there is a `rubble` record (hard going). With every chunk
## but the footing down, the building is `down` (KRuin's flag) and `collapsed` is sent.
##
##   var b := KDestructible.new(); parent.add_child(b)
##   b.take(pid, city.protos[pid], {id, xf (Transform3D), collide, ground_fn: Callable(x, z) -> y}, hazards)
##   b.step(dt, fire)      each frame (fire: a KFireFX or null)
##   b.state_record() / b.apply_state(rec)    its damage by stable chunk ids, for a sim or a save

signal chunk_broke(chunk_id: String, cause: String)
signal ignited(chunk_id: String)
signal door_fell(door_id: String, chunk_id: String)

const CHAR := preload("res://shaders/fire_char_overlay.gdshader")
const NAV_MIN_H := 1.0          # a wall chunk this tall standing on the ground floor is an obstacle to paths
const DOOR_PAD := 0.15
const DOOR_SAMPLE := 0.1        # a fallen door's leaf is tried against what is under it every this many metres (a step's
                                # riser between two tries comes up through it)
const TIP_STEP := 0.05          # a landed piece tips over its edge in turns this big (rad) till its weight is over its feet
const TIP_EPS := 0.02           # points this near the lowest are what it stands on (m)
const STAND_K := 0.35           # at rest, its weight is inside what it stands on by this much of its height over it
                                # (19 degrees: a frame on its edge or a post on a narrow foot is knocked over by the landing)
const LINE_H := 0.25            # on a line of contacts (a log on its side) it holds with its weight no higher over it than this

var pid := ""
var cut: Dictionary = {}
var chunks: Array = []          # cut chunks (shared)
var st: Array = []              # per chunk: {hp, warm, burning, fuel, burnt, char, state, node, overlay, proxies: []}
var heat_in := PackedFloat32Array()    # radiant heat on each chunk from other buildings this step (KDestructWorld)
var ground_fn := Callable()
var lo_y := 0.0                 # the building's lowest point (local): its ground
var collide := false
var history: Array = []             # [{t, id, cause}] what broke and why, in order (tests and the sim read it)
var _t := 0.0
var _falling_c: Array = []      # [{i, pivot, vel, spin, mass}]
var _rubble_box := AABB()
var _has_rubble := false
var _bodies: Dictionary = {}    # chunk index -> StaticBody3D
var _support_dirty := false
var _doors: Array = []          # local door rects: [{c: Vector3, w, h, yaw}]
var looks := DisplayServer.get_name() != "headless"   # flames, smoke and dust drawn (off headless)
var dust_on := true             # a host fast-forwarding (no frames to clear it) turns the landing dust off
var _fx: Dictionary = {}         # chunk index -> [flame, smoke, light]
var _by_world := false          # stepped by a KDestructWorld: the fight's own KRuin.step(dt) call is then passed over
var _door_rig: Dictionary = {}  # the KratorKitDoors rig its doors are in (attach_doors)
var _door_of: Dictionary = {}   # chunk index -> [door entry]: the doors in that chunk's wall, which fall with it
var _rest: Dictionary = {}      # chunk index -> AABB (local): the bounds of where a landed chunk lies
var _grids: Dictionary = {}     # chunk index -> its heightfield where it lies (local, KDestructCut.grid): walked on (floor_at)
var _blocks: Dictionary = {}    # chunk index -> [outline (local x z), y0, y1]: where it lies taller than a step (nav_blocks)
var _rest_pts: Dictionary = {}  # chunk index -> its support points as it settled (rest_pose: its own and its underside's)
var nav_rev := 0                # one more each time what lies here changes (a fight's nav is baked again on it)
var _feet: Array = []           # the standing footing's heightfields (local): its steps, thresholds and plinths
var door_rest: Dictionary = {}  # door id -> {xf: Transform3D (local, its middle), size}: where a fallen door lies
var heap: KDestructHeap = null  # the rubble mound its fallen masonry makes (local): pieces land on it, it buries their feet
var heap_on := true             # off: pieces lie on the ground and footing only (the heap's negative test)
var _heap_mi: MeshInstance3D = null
var _heap_drawn := -1
var _by_key: Dictionary = {}     # chunk key -> index
var _faced_by: Dictionary = {}   # chunk key -> the chunks with break faces toward it (shown once it has gone)
var _proto: Dictionary = {}      # the prototype it was cut from (a piece that breaks up is cut again from it: KDestructCut.fragments)
var shatter_on := true           # off: every piece lies whole where it lands (tests of a piece's own rest, and the negative)
const SHATTER_SIZE := 1.6         # masonry longer than this (m) that lands harder than SHATTER_V (m/s) breaks up (a
const SHATTER_V := 3.0            # toppled wall: as hard as its middle fell)
const FRAG_KEEP := 4              # the largest pieces it breaks into are drawn, lying on its rubble; the rest is in the heap
const FRAG_TIP := 0.5              # a piece lies on its broad side tipped up to half this (rad) off flat
const FRAG_SINK := 0.5             # and sunk into the rubble by this much of its least size
const SMOKE := [Color(0.16, 0.14, 0.12, 0.0), Color(0.2, 0.18, 0.16, 0.55), Color(0.3, 0.29, 0.28)]
const DUST := [Color(0.55, 0.5, 0.42, 0.0), Color(0.5, 0.46, 0.4, 0.5), Color(0.45, 0.42, 0.38)]


func take(p_pid: String, proto: Dictionary, o: Dictionary = {}, hz: KHazardSet = null) -> KDestructible:
	pid = p_pid
	id = String(o.get("id", "bld:" + p_pid))
	hazards = hz
	ground_fn = o.get("ground_fn", Callable())
	collide = bool(o.get("collide", false))
	if o.has("xf"):
		transform = o["xf"]
	cut = KDestructCut.cut(pid, proto, true, o.get("cut", {}))
	_proto = proto
	# (the pieces its masonry breaks into where it lands, cut now with it: once a prototype, not in the frame it lands)
	if shatter_on and float(cut.get("cell", KDestructCut.CELL)) == KDestructCut.CELL:
		KDestructCut.frag_cut(pid, proto)
	chunks = cut["chunks"]
	var meta: Dictionary = cut["meta"]
	w = float(meta.get("w", 6.0))
	d = float(meta.get("d", 6.0))
	var lit: Dictionary = meta.get("lighting", {})
	storeys = int(lit.get("storeys", 1))
	lo_y = INF
	for ch: Dictionary in chunks:
		lo_y = minf(lo_y, (ch["aabb"] as AABB).position.y)
	if lo_y == INF:
		lo_y = 0.0
	floor_ys = [lo_y]
	for p_v: Variant in lit.get("portals", []):
		var p: Dictionary = p_v
		if String(p.get("kind", "door")) != "door":
			continue
		var pos: Array = p.get("pos", [0, 0, 0])
		_doors.append({"c": Vector3(float(pos[0]), float(pos[1]), float(pos[2])), "w": float(p.get("w", 1.0)), "h": float(p.get("h", 2.0)), "yaw": float(p.get("yaw", 0.0))})
	heat_in.resize(chunks.size())
	heat_in.fill(0.0)
	st.clear()
	for i in chunks.size():
		var ch: Dictionary = chunks[i]
		var mi := MeshInstance3D.new()
		mi.name = ("C_" + String(ch["key"])).validate_node_name()
		# (standing: its faces, and only the break faces whose chunk across has gone: _show_caps)
		mi.mesh = ch.get("faces", ch["mesh"])
		add_child(mi)
		_by_key[String(ch["key"])] = i
		for nb: String in (ch.get("cap_parts", {}) as Dictionary):
			if not _faced_by.has(nb):
				_faced_by[nb] = []
			(_faced_by[nb] as Array).append(i)
		st.append({"hp": 1.0, "warm": 0.0, "burning": false, "fuel": 0.0, "burnt": false, "char": 0.0, "state": "standing",
			"node": mi, "overlay": null, "proxies": []})
		_make_proxies(i)
	var plan := AABB()
	for k in chunks.size():
		plan = (chunks[k]["aabb"] as AABB) if k == 0 else plan.merge(chunks[k]["aabb"])
	heap = KDestructHeap.new(plan)
	return self


# ---- nav and collision: the standing ground-floor wall chunks as boxes, cut round the doors -----------------------------

func _make_proxies(i: int) -> void:
	var ch: Dictionary = chunks[i]
	if String(ch["phase"]) != "wall" or float(ch["area"]) <= 0.0:
		return
	var ab: AABB = ch["aabb"]
	if ab.size.y < NAV_MIN_H or ab.position.y > lo_y + 1.0:
		return
	# the box along its longer horizontal axis, less any door through it
	var along_x := ab.size.x >= ab.size.z
	var a0 := ab.position.x if along_x else ab.position.z
	var a1 := ab.end.x if along_x else ab.end.z
	var spans: Array = [[a0, a1]]
	for dr: Dictionary in _doors:
		var c: Vector3 = dr["c"]
		var across := c.z if along_x else c.x
		var lo_a := ab.position.z if along_x else ab.position.x
		var hi_a := ab.end.z if along_x else ab.end.x
		if across < lo_a - 0.5 or across > hi_a + 0.5:
			continue
		var dc := c.x if along_x else c.z
		var hw := float(dr["w"]) * 0.5 + DOOR_PAD
		var out: Array = []
		for s: Array in spans:
			if dc + hw <= float(s[0]) or dc - hw >= float(s[1]):
				out.append(s)
				continue
			if dc - hw > float(s[0]):
				out.append([float(s[0]), dc - hw])
			if dc + hw < float(s[1]):
				out.append([dc + hw, float(s[1])])
		spans = out
	for s: Array in spans:
		var ln := float(s[1]) - float(s[0])
		if ln < 0.2:
			continue
		var size := Vector3(ln, ab.size.y, maxf(ab.size.z, 0.2)) if along_x else Vector3(maxf(ab.size.x, 0.2), ab.size.y, ln)
		var cen := ab.get_center()
		if along_x:
			cen.x = (float(s[0]) + float(s[1])) * 0.5
		else:
			cen.z = (float(s[0]) + float(s[1])) * 0.5
		var px := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		px.mesh = bm
		px.position = cen
		px.visible = false
		px.name = "Nav_%d_%d" % [i, (st[i]["proxies"] as Array).size()]
		add_child(px)
		(st[i]["proxies"] as Array).append(px)
		walls.append(px)
		if collide:
			var body := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = size
			cs.shape = bs
			body.add_child(cs)
			body.position = cen
			add_child(body)
			px.set_meta("body", body)


func _drop_proxies(i: int) -> void:
	for px_v: Variant in st[i]["proxies"]:
		var px := px_v as MeshInstance3D
		walls.erase(px)
		if px.has_meta("body"):
			(px.get_meta("body") as Node).queue_free()
		px.queue_free()
	(st[i]["proxies"] as Array).clear()


# ---- the causes -------------------------------------------------------------------------------------------------------

func _world_xf() -> Transform3D:
	return global_transform if is_inside_tree() else transform


## the KRuin entry the fight calls for a mine's blast (force: its kPa at the centre)
func damage(at: Vector3, radius: float, force: float) -> void:
	blast(at, radius, force)


## what a masonry wall that holds lets through to what stands behind it, of a blast's pressure
const LEE := 0.1


## is the way from the blast (local l) to chunk i closed by masonry that holds: to its nearest point and to its middle, on
## the walls' own triangles (a window or a door lets the blast in)
func _in_lee(l: Vector3, i: int, holds: Array) -> bool:
	var ab: AABB = chunks[i]["aabb"]
	for to: Vector3 in [l.clamp(ab.position, ab.end), ab.get_center()]:
		var shut := false
		for h: int in holds:
			if h == i or (chunks[h]["aabb"] as AABB).grow(0.05).intersects_segment(l, to) == null:
				continue
			var T := KDestructCut.tris(chunks[h])
			for k in range(0, T.size() - 2, 3):
				if Geometry3D.segment_intersects_triangle(l, to, T[k], T[k + 1], T[k + 2]) != null:
					shut = true
					break
			if shut:
				break
		if not shut:
			return false
	return true


## a blast at world `at`: every standing chunk within `radius` of it takes p = force (1 - d/r)^2 kPa against its rupture;
## one behind a masonry wall that holds takes LEE of it (2026-12-22: a frag outside a stone house that stood broke the
## partitions inside it, and the floor over them came down). Returns the ids it broke
func blast(at: Vector3, radius: float, force: float) -> Array:
	var out: Array = []
	if not KDestructParams.on or radius <= 0.0:
		return out
	var xi := _world_xf().affine_inverse()
	var l := xi * at
	# the masonry in reach that this blast does not break
	var holds: Array = []
	for j in chunks.size():
		if String(st[j]["state"]) != "standing" or not String(chunks[j]["cls"]) in KDestructCut.MASONRY:
			continue
		var dj := _dist_to_box(l, chunks[j]["aabb"])
		if dj < radius and float(st[j]["hp"]) > force * pow(1.0 - dj / radius, 2.0) / float(KDestructParams.mat(String(chunks[j]["cls"]))["rupture"]):
			holds.append(j)
	for i in chunks.size():
		if String(st[i]["state"]) != "standing" or String(chunks[i]["phase"]) == "foot":
			continue
		var ab: AABB = chunks[i]["aabb"]
		var dist := _dist_to_box(l, ab)
		if dist >= radius:
			continue
		var p := force * pow(1.0 - dist / radius, 2.0)
		var m := KDestructParams.mat(String(chunks[i]["cls"]))
		# (looked at only where it matters: what this blast would break)
		if not holds.is_empty() and float(st[i]["hp"]) <= p / float(m["rupture"]) and _in_lee(l, i, holds):
			p *= LEE
		st[i]["hp"] = float(st[i]["hp"]) - p / float(m["rupture"])
		if float(st[i]["hp"]) <= 0.0:
			# flung from the blast: the impulse of p over its face for a few milliseconds, on its mass
			var dir := (ab.get_center() - l)
			dir = dir.normalized() if dir.length() > 0.01 else Vector3.UP
			var v := clampf(p * 1000.0 * float(chunks[i]["area"]) * 0.5 * 0.004 / maxf(float(chunks[i]["mass"]), 1.0), 0.5, 14.0)
			_break(i, "blast", dir * v + Vector3(0.0, v * 0.4, 0.0))
			out.append(chunks[i]["id"])
	_settle()
	return out


## the first standing piece along the segment from -> to (world), on its own triangles (its box only narrows the search):
## {hit, at (world), t (0..1 along the segment), chunk (index), normal (world, facing back along the segment)}
func ray(from: Vector3, to: Vector3) -> Dictionary:
	var best := {"hit": false, "t": INF}
	var xf := _world_xf()
	var xi := xf.affine_inverse()
	var a := xi * from
	var b := xi * to
	var L := a.distance_to(b)
	if L < 1e-5:
		return best
	for i in chunks.size():
		if String(st[i]["state"]) != "standing":
			continue
		if (chunks[i]["aabb"] as AABB).grow(0.05).intersects_segment(a, b) == null:
			continue
		var T := KDestructCut.tris(chunks[i])
		for k in range(0, T.size() - 2, 3):
			var hp: Variant = Geometry3D.segment_intersects_triangle(a, b, T[k], T[k + 1], T[k + 2])
			if hp == null:
				continue
			var tt := a.distance_to(hp as Vector3) / L
			if tt < float(best["t"]):
				var n := (T[k + 1] - T[k]).cross(T[k + 2] - T[k]).normalized()
				if n.dot(b - a) > 0.0:
					n = -n
				best = {"hit": true, "t": tt, "at": xf * (hp as Vector3), "chunk": i, "normal": (xf.basis * n).normalized()}
	return best


static func _dist_to_box(p: Vector3, ab: AABB) -> float:
	var q := Vector3(clampf(p.x, ab.position.x, ab.end.x), clampf(p.y, ab.position.y, ab.end.y), clampf(p.z, ab.position.z, ab.end.z))
	return p.distance_to(q)


## a body charging into it: its box (radius r about `at`, h tall from at.y) a step on along `dir`; the chunks it meets
## nearest first. Its energy 1/2 m v^2 breaks each whose break_j x the face it meets x its structure it can pay; at one
## it cannot, it stops and the rest of its energy is damage. Returns {speed, stopped, broke: [ids], hit: bool}
func ram(at: Vector3, dir: Vector3, mass: float, speed: float, r: float, h: float, ahead: float = 0.5) -> Dictionary:
	var res := {"speed": speed, "stopped": false, "broke": [], "hit": false}
	if not KDestructParams.on or speed <= 0.0 or mass <= 0.0:
		return res
	var xi := _world_xf().affine_inverse()
	var l := xi * at
	var ld := (xi.basis * dir)
	ld.y = 0.0
	ld = ld.normalized() if ld.length() > 1e-4 else Vector3.FORWARD
	var reach := l + ld * ahead
	var body := AABB(Vector3(minf(l.x, reach.x) - r, l.y + 0.3, minf(l.z, reach.z) - r), Vector3(absf(reach.x - l.x) + 2.0 * r, h - 0.3, absf(reach.z - l.z) + 2.0 * r))
	var hits: Array = []
	for i in chunks.size():
		if String(st[i]["state"]) != "standing" or String(chunks[i]["phase"]) == "foot":
			continue
		var ab: AABB = chunks[i]["aabb"]
		if not ab.intersects(body):
			continue
		var ov := ab.intersection(body)
		var dims := [ov.size.x, ov.size.y, ov.size.z]
		dims.sort()
		var face := maxf(float(dims[1]) * float(dims[2]), 0.05)
		hits.append([(ab.get_center() - l).dot(ld), i, face])
	if hits.is_empty():
		return res
	res["hit"] = true
	hits.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var E := 0.5 * mass * speed * speed
	for hv: Array in hits:
		var i: int = hv[1]
		var m := KDestructParams.mat(String(chunks[i]["cls"]))
		var need := float(m["break_j"]) * float(hv[2]) * maxf(float(st[i]["hp"]), 0.0)
		if E >= need:
			E -= need
			var sp := sqrt(2.0 * E / mass)
			_break(i, "ram", ld * maxf(sp, 1.0) + Vector3(0.0, 0.6, 0.0))
			(res["broke"] as Array).append(chunks[i]["id"])
		else:
			st[i]["hp"] = float(st[i]["hp"]) - E / maxf(float(m["break_j"]) * float(hv[2]), 1.0)
			E = 0.0
			res["stopped"] = true
			break
	res["speed"] = sqrt(2.0 * E / mass)
	_settle()
	return res


## set chunks within `radius` of world `at` alight (a torch, an incendiary's splash), the ones that can burn
func ignite(at: Vector3, radius: float) -> int:
	var n := 0
	if not KDestructParams.on:
		return 0
	var l := _world_xf().affine_inverse() * at
	for i in chunks.size():
		if String(st[i]["state"]) != "standing" or bool(st[i]["burning"]) or bool(st[i]["burnt"]):
			continue
		if String(chunks[i]["burn_cls"]) == "" or _dist_to_box(l, chunks[i]["aabb"]) > radius:
			continue
		_catch(i)
		n += 1
	return n


func _catch(i: int) -> void:
	var m := KDestructParams.mat(String(chunks[i]["burn_cls"]))
	st[i]["burning"] = true
	st[i]["fuel"] = float(m["fuel_min"])
	_fire_on(i)
	ignited.emit(chunks[i]["id"])


## a burning chunk's flames along its top, its smoke rising, a warm light (look only)
func _fire_on(i: int) -> void:
	if not looks or _fx.has(i):
		return
	var ab: AABB = chunks[i]["aabb"]
	var top := Vector3(ab.get_center().x, ab.end.y - minf(ab.size.y * 0.3, 0.6), ab.get_center().z)
	var ext := Vector3(maxf(ab.size.x * 0.45, 0.3), maxf(ab.size.y * 0.3, 0.2), maxf(ab.size.z * 0.45, 0.3))
	var area := maxf(ab.size.x * ab.size.z, ab.size.y * maxf(ab.size.x, ab.size.z))
	var fl := KCombatFx.puff({"kind": 0, "c": KCombatFx.FLAME, "amount": clampi(int(area * 6.0), 16, 90), "speed": 0.9, "size": Vector2(1.1, 1.8),
		"up": 3.2, "life": 0.8, "box": ext, "at": top, "spread": 12.0})
	var sm := KCombatFx.puff({"kind": 1, "c": SMOKE, "amount": clampi(int(area * 1.5), 6, 30), "speed": 1.2, "size": Vector2(2.4, 2.4),
		"up": 1.6, "life": 4.5, "box": ext * 0.6, "at": top + Vector3(0.0, 1.0, 0.0), "spread": 18.0, "grow": 3.0})
	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.55, 0.2)
	lt.light_energy = 3.0
	lt.omni_range = 9.0
	lt.position = top
	for n: Node3D in [fl, sm, lt]:
		add_child(n)
	_fx[i] = [fl, sm, lt]


func _fire_off(i: int) -> void:
	if not _fx.has(i):
		return
	for n_v: Variant in _fx[i]:
		if is_instance_valid(n_v):
			(n_v as Node).queue_free()
	_fx.erase(i)


## a puff of dust where a piece lands (look only; it frees itself)
func _dust(lp: Vector3, size: float) -> void:
	if not looks or not dust_on:
		return
	var p := KCombatFx.puff({"kind": 1, "c": DUST, "amount": clampi(int(size * 6.0), 8, 40), "speed": 2.0, "size": Vector2(1.6, 1.6),
		"up": 0.3, "life": 2.2, "box": Vector3(size * 0.4, 0.3, size * 0.4), "at": lp, "spread": 80.0, "damping": 1.5, "grow": 2.5})
	p.one_shot = true
	p.explosiveness = 0.9
	add_child(p)
	if is_inside_tree():
		get_tree().create_timer(3.0).timeout.connect(p.queue_free)


## the heat a burning chunk of this building gives a point of another (KDestructWorld's radiant), 0..radiant
func radiant_at(world_p: Vector3) -> float:
	var R := float(KDestructParams.FIRE["radiant_m"])
	var l := _world_xf().affine_inverse() * world_p
	var h := 0.0
	for i in chunks.size():
		if not bool(st[i]["burning"]) or String(st[i]["state"]) != "standing":
			continue
		var dd := _dist_to_box(l, chunks[i]["aabb"])
		if dd < R:
			h = maxf(h, float(KDestructParams.FIRE["radiant"]) * pow(1.0 - dd / R, 2.0))
	return h


func burning_count() -> int:
	var n := 0
	for s: Dictionary in st:
		if bool(s["burning"]) and String(s["state"]) == "standing":
			n += 1
	return n


# ---- each frame -------------------------------------------------------------------------------------------------------

## KRuin's entry (the fight calls it for each of its ruins): passed over when a KDestructWorld steps this building
func step(dt: float, fire: KFireFX = null) -> void:
	if _by_world:
		return
	advance(dt, fire)


func advance(dt: float, fire: KFireFX = null) -> void:
	_t += dt
	if KDestructParams.on:
		_fire_step(dt, fire)
	if _support_dirty:
		_settle()
	_fall_step(dt)
	if looks and heap != null and heap.rev != _heap_drawn:
		_draw_heap()


func _fire_step(dt: float, fire: KFireFX) -> void:
	var F := KDestructParams.FIRE
	# (the fire runs on the game clock: game minutes this step, at the host's clock rate)
	var gm := KDestructParams.game_min(dt)
	var xf := _world_xf()
	var any_heat := fire != null and fire.on
	# the hazards' burn (an incendiary's burning ground, a fire or lava record): their records that burn, once a step.
	# Records only: the ambient fields (KHazardSet.fields, the `hot` day) never heat a building (Sim master, 2026-12-04)
	var hz_burn: Array = []
	if hazards != null:
		for r_v: Variant in hazards.records:
			var kind := String(KHazard.of(r_v)["kind"])
			if kind in ["heat", "fire", "lava"]:
				hz_burn.append(r_v)
	var burning_now: Array = []
	for i in chunks.size():
		if bool(st[i]["burning"]) and String(st[i]["state"]) == "standing":
			burning_now.append(i)
	if not any_heat and burning_now.is_empty() and hz_burn.is_empty():
		var any_in := false
		for v in heat_in:
			if v > 0.0:
				any_in = true
				break
		if not any_in:
			# cooling only
			for i in chunks.size():
				if float(st[i]["warm"]) > 0.0:
					st[i]["warm"] = maxf(0.0, float(st[i]["warm"]) - float(F["cool"]) * gm)
			return
	for i in chunks.size():
		var s: Dictionary = st[i]
		if String(s["state"]) != "standing":
			continue
		var ch: Dictionary = chunks[i]
		var ab: AABB = ch["aabb"]
		var heat := heat_in[i]
		if any_heat and ab.position.y <= lo_y + float(F["ground_h"]):
			var c := xf * ab.get_center()
			var fs: String = fire.state(c.x, c.z)["fire"]
			heat = maxf(heat, float(F["ground_burning"]) if fs == "burning" else (float(F["ground_smoulder"]) if fs == "smouldering" else 0.0))
		if not hz_burn.is_empty() and ab.position.y <= lo_y + float(F["ground_h"]):
			# (at the chunk's foot, half a metre up: where burning ground reaches it)
			var c2 := ab.get_center()
			var hp_w := xf * Vector3(c2.x, ab.position.y + 0.5, c2.z)
			for r2_v: Variant in hz_burn:
				var b_dose := float(KHazard.doses(r2_v, hp_w, hazards.t).get("burn", 0.0))
				if b_dose > 0.0:
					heat = maxf(heat, clampf(b_dose / float(F["hazard_burn"]), 0.0, 1.0))
		for j: int in burning_now:
			if j == i:
				heat = maxf(heat, 1.0)
				continue
			if (ch["under"] as Array).has(j) or (ch["beside"] as Array).has(j) or (ch["holds"] as Array).has(j):
				heat = maxf(heat, float(F["touch"]))
		var m_b := KDestructParams.mat(String(ch["burn_cls"])) if String(ch["burn_cls"]) != "" else {}
		# (it warms towards catching only under heat it can catch from: radiant heat does not light a tiled roof)
		if heat > 0.0 and not m_b.is_empty() and heat >= float(m_b["ign_heat"]):
			s["warm"] = float(s["warm"]) + heat * gm
		else:
			s["warm"] = maxf(0.0, float(s["warm"]) - float(F["cool"]) * gm)
		if not bool(s["burning"]) and not bool(s["burnt"]) and not m_b.is_empty() and float(s["warm"]) >= float(m_b["ign_min"]):
			_catch(i)
		if bool(s["burning"]):
			s["fuel"] = float(s["fuel"]) - gm
			s["hp"] = float(s["hp"]) - float(m_b["burn"]) * gm
			s["char"] = minf(1.0, float(s["char"]) + gm / maxf(float(m_b["fuel_min"]), 0.5) * 1.5)
			if float(s["fuel"]) <= 0.0:
				s["burning"] = false
				s["burnt"] = true
				_fire_off(i)
				_to_ash(i)
		elif heat > 0.0:
			s["char"] = minf(0.6, float(s["char"]) + heat * gm * 0.02)
		_look(i, heat)
		if float(s["hp"]) <= 0.0:
			_break(i, "fire", Vector3(0.0, 0.3, 0.0))


## a burnt-out chunk goes to ash (KBurnFx, krator/fx/burn_fx.gd; KFxSwitch "burn"): its char overlay gives way to the
## burn's char, the cracks and embers in it dying over a few seconds to grey ash. Look only; at most ASH_MAX at once
const ASH_MAX := 24
static var _ashing := 0


func _to_ash(i: int) -> void:
	if not looks or not KFxSwitch.on("burn") or _ashing >= ASH_MAX:
		return
	var node := st[i]["node"] as GeometryInstance3D
	if node == null or not node.is_inside_tree() or node.has_meta(KBurnFx.META):
		return
	node.material_overlay = null
	_ashing += 1
	var tw := KBurnFx.burn(node, 6.0, {"from": 0.72, "to": 1.0, "crumble": 0.03, "seed": float(i % 53) * 1.3})
	if tw != null:
		tw.tween_callback(func() -> void: _ashing -= 1)
	else:
		_ashing -= 1


## its char and embers (a ShaderMaterial of its own once it has any)
func _look(i: int, heat: float) -> void:
	var s: Dictionary = st[i]
	if (s["node"] as Node).has_meta(KBurnFx.META):
		return   # gone to ash under KBurnFx
	if float(s["char"]) <= 0.0 and heat <= 0.0 and s["overlay"] == null:
		return
	if s["overlay"] == null:
		var ov := ShaderMaterial.new()
		ov.shader = CHAR
		s["overlay"] = ov
		(s["node"] as GeometryInstance3D).material_overlay = ov
	var o: ShaderMaterial = s["overlay"]
	o.set_shader_parameter("char_k", clampf(float(s["char"]) * 1.4, 0.0, 1.0))
	o.set_shader_parameter("ember_k", 1.0 if bool(s["burning"]) else clampf(heat, 0.0, 1.0) * 0.5)


func _break(i: int, cause: String, vel: Vector3) -> void:
	var s: Dictionary = st[i]
	if String(s["state"]) != "standing":
		return
	s["state"] = "falling"
	s["cause"] = cause
	s["burning"] = false
	_fire_off(i)
	if cause == "fire":
		_to_ash(i)   # what the fire brought down goes to ash as it lies
	_drop_proxies(i)
	history.append({"t": _t, "id": chunks[i]["id"], "cause": cause})
	# (a piece that falls shows every break face it has; the chunks still standing beside it show theirs toward it)
	var mi0 := s["node"] as MeshInstance3D
	mi0.mesh = chunks[i]["mesh"]
	var cn := mi0.get_node_or_null("Caps")
	if cn != null:
		cn.queue_free()
		mi0.remove_child(cn)
	for j: int in _faced_by.get(String(chunks[i]["key"]), []):
		_show_caps(j)
	chunk_broke.emit(chunks[i]["id"], cause)
	# its mesh hung from a pivot at its centre, so it spins about itself
	var ab: AABB = chunks[i]["aabb"]
	var mi := s["node"] as MeshInstance3D
	var pivot := Node3D.new()
	pivot.name = "Fall_%d" % i
	pivot.position = ab.get_center()
	add_child(pivot)
	remove_child(mi)
	pivot.add_child(mi)
	mi.position = -ab.get_center()
	var h1 := float(abs(hash(String(chunks[i]["id"]) + "s")) % 1000) / 1000.0 - 0.5
	var h2 := float(abs(hash(String(chunks[i]["id"]) + "t")) % 1000) / 1000.0 - 0.5
	var spin := Vector3(h1 * 2.4, h2 * 0.8, -h1 * 1.6) + Vector3(vel.z, 0.0, -vel.x) * 0.25
	var rp := KDestructCut.rest_points(chunks[i])
	_falling_c.append({"i": i, "pivot": pivot, "vel": vel, "spin": spin, "pts": rp["pts"], "com": rp["com"]})
	_support_dirty = true
	_doors_fall(i, pivot)


# ---- doors: a kit door in a wall falls with the wall's chunk ----------------------------------------------------------

## the building's doors as KratorKitDoors made them (add_building_doors' entries, in `rig`): each tied to the standing wall
## chunk nearest its leaf's middle. Returns how many were tied
func attach_doors(rig: Dictionary, entries: Array) -> int:
	_door_rig = rig
	var inv := _world_xf().affine_inverse()
	var n := 0
	for e_v: Variant in entries:
		var ent: Dictionary = e_v
		var p0: Array = (ent.get("rec", {}) as Dictionary).get("p0", [])
		if p0.size() < 3:
			continue
		var lp := inv * Vector3(float(p0[0]), float(p0[1]), float(p0[2]))
		var best := -1
		var best_d := 1.5
		for i in chunks.size():
			if String(chunks[i]["phase"]) != "wall" or String(st[i]["state"]) != "standing":
				continue
			var dd := _dist_to_box(lp, chunks[i]["aabb"])
			if dd < best_d:
				best_d = dd
				best = i
		if best < 0:
			continue
		if not _door_of.has(best):
			_door_of[best] = []
		(_door_of[best] as Array).append(ent)
		n += 1
	return n


## the doors in chunk i's wall come away with it: out of the rig (no more opening, no collision), each torn from its
## frame and toppling outward on a pivot of its own at the leaf's middle, falling and tipping flat as a chunk does
func _doors_fall(i: int, _chunk_pivot: Node3D) -> void:
	if not _door_of.has(i):
		return
	var inv := _world_xf().affine_inverse()
	for e_v: Variant in _door_of[i]:
		var ent: Dictionary = e_v
		_door_out(ent)
		var dn := ent.get("node") as Node3D
		var rec: Dictionary = ent["rec"]
		var mid := inv * KDoor.p0_of(rec)
		var pivot := Node3D.new()
		pivot.name = "Door_%s" % String(ent.get("id", "d")).validate_node_name()
		pivot.position = mid
		add_child(pivot)
		# (outward: the door's own heading, in the building's frame)
		var yaw := float(rec.get("yaw", 0.0)) - _world_xf().basis.get_euler().y
		var out := Vector3(sin(yaw), 0.0, cos(yaw))
		pivot.basis = Basis(Vector3.UP, yaw)
		var size := Vector3(float(rec.get("w", 1.0)), float(rec.get("h", 2.0)), float(rec.get("t", 0.08)))
		# (what it rests on: its leaf's two faces, every DOOR_SAMPLE m, so a step's edge under it meets the leaf, not a gap)
		var dp := PackedVector3Array()
		var nu := maxi(1, int(ceil(size.x / DOOR_SAMPLE)))
		var nv := maxi(1, int(ceil(size.y / DOOR_SAMPLE)))
		for su in nu + 1:
			for sv in nv + 1:
				for sz in [-0.5, 0.5]:
					dp.append(Vector3((float(su) / nu - 0.5) * size.x, (float(sv) / nv - 0.5) * size.y, sz * size.z))
		_falling_c.append({"i": i, "pivot": pivot, "vel": out * 0.8, "spin": Vector3.UP.cross(out) * 1.9, "size": size, "door": true,
			"door_id": String(ent.get("id", "")), "pts": dp, "com": Vector3.ZERO})
		if dn != null and is_instance_valid(dn):
			if dn.is_inside_tree() and pivot.is_inside_tree():
				dn.reparent(pivot, true)
			else:
				# (out of the tree, a test's: its place kept by the chain of transforms up to the top)
				var g := _chain(dn)
				dn.get_parent().remove_child(dn)
				pivot.add_child(dn)
				dn.transform = _chain(pivot).affine_inverse() * g
		door_fell.emit(String(ent.get("id", "")), String(chunks[i]["id"]))
	_door_of.erase(i)


static func _chain(n: Node) -> Transform3D:
	var xf := Transform3D()
	while n != null:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf


func _door_out(ent: Dictionary) -> void:
	ent["broken"] = true
	(ent["rec"] as Dictionary)["locked"] = true
	if not _door_rig.is_empty():
		(_door_rig.get("doors", []) as Array).erase(ent)
		(_door_rig.get("active", []) as Array).erase(ent)
	var sb := ent.get("body") as StaticBody3D
	if sb != null and is_instance_valid(sb):
		sb.queue_free()
	ent["body"] = null
	ent["col_shapes"] = []


## what still stands after a loss: a chunk whose support cost passes what it had whole plus its slack, or that nothing
## grounded reaches now, falls; again until nothing more does
func _settle() -> void:
	_support_dirty = false
	for _round in 64:
		var alive := PackedByteArray()
		alive.resize(chunks.size())
		for i in chunks.size():
			alive[i] = 1 if String(st[i]["state"]) == "standing" else 0
		var cost := KDestructCut.support_costs(chunks, alive)
		var fell := false
		for i in chunks.size():
			if alive[i] == 0 or int(chunks[i]["cost0"]) < 0:
				continue
			var slack := KDestructParams.span_hops(String(chunks[i]["cls"]), float(cut.get("cell", KDestructCut.CELL)))
			if cost[i] < 0 or cost[i] > int(chunks[i]["cost0"]) + slack:
				_break(i, "support", Vector3.ZERO)
				fell = true
		_support_dirty = false
		if not fell:
			break
	_check_down()


func _check_down() -> void:
	if down:
		return
	for i in chunks.size():
		if String(chunks[i]["phase"]) != "foot" and int(chunks[i]["cost0"]) >= 0 and String(st[i]["state"]) == "standing":
			return
	down = true
	# what was left hanging by nothing (signs, finials the cut could not tie to the ground) comes down with it
	for i in chunks.size():
		if String(chunks[i]["phase"]) != "foot" and String(st[i]["state"]) == "standing":
			_break(i, "support", Vector3.ZERO)
	collapsed.emit()


func _ground_local(lp: Vector3) -> float:
	if not ground_fn.is_valid():
		return lo_y
	var xf := _world_xf()
	var wp := xf * lp
	var gy := float(ground_fn.call(wp.x, wp.z))
	return (xf.affine_inverse() * Vector3(wp.x, gy, wp.z)).y


func _fall_step(dt: float) -> void:
	for k in range(_falling_c.size() - 1, -1, -1):
		var f: Dictionary = _falling_c[k]
		var i: int = f["i"]
		var pivot: Node3D = f["pivot"]
		f["vel"] = Vector3(f["vel"]) + Vector3(0.0, -GRAVITY * dt, 0.0)
		pivot.position += Vector3(f["vel"]) * dt
		var sp: Vector3 = f["spin"]
		if sp.length() > 1e-4:
			pivot.rotate(sp.normalized(), sp.length() * dt)
		# its lowest point by its real support points (a post's foot, a slab's corner), each over what is under it there
		var pts: PackedVector3Array = f["pts"]
		var gap := _gap(pivot.basis, pivot.position, pts)
		if gap <= 0.0:
			pivot.position.y -= gap
			var speed := Vector3(f["vel"]).length()
			# it tips over its edge till its weight is over what it stands on: that is where it lies
			# (its way on: its sideways speed, and its spin's at its top, about half its longest side out)
			var ext: Vector3 = f.get("size", (chunks[i]["aabb"] as AABB).size)
			var r_top := maxf(ext.x, maxf(ext.y, ext.z)) * 0.5
			var sp_h: Vector3 = f["spin"]
			sp_h.y = 0.0
			var push := Vector3(f["vel"]) + sp_h.cross(Vector3.UP) * r_top
			var pose := door_pose(pivot.basis, pivot.position, pts, f["size"], push) if bool(f.get("door", false)) else rest_pose(i, pivot.basis, pivot.position, push)
			_tipping.append({"pivot": pivot, "from": pivot.basis.get_rotation_quaternion(), "to": (pose[0] as Basis).get_rotation_quaternion(),
				"p0": pivot.position, "p1": pose[1], "k": 0.0})
			var rest_xf := Transform3D(pose[0], pose[1])
			# (a door lies where it falls: no rubble of its own, no crush to speak of)
			if bool(f.get("door", false)):
				door_rest[String(f.get("door_id", ""))] = {"xf": rest_xf, "size": f["size"]}
			else:
				_land(i, pivot, speed, rest_xf)
			_falling_c.remove_at(k)
	for k2 in range(_tipping.size() - 1, -1, -1):
		var tp: Dictionary = _tipping[k2]
		var pv := tp["pivot"] as Node3D
		tp["k"] = minf(1.0, float(tp["k"]) + dt / TIP_S)
		var e := float(tp["k"])
		e = e * e
		pv.basis = Basis((tp["from"] as Quaternion).slerp(tp["to"], e))
		pv.position = (tp["p0"] as Vector3).lerp(tp["p1"], e)
		if e >= 1.0:
			_tipping.remove_at(k2)


const TIP_S := 0.35             # a landed chunk's tip onto where it lies, seconds
var _tipping: Array = []        # [{pivot, from, to (Quaternion), p0, p1, k}]


## what a piece lands on at local (x, z): the ground, or the standing footing over it (its steps, threshold, plinth)
func support_at(x: float, z: float) -> float:
	var g := lo_y if not ground_fn.is_valid() else _ground_local(Vector3(x, 0.0, z))
	if _feet.is_empty():
		for i in chunks.size():
			if String(chunks[i]["phase"]) == "foot":
				if not chunks[i].has("grid"):
					chunks[i]["grid"] = KDestructCut.grid(KDestructCut.tris(chunks[i]), Transform3D.IDENTITY)
				_feet.append(chunks[i]["grid"])
		if _feet.is_empty():
			_feet.append({})
	# (the footing never falls)
	for fg: Dictionary in _feet:
		g = maxf(g, KDestructCut.grid_at(fg, x, z))
	# (and on it the heap of what fell before)
	if heap != null and heap_on:
		g += heap.at(x, z)
	return g


## the least height of the points `pts` (relative to a pivot at p, turned by b) over what is under each (support_at)
func _gap(b: Basis, p: Vector3, pts: PackedVector3Array) -> float:
	var low := INF
	for q: Vector3 in pts:
		var w := b * q
		low = minf(low, p.y + w.y - support_at(p.x + w.x, p.z + w.z))
	return low


## where a piece comes to rest. First its way on (push: its landing's sideways speed, and its spin's at its top, m/s):
## it rolls over its leading edge while that way pays for its weight's rise (1/2 u^2 against g dh); past the edge it goes
## over, short of it it rocks back. Then quasi-static: grounded on its lowest points, and while its weight (com) is not
## over what it stands on (the points within TIP_EPS of the lowest), turned TIP_STEP about the nearest edge of that toward
## its weight, and grounded again. pts and com relative to its pivot at p, turned by b. Returns [Basis, Vector3 (pivot)]
func settle_pose(b: Basis, p: Vector3, pts: PackedVector3Array, com: Vector3, push: Vector3 = Vector3.ZERO) -> Array:
	if pts.is_empty():
		return [b, p]
	push.y = 0.0
	var energy := 0.5 * push.length_squared()
	if energy > 0.5 * 0.05 * 0.05:
		var dir := push.normalized()
		var axis := Vector3.UP.cross(dir).normalized()
		for _it in 90:
			p.y -= _gap(b, p, pts)
			var cm := b * com
			var y_was := p.y + cm.y
			# its leading edge: of what it stands on, the point furthest along the push
			var lead := -INF
			var Q := Vector3.ZERO
			var gmin := INF
			var W: Array = []
			for q0: Vector3 in pts:
				var w := b * q0
				var gp := p.y + w.y - support_at(p.x + w.x, p.z + w.z)
				W.append([w, gp])
				gmin = minf(gmin, gp)
			for wg: Array in W:
				if float(wg[1]) < gmin + TIP_EPS and (wg[0] as Vector3).dot(dir) > lead:
					lead = (wg[0] as Vector3).dot(dir)
					Q = wg[0]
			if cm.dot(dir) > lead:
				break                  # its weight is past the edge: it goes over
			var R := Basis(axis, TIP_STEP)
			var p2 := p + Q - R * Q
			var b2 := (R * b).orthonormalized()
			p2.y -= _gap(b2, p2, pts)
			energy -= GRAVITY * (p2.y + (b2 * com).y - y_was)
			if energy < 0.0:
				break                  # not enough to lift it over: it rocks back
			p = p2
			b = b2
	for _it in 200:
		var n := pts.size()
		var W := PackedVector3Array()
		W.resize(n)
		var gaps := PackedFloat32Array()
		gaps.resize(n)
		var gmin := INF
		for k in n:
			var w := b * pts[k]
			W[k] = w
			var gp := p.y + w.y - support_at(p.x + w.x, p.z + w.z)
			gaps[k] = gp
			gmin = minf(gmin, gp)
		p.y -= gmin
		var C := PackedVector2Array()
		var cy := INF
		for k in n:
			if gaps[k] < gmin + TIP_EPS:
				C.append(Vector2(W[k].x, W[k].z))
				cy = minf(cy, W[k].y)
		var cm := b * com
		var m2 := Vector2(cm.x, cm.z)
		var near := support_near(C, m2)
		var q: Vector2 = near[1]
		var d := m2 - q
		if bool(near[0]):
			# over what it stands on, and by enough for its height (a frame on its edge, a post on its foot does not
			# stand: the landing knocks it over its nearest edge)
			# (on a line of contacts, a log on its side, it holds only with its weight low over it)
			var hc := maxf(0.0, cm.y - cy)
			if (bool(near[3]) and float(near[2]) >= STAND_K * hc) or (not bool(near[3]) and hc < LINE_H):
				break
			# knocked over that edge: rolled about it (one roll, not a step a time: the weight is behind the edge till the
			# crest, and a step a time would rock it back) till its weight is past it, then it settles on from there
			var u := q - m2
			if u.length() < 1e-3:
				u = Vector2(b.x.x, b.x.z) if Vector2(b.x.x, b.x.z).length() > 0.1 else Vector2(1.0, 0.0)
			u = u.normalized()
			var ax2 := Vector3.UP.cross(Vector3(u.x, 0.0, u.y)).normalized()
			var Q2 := Vector3(q.x, cy, q.y)
			var rolled := false
			for _r in 40:
				var R2 := Basis(ax2, TIP_STEP)
				var b2 := (R2 * b).orthonormalized()
				var p2 := p + Q2 - R2 * Q2
				if _gap(b2, p2, pts) < -TIP_EPS * 0.5:
					break                # (something of it beyond the edge meets the ground first: it rests on that)
				b = b2
				p = p2
				var cm2 := b * com
				if Vector2(cm2.x - Q2.x, cm2.z - Q2.z).dot(u) > 0.0:
					rolled = true
					break
			if not rolled:
				break
			continue
		elif d.length() < 1e-3:
			break
		var axis := Vector3.UP.cross(Vector3(d.x, 0.0, d.y)).normalized()
		var Q := Vector3(q.x, cy, q.y)
		# turned about that edge only till its next point comes down onto what is under it (not past: grounding after a
		# fixed turn lifts the edge it turned on, and the piece walks)
		var lo_t := 0.0
		var hi_t := TIP_STEP
		var R := Basis(axis, hi_t)
		if _gap((R * b).orthonormalized(), p + Q - R * Q, pts) < -TIP_EPS * 0.5:
			for _bi in 10:
				var mid := (lo_t + hi_t) * 0.5
				var Rm := Basis(axis, mid)
				if _gap((Rm * b).orthonormalized(), p + Q - Rm * Q, pts) < -TIP_EPS * 0.5:
					hi_t = mid
				else:
					lo_t = mid
			R = Basis(axis, lo_t)
			if lo_t < 1e-4:
				break                  # (it cannot turn there: what it would turn onto is already under it)
		p += Q - R * Q
		b = (R * b).orthonormalized()
	p.y -= _gap(b, p, pts)
	return [b, p]


## a fallen door's rest: settle_pose on its leaf's tries, then its leaf tried again four times as finely; where a step's
## riser comes up between two tries, the points of the leaf in it are more tries, and it settles again (3 rounds at most)
func door_pose(b: Basis, p: Vector3, pts: PackedVector3Array, size: Vector3, push: Vector3 = Vector3.ZERO) -> Array:
	var P := pts.duplicate()
	var pose := settle_pose(b, p, P, Vector3.ZERO, push)
	var nu := maxi(1, int(ceil(size.x / (DOOR_SAMPLE * 0.25))))
	var nv := maxi(1, int(ceil(size.y / (DOOR_SAMPLE * 0.25))))
	for _round in 3:
		var xf := Transform3D(pose[0], pose[1])
		var worst: Array = []
		for su in nu + 1:
			for sv in nv + 1:
				for sz: float in [-0.5, 0.5]:
					var q := Vector3((float(su) / nu - 0.5) * size.x, (float(sv) / nv - 0.5) * size.y, sz * size.z)
					var wq := xf * q
					var into := support_at(wq.x, wq.z) - wq.y
					if into > TIP_EPS * 0.5:
						worst.append([into, q])
		if worst.is_empty():
			break
		worst.sort_custom(func(a: Array, c: Array) -> bool: return float(a[0]) > float(c[0]))
		for w_v: Variant in worst.slice(0, 32):
			P.append((w_v as Array)[1])
		pose = settle_pose(pose[0], pose[1], P, Vector3.ZERO)
	return pose


## a chunk's rest (settle_pose), then checked against its whole underside: where what is under it (a plinth's edge, a
## step) comes up through the middle of a face its support points do not reach, the point of its underside there is one
## more support point, and it settles again (at most 3 rounds). Returns [Basis, Vector3]
func rest_pose(i: int, b: Basis, p: Vector3, push: Vector3 = Vector3.ZERO) -> Array:
	var rp := KDestructCut.rest_points(chunks[i])
	var P: PackedVector3Array = (rp["pts"] as PackedVector3Array).duplicate()
	var com: Vector3 = rp["com"]
	var to_c := Transform3D(Basis(), -(chunks[i]["aabb"] as AABB).get_center())
	var tv := KDestructCut.tris(chunks[i])
	var pose := settle_pose(b, p, P, com, push)
	for _round in 3:
		var xf := Transform3D(pose[0], pose[1])
		var und := KDestructCut.grid(tv, xf * to_c, KDestructCut.GRID_CELL, true)
		var H: PackedFloat32Array = und["h"]
		var cell := float(und["cell"])
		var o: Vector2 = und["o"]
		var worst: Array = []
		for j in int(und["nz"]):
			for k in int(und["nx"]):
				var hy := H[j * int(und["nx"]) + k]
				if hy == INF:
					continue
				var x := o.x + (k + 0.5) * cell
				var z := o.y + (j + 0.5) * cell
				var into := support_at(x, z) - hy
				if into > TIP_EPS:
					worst.append([into, Vector3(x, hy, z)])
		if worst.is_empty():
			break
		worst.sort_custom(func(a: Array, c: Array) -> bool: return float(a[0]) > float(c[0]))
		var inv := xf.affine_inverse()
		for w_v: Variant in worst.slice(0, 24):
			P.append(inv * ((w_v as Array)[1] as Vector3))
		pose = settle_pose(pose[0], pose[1], P, com)
	_rest_pts[i] = P
	return pose


## is m over the support polygon of the contact points C (x z)? [inside, the nearest point of its edge to m, how far that
## is (0 for a point or a line), whether it is an area]. A point or a line of contacts holds m within 1 cm of it
static func support_near(C: PackedVector2Array, m: Vector2) -> Array:
	if C.size() == 1:
		return [m.distance_to(C[0]) < 0.01, C[0], 0.0, false]
	var H := Geometry2D.convex_hull(C)
	if H.size() > 1 and H[0].is_equal_approx(H[H.size() - 1]):
		H.remove_at(H.size() - 1)
	var area := H.size() >= 3
	var inside := area and Geometry2D.is_point_in_polygon(m, H)
	if H.size() < 2:
		H = C
	var best := Vector2.ZERO
	var bd := INF
	var ne := H.size() if area else 1
	for e in ne:
		var a: Vector2 = H[e]
		var c: Vector2 = H[(e + 1) % H.size()]
		var q := Geometry2D.get_closest_point_to_segment(m, a, c)
		if m.distance_to(q) < bd:
			bd = m.distance_to(q)
			best = q
	return [inside or (not area and bd < 0.01), best, bd if area else 0.0, area]


func _land(i: int, pivot: Node3D, speed: float, rest_xf: Transform3D) -> void:
	var s: Dictionary = st[i]
	if pivot != null and pivot.is_inside_tree():
		preload("res://krator/feel/kcam_feel.gd").add_trauma(clampf(speed / 30.0, 0.0, 0.4), pivot.global_position, 35.0)
	s["state"] = "rubble"
	# (what falls out of a fire, or was warm in it, lies charred; what a blow brought down, dusted)
	s["char"] = maxf(float(s["char"]), 0.85 if (bool(s["burnt"]) or float(s["warm"]) > 1.0) else 0.35)
	_look(i, 0.0)
	var xf := _world_xf()
	var at := xf * pivot.position
	var ab: AABB = chunks[i]["aabb"]
	var mass := float(chunks[i]["mass"])
	_dust(pivot.position, maxf(ab.size.x, ab.size.z))
	# where it lies: its own faces as a heightfield (walked on: floor_at), and what of it is taller than a step over what
	# is under it (steered round: nav_blocks)
	var g := KDestructCut.grid(KDestructCut.tris(chunks[i]), rest_xf * Transform3D(Basis(), -ab.get_center()))
	_grids[i] = g
	_rest[i] = AABB(g["lo"], (g["hi"] as Vector3) - (g["lo"] as Vector3))
	# most of a fallen masonry piece breaks up into loose rubble where it lies: the heap grows round it (after it has
	# settled, so it buries its feet; the next piece lands on it)
	if heap != null and heap_on:
		var vol := KDestructHeap.volume_of(String(chunks[i]["cls"]), mass)
		if vol > 0.0:
			var rc := (_rest[i] as AABB).get_center()
			var r := clampf(0.5 * maxf(ab.size.x, maxf(ab.size.y, ab.size.z)) + 0.8, 1.2, 3.0)
			heap.deposit(Vector2(rc.x, rc.z), vol, r, String(chunks[i]["cls"]))
	# a large piece of masonry that lands hard breaks up: its largest pieces lie on its rubble, where they are walked on
	var frag_xf: Array = []
	# (a wall that topples strikes as hard as its middle fell: the speed of that drop, if more than it came down at)
	var drop := maxf(0.0, ab.get_center().y - rest_xf.origin.y)
	if _shatters(i, maxf(speed, sqrt(2.0 * GRAVITY * drop))):
		frag_xf = _shatter(i, rest_xf)
		if not frag_xf.is_empty():
			var tvf := PackedVector3Array()
			for fx: Array in frag_xf:
				for p: Vector3 in KDestructCut.tris(fx[0]):
					tvf.append((fx[1] as Transform3D) * p)
			g = KDestructCut.grid(tvf, Transform3D())
			_grids[i] = g
			_rest[i] = AABB(g["lo"], (g["hi"] as Vector3) - (g["lo"] as Vector3))
	var tall := PackedVector2Array()
	var y0 := INF
	var cell := float(g["cell"])
	var o: Vector2 = g["o"]
	var H: PackedFloat32Array = g["h"]
	for j in int(g["nz"]):
		for i2 in int(g["nx"]):
			var hy := H[j * int(g["nx"]) + i2]
			if hy == -INF:
				continue
			var x0 := o.x + i2 * cell
			var z0 := o.y + j * cell
			var sy := support_at(x0 + cell * 0.5, z0 + cell * 0.5)
			if hy - sy <= STEP:
				continue
			y0 = minf(y0, sy)
			tall.append_array([Vector2(x0, z0), Vector2(x0 + cell, z0), Vector2(x0 + cell, z0 + cell), Vector2(x0, z0 + cell)])
	if not tall.is_empty():
		var hull := Geometry2D.convex_hull(tall)
		if hull.size() > 1 and hull[0].is_equal_approx(hull[hull.size() - 1]):
			hull.remove_at(hull.size() - 1)
		_blocks[i] = [hull, y0, float((g["hi"] as Vector3).y)]
	nav_rev += 1
	if collide:
		var body := StaticBody3D.new()
		body.name = "Rest_%d" % i
		var cs := CollisionShape3D.new()
		# (broken up: a hull a piece, where each lies)
		for fx2: Array in frag_xf:
			var cf := CollisionShape3D.new()
			var cpf := ConvexPolygonShape3D.new()
			cpf.points = KDestructCut.rest_points(fx2[0])["pts"]
			cf.shape = cpf
			cf.transform = (fx2[1] as Transform3D) * Transform3D(Basis(), ((fx2[0] as Dictionary)["aabb"] as AABB).get_center())
			body.add_child(cf)
		# its hull from its support points (a post's foot is a foot); a skin of a chunk is thin: then its box, at least
		# 0.12 m every way, so a foot does not pass through
		if not frag_xf.is_empty():
			cs = null
		elif ab.size.x > 0.06 and ab.size.y > 0.06 and ab.size.z > 0.06:
			var cp := ConvexPolygonShape3D.new()
			cp.points = _rest_pts.get(i, KDestructCut.rest_points(chunks[i])["pts"])
			cs.shape = cp
		else:
			var bs := BoxShape3D.new()
			bs.size = Vector3(maxf(ab.size.x, 0.12), maxf(ab.size.y, 0.12), maxf(ab.size.z, 0.12))
			cs.shape = bs
		if cs != null:
			body.add_child(cs)
		if frag_xf.is_empty():
			pivot.add_child(body)
		else:
			add_child(body)
		s["rest_body"] = body
	if speed > 2.0 and mass > 1.0:
		# (what it crushes is under where it comes to lie, tipped over: the middle of its rest and half its reach there, and at
		# least its own size round where it struck)
		var rb: AABB = _rest[i]
		var rc2 := rb.get_center()
		var reach := maxf(0.5 * Vector2(rb.size.x, rb.size.z).length(), maxf(ab.size.x, ab.size.z) * 0.6)
		crushed.emit(xf * Vector3(rc2.x, rb.position.y, rc2.z), reach, KDestructParams.CRUSH_K * sqrt(mass * speed))
	# the rubble record: one box over everything lying on the ground (local), regrown as each piece lands
	var piece := AABB(pivot.position - Vector3(maxf(ab.size.x, ab.size.z) * 0.5, 0.0, maxf(ab.size.x, ab.size.z) * 0.5), Vector3(maxf(ab.size.x, ab.size.z), 1.0, maxf(ab.size.x, ab.size.z)))
	_rubble_box = piece if not _has_rubble else _rubble_box.merge(piece)
	_has_rubble = true
	if hazards != null:
		var rid := id + ":rubble"
		if hazards.by_id.has(rid):
			hazards.remove(rid)
		var c := xf * _rubble_box.get_center()
		hazards.add(KHazard.record(rid, Vector3(c.x, xf.origin.y + lo_y, c.z), {"kind": "rubble",
			"shape": {"type": "box", "w": _rubble_box.size.x, "d": _rubble_box.size.z, "h": 2.0}}, -rotation.y))
	piece_fell.emit({"id": chunks[i]["id"], "state": "rubble", "c": pivot.position})


## a standing chunk's break faces toward the chunks beside it that have gone (KDestructCut.caps_mesh), as a child of its
## node: made again each time one of them goes
func _show_caps(j: int) -> void:
	if String(st[j]["state"]) != "standing":
		return
	var mi := st[j]["node"] as MeshInstance3D
	var m := KDestructCut.caps_mesh(chunks[j], func(k: String) -> bool: return _by_key.has(k) and String(st[_by_key[k]]["state"]) == "standing")
	var cn := mi.get_node_or_null("Caps") as MeshInstance3D
	if m == null:
		if cn != null:
			cn.mesh = null
		return
	if cn == null:
		cn = MeshInstance3D.new()
		cn.name = "Caps"
		mi.add_child(cn)
	cn.mesh = m


## whether a landed piece breaks up: masonry (a class that makes rubble), longer than SHATTER_SIZE, landing faster than
## SHATTER_V, or brought down with the whole building (a ground storey's wall the house came down on does not stand whole
## in its rubble, however little it fell)
func _shatters(i: int, speed: float) -> bool:
	if not shatter_on or (speed <= SHATTER_V and String(st[i].get("cause", "")) != "collapse"):
		return false
	return _may_shatter(i)


## masonry, longer than SHATTER_SIZE, of a building cut by default (its fragments are that cut's halves)
func _may_shatter(i: int) -> bool:
	if _proto.is_empty() or float(cut.get("cell", KDestructCut.CELL)) != KDestructCut.CELL or Vector2(cut.get("org", Vector2.ZERO)) != Vector2.ZERO:
		return false
	var ch: Dictionary = chunks[i]
	if not String(ch["cls"]) in KDestructHeap.MINERAL or String(ch["phase"]) == "foot":
		return false
	var sz := (ch["aabb"] as AABB).size
	return maxf(sz.x, maxf(sz.y, sz.z)) > SHATTER_SIZE


## the piece breaks up where it lies (rest_xf: its pose about its box's middle, local): its pieces are its cell's halves in
## the building's half-cell cut (KDestructCut.fragments, cut with the building). Its FRAG_KEEP largest pieces are drawn
## near where they were in it, spread a little from its middle, each laid on its broad side, turned and tipped a little
## (fixed by each piece's id), let down onto what is under it now (the heap holds the piece's rubble) and sunk into it by
## FRAG_SINK of its least size; the whole piece is no longer drawn. Returns [[fragment, its
## transform (the building's frame to where it lies)]], [] when it does not break (one piece)
func _shatter(i: int, rest_xf: Transform3D) -> Array:
	var ch: Dictionary = chunks[i]
	var frags := KDestructCut.fragments(pid, _proto, ch)
	if frags.size() < 2:
		return []
	var ab: AABB = ch["aabb"]
	var base := rest_xf * Transform3D(Basis(), -ab.get_center())
	var rc := rest_xf.origin
	var order: Array = []
	for n in frags.size():
		var fs := (frags[n]["aabb"] as AABB).size
		order.append([maxf(fs.x, maxf(fs.y, fs.z)) * float(frags[n]["area"]), n])
	order.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]) or (float(a[0]) == float(b[0]) and int(a[1]) < int(b[1])))
	var holder := Node3D.new()
	holder.name = "Frags_%d" % i
	add_child(holder)
	var mi0 := st[i]["node"] as MeshInstance3D
	var out: Array = []
	for ov: Array in order:
		if out.size() >= FRAG_KEEP:
			break
		var fr: Dictionary = frags[int(ov[1])]
		var fb: AABB = fr["aabb"]
		if maxf(fb.size.x, maxf(fb.size.y, fb.size.z)) < 0.2:
			continue
		var hs := absi(hash(String(fr["id"])))
		var r1 := float(hs % 1000) / 1000.0 - 0.5
		var r2 := float((hs / 1000) % 1000) / 1000.0 - 0.5
		var r3 := float((hs / 1000000) % 1000) / 1000.0 - 0.5
		var c0 := base * fb.get_center()
		var spread := Vector3(c0.x - rc.x, 0.0, c0.z - rc.z) * 0.25 + Vector3(r1, 0.0, r2) * 0.4
		# (laid on its broad side: its thinnest way up, turned any way about that, tipped a little)
		# (by its whole mesh's box, break faces and all: what it lies on)
		var ms := (fr["mesh"] as ArrayMesh).get_aabb().size
		var lay := Basis()
		if ms.x <= ms.y and ms.x <= ms.z:
			lay = Basis(Vector3.FORWARD, PI * 0.5)
		elif ms.z <= ms.y:
			lay = Basis(Vector3.RIGHT, PI * 0.5)
		var ax := Vector3(r2, 0.0, -r1)
		var tilt := Basis(ax.normalized(), r3 * FRAG_TIP) if ax.length() > 1e-3 else Basis()
		var about := Transform3D(tilt * Basis(Vector3.UP, r1 * TAU) * lay, c0 + spread)
		# (let down onto what is under it by its support points, and sunk in)
		var pts: PackedVector3Array = KDestructCut.rest_points(fr)["pts"]
		var gap := INF
		for p: Vector3 in pts:
			var q := about * p
			gap = minf(gap, q.y - support_at(q.x, q.z))
		if gap == INF:
			gap = 0.0
		about.origin.y -= gap + FRAG_SINK * minf(fb.size.x, minf(fb.size.y, fb.size.z))
		var xf := about * Transform3D(Basis(), -fb.get_center())
		var mi := MeshInstance3D.new()
		mi.mesh = fr["mesh"]
		mi.transform = xf
		mi.material_overlay = mi0.material_overlay
		mi.set_meta("torn", (fr.get("cap_parts", {}) as Dictionary).size())
		holder.add_child(mi)
		out.append([fr, xf])
	if out.is_empty():
		holder.queue_free()
		return []
	mi0.visible = false
	st[i]["frags"] = holder
	return out


## the heap's mesh, made again when it has grown (a frame's landings at once), in the look of what it holds most of
const HEAP_LOOK := {"earth": ["earth.adobe", 1.5, "a89884"], "brick": ["ground.rubble.demolition", 1.5, "c8b0a0"],
	"roof": ["ground.rubble.demolition", 1.5, "c0b8ae"]}
const HEAP_DEFAULT := ["wall.rubble.limewash", 1.5, "c4bcb0"]   # (stone and its render: the wall's own rubble, limewash on it)


func _draw_heap() -> void:
	_heap_drawn = heap.rev
	var m := heap.mesh(support_base)
	if m == null:
		return
	if _heap_mi == null:
		_heap_mi = MeshInstance3D.new()
		_heap_mi.name = "Heap"
		add_child(_heap_mi)
	_heap_mi.mesh = m
	_heap_mi.material_override = heap_mat()


## the heap's material: rubble's library set by what it holds most of (HEAP_LOOK), tinted so its mean colour is its own
## walls' (heap_tint): a Highlands house's grey stone, a Yuni house's red banco. Without the images, the fixed tint
func heap_mat() -> StandardMaterial3D:
	var lk: Array = HEAP_LOOK.get(heap.main_cls() if heap != null else "", HEAP_DEFAULT)
	return KProcMesh.lib_mat(String(lk[0]), float(lk[1]), heap_tint(String(lk[0]), String(lk[2])), 0.0, 1.0, 1.0)


const MASONRY := ["stone", "brick", "earth", "paving"]   # what a heap is the colour of (a render's wall: what it renders)
static var _wall_mean := {}     # prototype id -> its masonry's mean colour (linear), or null without the images
static var _lib_mean := {}      # library set -> its albedo's mean colour (linear), or null


## the tint (sRGB hex) that brings the rubble set `lib`'s mean colour to this building's masonry's: their ratio in linear
## light, scaled into 0..1. `fallback` where either has no image
func heap_tint(lib: String, fallback: String) -> String:
	var wm: Variant = wall_mean()
	var hm: Variant = lib_mean(lib)
	if wm == null or hm == null:
		return fallback
	var w := wm as Color
	var r := hm as Color
	var t := Color(w.r / maxf(r.r, 0.01), w.g / maxf(r.g, 0.01), w.b / maxf(r.b, 0.01))
	var top := maxf(t.r, maxf(t.g, t.b))
	if top > 1.0:
		t = Color(t.r / top, t.g / top, t.b / top)
	return t.linear_to_srgb().to_html(false)


## the area-weighted mean colour (linear) of the building's bearing masonry (stone, brick, earth, paving; under a render,
## what it renders), from its library sets' images; null where none has one. Once a prototype
func wall_mean() -> Variant:
	if _wall_mean.has(pid):
		return _wall_mean[pid]
	var src_s: Array = _proto.get("surfaces", [])
	var src_m: Array = (_proto.get("meta", {}) as Dictionary).get("surfaces", [])
	var by_lib := {}
	for ch: Dictionary in chunks:
		if String(ch["phase"]) != "wall":
			continue
		var faces: ArrayMesh = ch.get("faces", ch["mesh"])
		var sis: Array = ch.get("src", [])
		for k in mini(sis.size(), faces.get_surface_count()):
			var si := int(sis[k])
			if si >= src_s.size():
				continue
			var s: Dictionary = src_s[si]
			var md: Dictionary = src_m[si] if si < src_m.size() else {}
			var lib: Variant = md.get("lib", s.get("lib"))
			if lib == null or not KDestructParams.class_of(lib, md.get("fam", s.get("fam"))) in MASONRY:
				continue
			var a := faces.surface_get_arrays(k)
			var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var I: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var ar := 0.0
			for q in range(0, I.size(), 3):
				ar += (V[I[q + 1]] - V[I[q]]).cross(V[I[q + 2]] - V[I[q]]).length() * 0.5
			by_lib[String(lib)] = float(by_lib.get(String(lib), 0.0)) + ar
	var sum := Color(0, 0, 0)
	var tot := 0.0
	for lb: String in by_lib:
		var lm: Variant = lib_mean(lb)
		if lm == null:
			continue
		var c := lm as Color
		var wgt := float(by_lib[lb])
		sum = Color(sum.r + c.r * wgt, sum.g + c.g * wgt, sum.b + c.b * wgt)
		tot += wgt
	var out: Variant = null if tot <= 0.0 else Color(sum.r / tot, sum.g / tot, sum.b / tot)
	_wall_mean[pid] = out
	return out


## a library set's albedo's mean colour (linear), from its image's smallest mips; null without the image
static func lib_mean(lib: String) -> Variant:
	if _lib_mean.has(lib):
		return _lib_mean[lib]
	var out: Variant = null
	var t := KProcMesh.tex(lib, "albedo")
	if t != null:
		var img := t.get_image()
		if img != null and not img.is_empty():
			img = img.duplicate() as Image
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGB8)
			img.resize(16, 16, Image.INTERPOLATE_TRILINEAR)
			var s := Color(0, 0, 0)
			for y in 16:
				for x in 16:
					var c := img.get_pixel(x, y).srgb_to_linear()
					s = Color(s.r + c.r, s.g + c.g, s.b + c.b)
			out = Color(s.r / 256.0, s.g / 256.0, s.b / 256.0)
	_lib_mean[lib] = out
	return out


## what the heap lies on at local (x, z): the ground and the standing footing (support_at without the heap)
func support_base(x: float, z: float) -> float:
	var was := heap_on
	heap_on = false
	var g := support_at(x, z)
	heap_on = was
	return g


func is_settled() -> bool:
	return _falling_c.is_empty() and _tipping.is_empty()


## KRuin's: nothing of a kit building gives way underfoot (its floors are not walked yet)
func load_at(_feet: Vector3, _dt: float, _mass: float = 80.0) -> Dictionary:
	return {}


## KRuin's: the highest surface at world (x, z) at or under the feet: here the fallen chunks' own faces where they lie (a
## walker steps up onto debris no higher than STEP over its feet; between a piece's posts is the ground); -INF where none
func floor_at(x: float, z: float, feet_y: float) -> float:
	if _grids.is_empty() and (heap == null or not heap_on or heap.rev == 0):
		return -INF
	var xf := _world_xf()
	var l := xf.affine_inverse() * Vector3(x, feet_y, z)
	var best := -INF
	# the heap's top (walked up its slope a step at a time)
	if heap != null and heap_on and heap.at(l.x, l.z) > 0.02:
		var hy0 := support_at(l.x, l.z)
		if hy0 <= l.y + STEP:
			best = (xf * Vector3(l.x, hy0, l.z)).y
	for i: int in _grids:
		var hy := KDestructCut.grid_at(_grids[i], l.x, l.z)
		if hy == -INF or hy > l.y + STEP:
			continue
		best = maxf(best, (xf * Vector3(l.x, hy, l.z)).y)
	return best


## KRuin's: the footprint and its margin, and wherever its debris lies
func covers(x: float, z: float) -> bool:
	if super.covers(x, z):
		return true
	var l := _world_xf().affine_inverse() * Vector3(x, 0.0, z)
	if heap != null and heap_on and heap.at(l.x, l.z) > 0.02:
		return true
	for i: int in _grids:
		if KDestructCut.grid_at(_grids[i], l.x, l.z) != -INF:
			return true
	return false


## what a fight's nav steers round (KNav.bake reads it from any ruin that has it): each fallen piece's part taller than a
## step, as [outline (world, PackedVector3Array), elevation, height] for add_projected_obstruction. Lower debris is not in
## it: that is walked over (floor_at)
func nav_blocks() -> Array:
	var out: Array = []
	var xf := _world_xf()
	for i: int in _blocks:
		var bl: Array = _blocks[i]
		var pts := PackedVector3Array()
		for v: Vector2 in (bl[0] as PackedVector2Array):
			pts.append(xf * Vector3(v.x, float(bl[1]), v.y))
		if pts.size() < 3:
			continue
		var y0 := (xf * Vector3(0.0, float(bl[1]), 0.0)).y
		out.append([pts, y0 - 0.2, float(bl[2]) - float(bl[1]) + 0.4])
	return out


## the whole building comes down (KRuin's entry): every chunk but the footing, pushed away from `from`
func collapse(from: Vector3 = Vector3.ZERO) -> void:
	if down:
		return
	var l := _world_xf().affine_inverse() * from
	for i in chunks.size():
		if String(chunks[i]["phase"]) == "foot" or String(st[i]["state"]) != "standing":
			continue
		var dir := (chunks[i]["aabb"] as AABB).get_center() - l
		dir.y = 0.0
		_break(i, "collapse", dir.normalized() * 1.2 if dir.length() > 0.1 else Vector3.ZERO)
	_settle()


# ---- the record a sim or a save holds ---------------------------------------------------------------------------------

func state_record() -> Dictionary:
	var broken: Array = []
	var hp := {}
	var ch := {}
	for i in chunks.size():
		var cid: String = chunks[i]["id"]
		if String(st[i]["state"]) != "standing":
			broken.append(cid)
			continue
		if float(st[i]["hp"]) < 1.0:
			hp[cid] = snappedf(float(st[i]["hp"]), 0.001)
		if float(st[i]["char"]) > 0.0:
			ch[cid] = snappedf(float(st[i]["char"]), 0.001)
	var rec := {"id": id, "pid": pid, "down": down, "broken": broken, "hp": hp, "char": ch}
	# (the rubble heap its fallen masonry made, so a loaded ruin lies in its rubble)
	if heap != null and heap.rev > 0:
		rec["heap"] = heap.to_record()
	return rec


## put a building back as a record left it: broken chunks are gone at once (hidden, their nav boxes dropped), no fall;
## their rubble heap is put back as it lay (walked on, drawn); the pieces lying on it are not (the heap holds their
## volume); the rubble hazard record is the host's (KHazardSet's own save)
func apply_state(rec: Dictionary) -> void:
	var by := {}
	for i in chunks.size():
		by[String(chunks[i]["id"])] = i
	for cid_v: Variant in rec.get("broken", []):
		var i: int = by.get(String(cid_v), -1)
		if i < 0 or String(st[i]["state"]) != "standing":
			continue
		st[i]["state"] = "rubble"
		_drop_proxies(i)
		(st[i]["node"] as Node3D).visible = false
		for e_v: Variant in _door_of.get(i, []):
			_door_out(e_v)
			var dn := (e_v as Dictionary).get("node") as Node3D
			if dn != null and is_instance_valid(dn):
				dn.visible = false
		_door_of.erase(i)
	for cid2: String in (rec.get("hp", {}) as Dictionary):
		if by.has(cid2):
			st[by[cid2]]["hp"] = float(rec["hp"][cid2])
	for cid3: String in (rec.get("char", {}) as Dictionary):
		if by.has(cid3):
			st[by[cid3]]["char"] = float(rec["char"][cid3])
			_look(by[cid3], 0.0)
	down = bool(rec.get("down", false))
	if heap != null and rec.get("heap") is Dictionary and heap.load_record(rec["heap"]):
		nav_rev += 1
		if looks:
			_draw_heap()
	for j in chunks.size():
		_show_caps(j)


func standing_count(phase: String = "") -> int:
	var n := 0
	for i in chunks.size():
		if String(st[i]["state"]) == "standing" and (phase == "" or String(chunks[i]["phase"]) == phase):
			n += 1
	return n


func index_of(cid: String) -> int:
	for i in chunks.size():
		if String(chunks[i]["id"]) == cid:
			return i
	return -1
