extends "res://sanctum/sn_zone.gd"
## A ZONE OF THE HOUSE OF THE NINTH SPOKE: the Sanctum's (its lamps, bakes, probes, doors, movers and uses), with the plan of this house, lamps that keep
## the hours, and the hands a trap has. In a builder:
##   z.call("lit", lamp, "day" | "night" | "dawn" | "dusk")     the lamp is at its full strength then, and out when it is not
##   z.call("snare", at, r, act, {when, again})                  whoever sets foot there (a trap: `act` is called once)

const BnPlan := preload("res://black_ninth/bn_plan.gd")
const Words := preload("res://black_ninth/bn_words.gd")

var hours: Array = []                  # [Light3D, energy, when, floor]
var beams: Array = []                  # [a drawn beam, its colour, its lamp, the lamp's energy when it was drawn]
var snares: Array = []                 # [centre, radius or half sizes, act, when, armed, again, inside]


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super.setup(p_id, xform, p_mats, p_host, p_bit)
	spec = (BnPlan.ZONES.get(id, {}) as Dictionary).duplicate()
	pticks.append(_tick_snares)


func finish(static_root: Node3D) -> void:
	var lines: Dictionary = Words.table(id, "LINES", {})      # (a builder's table: what is outlined for a use or a note that no box can find, by the names of what moves or stands in its zone)
	if not lines.is_empty():
		set_meta("lines", lines.merged(get_meta("lines", {}), true))
	if has_meta("lane"):      # (the stair inside the wall has an air of its own, before those of the rooms beside it)
		set_meta("airs", (get_meta("lane") as Array) + (get_meta("airs", []) as Array))
	super.finish(static_root)
	at_hour(float(host.call("day_k")) if host.has_method("day_k") else 0.0, 0.0, 18.0)


## A lamp lights its own zone, and people. What else stands before it and is a neighbour's (the tower's wall beside a landing's lantern, the door of the next storey)
## has to be named here, or a wall beside a burning lamp is black and one looks for the fault in the wall. `sanctum/tools/borders.py` finds them all
func lights_too(l: Light3D, others: Array) -> Light3D:
	var own: Dictionary = host.get("its_layer")
	for o: String in others:
		var b := 1 << int(own.get(o, 1 + (host.get("its_order") as Array).find(o)))
		l.light_cull_mask |= b
		if l.shadow_enabled:
			l.shadow_caster_mask |= b
	return l


func lit(l: Light3D, when: String, least := 0.0) -> Light3D:
	hours.append([l, l.light_energy, when, least])
	return l


