extends "res://sanctum/sn_zone.gd"
## ONE ZONE OF STRONGBOW ARCOLOGY: extends sanctum/sn_zone.gd with Strongbow's plan,
## hour-reactive lamps (morning 9-mirror beam in Hall of the Device, afternoon west front sun,
## night flame lanterns), neighbour light spillover (`lights_too`), and floor snares.

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const Words := preload("res://strongbow/inside/sbi_words.gd")

var hours: Array = []          # [Light3D, base_energy, when, floor_k]
var beams: Array = []          # [MeshInstance3D, base_col, Light3D, base_energy]
var snares: Array = []         # [{at, r, act, when, armed, again, in, out}]


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super.setup(p_id, xform, p_mats, p_host, p_bit)
	spec = (SbiPlan.ZONES.get(id, {}) as Dictionary).duplicate()
	pticks.append(_tick_snares)


func finish(static_root: Node3D) -> void:
	var lines: Dictionary = Words.table(id, "LINES", {})
	if not lines.is_empty():
		set_meta("lines", lines.merged(get_meta("lines", {}), true))
	super.finish(static_root)
	var h: float = float(host.get("sim_hour")) if host != null and host.get("sim_hour") != null else SbiPlan.HOUR
	var dk: float = float(host.call("day_k", h)) if host != null and host.has_method("day_k") else 0.7
	at_hour(dk, h)


func lights_too(l: Light3D, others: Array) -> Light3D:
	if host == null:
		return l
	var own: Dictionary = host.get("its_layer")
	var ord: Array = host.get("its_order")
	for o: String in others:
		var idx := ord.find(o)
		if idx < 0:
			continue
		var b := 1 << int(own.get(o, 1 + idx))
		l.light_cull_mask |= b
		if l.shadow_enabled:
			l.shadow_caster_mask |= b
	return l


## Register a lamp that responds to Strongbow's clock:
##   "day"      - full daylight
##   "night"    - full dusk/night (flame lamps that burn brighter after dark)
##   "mirror"   - morning 9-mirror sunbeam (7:00 .. 12:30, strongest 8:30..11:00)
##   "west"     - afternoon west sun (12:30 .. 18:15)
##   "always"   - steady (Last Lamp, underground lanterns)
func lit(l: Light3D, when: String, least := 0.0) -> Light3D:
	hours.append([l, l.light_energy, when, least])
	return l


func at_hour(day: float, h: float) -> void:
	var mirror_k := smoothstep(6.8, 8.2, h) * (1.0 - smoothstep(11.4, 12.6, h))
	var west_k := smoothstep(12.2, 13.8, h) * (1.0 - smoothstep(17.6, 19.0, h))
	for q: Array in hours:
		var l: Light3D = q[0]
		if not is_instance_valid(l):
			continue
		var k := day
		match str(q[2]):
			"night": k = 1.0 - day
			"mirror": k = mirror_k
			"west": k = west_k
			"always": k = 1.0
		k = lerpf(float(q[3]), 1.0, k)
		var e := float(q[1]) * k
		if absf(e - l.light_energy) > 0.005 * maxf(float(q[1]), 0.01) or k == 0.0 or k == 1.0:
			l.light_energy = e
		l.visible = k > 0.004
	for q: Array in beams:
		if is_instance_valid(q[0]) and is_instance_valid(q[2]):
			var l2: Light3D = q[2]
			var e := l2.light_energy / maxf(float(q[3]), 0.0001) if l2.visible else 0.0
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


func use(p: Vector3, prompt: String, act: Callable, o := {}) -> Dictionary:
	if o.has("when"):
		var w: Callable = o["when"]
		var u: Callable = o.get("until", Callable())
		o = o.duplicate()
		o["until"] = func() -> bool: return not bool(w.call()) or (u.is_valid() and bool(u.call()))
	return super.use(p, prompt, act, o)


func snare(at: Vector3, r: Variant, act: Callable, o := {}) -> void:
	snares.append({"at": at, "r": r, "act": act, "when": o.get("when", Callable()), "again": o.get("again", false), "armed": true, "in": false, "out": o.get("out", Callable())})


func _tick_snares(_dt: float) -> void:
	if snares.is_empty() or host == null or not bool(host.get("walk_mode")):
		return
	var hn: Variant = host.get("haul_now")
	if hn is Dictionary and not (hn as Dictionary).is_empty():
		return
	var w: Node3D = host.get("walker")
	if w == null:
		return
	var p := global_transform.affine_inverse() * w.global_position
	for q: Dictionary in snares:
		var d := p - (q["at"] as Vector3)
		var is_in: bool
		if q["r"] is Vector3:
			var h: Vector3 = q["r"]
			is_in = absf(d.x) < h.x and absf(d.y) < h.y and absf(d.z) < h.z
		else:
			is_in = Vector2(d.x, d.z).length() < float(q["r"]) and absf(d.y) < 1.3
		if is_in and not bool(q["in"]) and bool(q["armed"]) and (not (q["when"] as Callable).is_valid() or bool((q["when"] as Callable).call())):
			q["armed"] = bool(q["again"])
			(q["act"] as Callable).call()
		elif not is_in and bool(q["in"]) and (q["out"] as Callable).is_valid():
			(q["out"] as Callable).call()
		q["in"] = is_in


func stores() -> void:
	pass


func portieres(_kit: Kit, _o: Dictionary) -> void:
	pass
