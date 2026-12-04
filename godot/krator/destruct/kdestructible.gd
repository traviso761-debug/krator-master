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
## A broken chunk falls (gravity, spin, a push from its cause), and lies where its rotated box meets the ground; landing
## hard it crushes (`crushed`, as a ruin's debris); what lies there is a `rubble` record (hard going). With every chunk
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
var _rest: Dictionary = {}      # chunk index -> AABB (local): where a landed chunk lies, walked on (floor_at)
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
	cut = KDestructCut.cut(pid, proto)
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
		mi.mesh = ch["mesh"]
		add_child(mi)
		st.append({"hp": 1.0, "warm": 0.0, "burning": false, "fuel": 0.0, "burnt": false, "char": 0.0, "state": "standing",
			"node": mi, "overlay": null, "proxies": []})
		_make_proxies(i)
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


## a blast at world `at`: every standing chunk within `radius` of it takes p = force (1 - d/r)^2 kPa against its rupture.
## Returns the ids it broke
func blast(at: Vector3, radius: float, force: float) -> Array:
	var out: Array = []
	if not KDestructParams.on or radius <= 0.0:
		return out
	var xi := _world_xf().affine_inverse()
	var l := xi * at
	for i in chunks.size():
		if String(st[i]["state"]) != "standing" or String(chunks[i]["phase"]) == "foot":
			continue
		var ab: AABB = chunks[i]["aabb"]
		var dist := _dist_to_box(l, ab)
		if dist >= radius:
			continue
		var p := force * pow(1.0 - dist / radius, 2.0)
		var m := KDestructParams.mat(String(chunks[i]["cls"]))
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
		elif heat > 0.0:
			s["char"] = minf(0.6, float(s["char"]) + heat * gm * 0.02)
		_look(i, heat)
		if float(s["hp"]) <= 0.0:
			_break(i, "fire", Vector3(0.0, 0.3, 0.0))


## its char and embers (a ShaderMaterial of its own once it has any)
func _look(i: int, heat: float) -> void:
	var s: Dictionary = st[i]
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
	s["burning"] = false
	_fire_off(i)
	_drop_proxies(i)
	history.append({"t": _t, "id": chunks[i]["id"], "cause": cause})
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
	_falling_c.append({"i": i, "pivot": pivot, "vel": vel, "spin": spin})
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
		_falling_c.append({"i": i, "pivot": pivot, "vel": out * 0.8, "spin": Vector3.UP.cross(out) * 1.9, "size": size, "door": true})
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
			var slack := int(KDestructParams.mat(String(chunks[i]["cls"]))["slack"])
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
		# its lowest point by its rotated box
		var ab: AABB = chunks[i]["aabb"]
		var bsize: Vector3 = f.get("size", ab.size)
		var half := bsize * 0.5
		var low := INF
		for cx in [-1.0, 1.0]:
			for cy in [-1.0, 1.0]:
				for cz in [-1.0, 1.0]:
					low = minf(low, (pivot.basis * Vector3(half.x * cx, half.y * cy, half.z * cz)).y)
		var g := _ground_local(pivot.position)
		if pivot.position.y + low <= g:
			pivot.position.y = g - low
			var speed := Vector3(f["vel"]).length()
			# it tips over onto its broadest face (a slab does not stand on its edge): that is where it lies
			var to := _lying_basis(pivot.basis, bsize)
			var lie_y := g + _half_height(to, bsize)
			_tipping.append({"pivot": pivot, "from": pivot.basis.get_rotation_quaternion(), "to": to.get_rotation_quaternion(),
				"y0": pivot.position.y, "y1": lie_y, "k": 0.0})
			# (a door lies where it falls: no rubble of its own, no crush to speak of)
			if not bool(f.get("door", false)):
				_land(i, pivot, speed, Transform3D(to, Vector3(pivot.position.x, lie_y, pivot.position.z)))
			_falling_c.remove_at(k)
	for k2 in range(_tipping.size() - 1, -1, -1):
		var tp: Dictionary = _tipping[k2]
		var pv := tp["pivot"] as Node3D
		tp["k"] = minf(1.0, float(tp["k"]) + dt / TIP_S)
		var e := float(tp["k"])
		e = e * e
		pv.basis = Basis((tp["from"] as Quaternion).slerp(tp["to"], e))
		# (its centre drops as it tips; never below where it lies)
		pv.position.y = lerpf(float(tp["y0"]), float(tp["y1"]), e)
		if e >= 1.0:
			_tipping.remove_at(k2)


const TIP_S := 0.35             # a landed chunk's tip onto its broadest face, seconds
var _tipping: Array = []        # [{pivot, from, to (Quaternion), y0, y1, k}]