func at_hour(day: float, dawn: float, _h: float) -> void:
	for q: Array in hours:
		var l: Light3D = q[0]
		if not is_instance_valid(l):
			continue
		var k := day
		match str(q[2]):
			"night": k = 1.0 - day
			"dawn": k = dawn
			"dusk": k = 4.0 * day * (1.0 - day)
		k = lerpf(float(q[3]), 1.0, k)
		var e := float(q[1]) * k      # (in steps of a two-hundredth: for a lamp in the bake that changes at every frame the engine reckons its whole box anew at every frame)
		if absf(e - l.light_energy) > 0.005 * float(q[1]) or k == 0.0 or k == 1.0:
			l.light_energy = e
		l.visible = k > 0.004
	for q: Array in beams:      # (what is drawn of a lamp in the air goes out with it)
		if is_instance_valid(q[0]) and is_instance_valid(q[2]):
			var e := (q[2] as Light3D).light_energy / maxf(float(q[3]), 0.0001) if (q[2] as Light3D).visible else 0.0
			(q[0] as MeshInstance3D).visible = e > 0.004
			((q[0] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("col", (q[1] as Vector3) * e)


func shafts(nm: String, fr: Transform3D, wins: Array, lamp: Light3D, lo: Vector3, hi: Vector3, o := {}) -> MeshInstance3D:
	return _beam(super.shafts(nm, fr, wins, lamp, lo, hi, o), lamp)


func fall(nm: String, c: Vector3, foot: Vector2, head: Vector2, lamp: Light3D, o := {}) -> MeshInstance3D:
	return _beam(super.fall(nm, c, foot, head, lamp, o), lamp)


func _beam(mi: MeshInstance3D, lamp: Light3D) -> MeshInstance3D:
	if mi != null:
		beams.append([mi, (mi.material_override as ShaderMaterial).get_shader_parameter("col"), lamp, lamp.light_energy])
	return mi


## as the Sanctum's, and `when`: a use that is there only while this is so (a ladder that hangs down, a bowl one has thought of)
func use(p: Vector3, prompt: String, act: Callable, o := {}) -> Dictionary:
	if o.has("when"):
		var w: Callable = o["when"]
		var u: Callable = o.get("until", Callable())
		o = o.duplicate()
		o["until"] = func() -> bool: return not bool(w.call()) or (u.is_valid() and bool(u.call()))
	return super.use(p, prompt, act, o)


## r: a radius, or half sizes across the zone's axes (Vector3)
func snare(at: Vector3, r: Variant, act: Callable, o := {}) -> void:
	snares.append({"at": at, "r": r, "act": act, "when": o.get("when", Callable()), "again": o.get("again", false), "armed": true, "in": false, "out": o.get("out", Callable())})


func _tick_snares(_dt: float) -> void:
	if snares.is_empty() or host == null or not bool(host.get("walk_mode")) or not (host.get("haul_now") as Dictionary).is_empty():
		return
	var p := transform.affine_inverse() * ((host.get("walker") as Node3D).global_position)
	for q: Dictionary in snares:
		var d := p - (q["at"] as Vector3)
		var is_in: bool
		if q["r"] is Vector3:
			var h: Vector3 = q["r"]
			is_in = absf(d.x) < h.x and absf(d.y) < h.y and absf(d.z) < h.z
		else:
			is_in = Vector2(d.x, d.z).length() < float(q["r"]) and absf(d.y) < 1.2
		if is_in and not bool(q["in"]) and bool(q["armed"]) and (not (q["when"] as Callable).is_valid() or bool((q["when"] as Callable).call())):
			q["armed"] = bool(q["again"])
			(q["act"] as Callable).call()
		elif not is_in and bool(q["in"]) and (q["out"] as Callable).is_valid():
			(q["out"] as Callable).call()
		q["in"] = is_in


## whether anybody can see what goes round in this zone: he stands in it, or one of these places (openings one sees it through, in the zone's own axes) is before his
## eyes. A thing that moves where nobody looks is not free: every lamp whose light it stands in draws its whole shadow again, each frame (the great wheel alone had
## the temple's columns, lions, cloaks and idol drawn 1,500 times over while one walked round the kora: sanctum/tools/shadow_cost.gd)
func watched(through: Array, reach := 45.0) -> bool:
	if host == null or str(host.get("active")) == id:
		return true
	var c := host.get("cam") as Camera3D
	if c == null:
		return true
	for p: Vector3 in through:
		var w := transform * p
		if c.global_position.distance_squared_to(w) < reach * reach and c.is_position_in_frustum(w):
			return true
	return false


## the same, to the letter: whether one of these places can be seen from where he stands through one of these openings, each [its middle, half its width as a vector,
## half its height]. (A doorway that is before his eyes at a slant shows nothing of what goes round behind it, and it was that doorway that kept the wheel going)
func seen_through(openings: Array, places: Array) -> bool:
	if host == null or str(host.get("active")) == id:
		return true
	var c := host.get("cam") as Camera3D
	if c == null:
		return true
	var e := transform.affine_inverse() * c.global_position
	for o: Array in openings:
		var m: Vector3 = o[0]
		var u: Vector3 = o[1]
		var n := u.cross(Vector3.UP).normalized()
		var de := (e - m).dot(n)
		for p: Vector3 in places:
			var dp := (p - m).dot(n)
			if de * dp < 0.0:
				var q := e.lerp(p, de / (de - dp))
				if absf((q - m).dot(u.normalized())) < u.length() and absf(q.y - m.y) < float(o[2]) and c.is_position_in_frustum(transform * q):
					return true
	return false


## (the Sanctum's stores and hangings are its own plan's: this house draws its stores where its rooms are drawn)
func stores() -> void:
	if ResourceLoader.exists("res://black_ninth/bn_stores.gd"):
		(load("res://black_ninth/bn_stores.gd") as Script).call("draw", self)


func portieres(_kit: Kit, _o: Dictionary) -> void:
	pass


## somebody arrives here who did not come by the door (T2 the cushion, T7 the tea): the zone's builder may have something ready for it (meta "receive": a Callable
## that is told how he came)
func receive(how: String) -> void:
	if has_meta("receive"):
		(get_meta("receive") as Callable).call(how)