## the rotation that lays a box of `size` on its broadest face: the axis of its smallest side turned to vertical, its
## heading kept from `b`
static func _lying_basis(b: Basis, size: Vector3) -> Basis:
	var ax := 0
	if size.y < size[ax]:
		ax = 1
	if size.z < size[ax]:
		ax = 2
	var cur := b * Vector3([1.0, 0.0, 0.0][ax], [0.0, 1.0, 0.0][ax], [0.0, 0.0, 1.0][ax])
	# the shortest turn that brings that axis up (or down, whichever is nearer)
	var want := Vector3.UP if cur.y >= 0.0 else Vector3.DOWN
	var c := cur.normalized()
	var axis := c.cross(want)
	if axis.length() < 1e-5:
		return b.orthonormalized()
	var ang := c.angle_to(want)
	return (Basis(axis.normalized(), ang) * b).orthonormalized()


static func _half_height(b: Basis, size: Vector3) -> float:
	var h := size * 0.5
	return absf(b.x.y) * h.x + absf(b.y.y) * h.y + absf(b.z.y) * h.z


func _land(i: int, pivot: Node3D, speed: float, rest_xf: Transform3D) -> void:
	var s: Dictionary = st[i]
	s["state"] = "rubble"
	# (what falls out of a fire, or was warm in it, lies charred; what a blow brought down, dusted)
	s["char"] = maxf(float(s["char"]), 0.85 if (bool(s["burnt"]) or float(s["warm"]) > 1.0) else 0.35)
	_look(i, 0.0)
	var xf := _world_xf()
	var at := xf * pivot.position
	var ab: AABB = chunks[i]["aabb"]
	var mass := float(chunks[i]["mass"])
	_dust(pivot.position, maxf(ab.size.x, ab.size.z))
	# where it lies, walked on (floor_at) and, with collision on, a box a body stands on
	var lie := AABB()
	var half := ab.size * 0.5
	var first := true
	for cx in [-1.0, 1.0]:
		for cy in [-1.0, 1.0]:
			for cz in [-1.0, 1.0]:
				var q := rest_xf * Vector3(half.x * cx, half.y * cy, half.z * cz)
				lie = AABB(q, Vector3.ZERO) if first else lie.expand(q)
				first = false
	_rest[i] = lie
	if collide:
		var body := StaticBody3D.new()
		body.name = "Rest_%d" % i
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		# (a skin of a chunk is thin: its box at least 0.12 m every way, so a foot does not pass through)
		bs.size = Vector3(maxf(ab.size.x, 0.12), maxf(ab.size.y, 0.12), maxf(ab.size.z, 0.12))
		cs.shape = bs
		body.add_child(cs)
		pivot.add_child(body)
		s["rest_body"] = body
	if speed > 2.0 and mass > 1.0:
		crushed.emit(at, maxf(ab.size.x, ab.size.z) * 0.6, KDestructParams.CRUSH_K * sqrt(mass * speed))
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


func is_settled() -> bool:
	return _falling_c.is_empty() and _tipping.is_empty()


## KRuin's: nothing of a kit building gives way underfoot (its floors are not walked yet)
func load_at(_feet: Vector3, _dt: float, _mass: float = 80.0) -> Dictionary:
	return {}


## KRuin's: the highest surface at world (x, z) at or under the feet: here the tops of the fallen chunks (a walker steps
## up onto debris no higher than STEP over its feet); -INF where none lies
func floor_at(x: float, z: float, feet_y: float) -> float:
	if _rest.is_empty():
		return -INF
	var xf := _world_xf()
	var l := xf.affine_inverse() * Vector3(x, feet_y, z)
	var best := -INF
	for i: int in _rest:
		var lie: AABB = _rest[i]
		if l.x < lie.position.x or l.x > lie.end.x or l.z < lie.position.z or l.z > lie.end.z:
			continue
		if lie.end.y > l.y + STEP:
			continue
		best = maxf(best, (xf * Vector3(l.x, lie.end.y, l.z)).y)
	return best


## KRuin's: the footprint and its margin, and wherever its debris lies
func covers(x: float, z: float) -> bool:
	if super.covers(x, z):
		return true
	var l := _world_xf().affine_inverse() * Vector3(x, 0.0, z)
	for i: int in _rest:
		var lie: AABB = _rest[i]
		if l.x >= lie.position.x and l.x <= lie.end.x and l.z >= lie.position.z and l.z <= lie.end.z:
			return true
	return false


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
	return {"id": id, "pid": pid, "down": down, "broken": broken, "hp": hp, "char": ch}


## put a building back as a record left it: broken chunks are gone at once (hidden, their nav boxes dropped), no fall;
## where their rubble lies is the host's record (the rubble hazard record, kept by KHazardSet's own save)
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
