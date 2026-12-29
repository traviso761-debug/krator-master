extends "res://sanctum/sn_zone.gd"
## A ZONE OF LONGSONG: the Sanctum's (its lamps, bakes, probes, doors, movers and uses) with this house's plan, and three things that house has not:
##   z.sun(name, at, r, e, {az})    THE SUN BY THESE WINDOWS. It is the valley's (krator/sky_model.gd), so it moves, and goes out at ten to ten when the giant
##                                  stands before it, for two hours; the beams drawn from it (`shafts`) go with it
##   z.lit(lamp, "day"|"night")     a lamp that keeps the hours: "day" is the sky's own light, "night" what is lit when that goes, whatever the clock says
##   z.snare(at, r, act, {...})     whoever sets foot there
## In a builder these are called on an untyped `z`.

const LsPlan := preload("res://longsong/ls_plan.gd")
const Words := preload("res://longsong/ls_words.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Valley := preload("res://longsong/ls_valley.gd")
const FAR := 150.0                     # how far off a sun stands (metres): its light is as good as parallel

var hours: Array = []                  # [Light3D, energy, when, least]
var suns: Array = []                   # {l, twin, at, e, az, k, moved, was}
var beams: Array = []                  # [the drawn beam, its colour at the lamp's full strength, its lamp, that strength, its frame, how grey]
var snares: Array = []                 # {at, r, act, when, armed, again, in, out}


func setup(p_id: String, xform: Transform3D, p_mats: Object, p_host: Node, p_bit: int) -> void:
	super.setup(p_id, xform, p_mats, p_host, p_bit)
	spec = (LsPlan.ZONES.get(id, {}) as Dictionary).duplicate() if LsPlan.ZONES.has(id) else Valley.spec(id)
	pticks.append(_tick_snares)


func finish(static_root: Node3D) -> void:
	var lines: Dictionary = Words.table(id, "LINES", {})      # (a builder's table: what is outlined for a use or a note that no box can find, by the names of what stands in its zone)
	if not lines.is_empty():
		set_meta("lines", lines.merged(get_meta("lines", {}), true))
	super.finish(static_root)
	at_hour(host.get("day_now"), 8.4)
	at_sun(host.get("sun_dir"), host.get("sun_k"), host.get("sun_col"), true)


# ------------------------------------------------------------------ the sun
## at: the middle of the windows it comes in by; r: how wide they are across its way (half); e: how strong it is, high and clear; o: az [from, to]: the azimuths (degrees
## from north, eastward) between which it looks in at them; reach: how far behind them its light is wanted; bounce: how much of it the walls throw back (1)
func sun(nm: String, at: Vector3, r: float, e: float, o := {}) -> SpotLight3D:
	var dir: Vector3 = host.get("sun_dir")
	var reach := float(o.get("reach", 70.0))
	var ang := rad_to_deg(atan2(r, FAR))
	var l := spot(at + dir * FAR, at, Color.WHITE, e, FAR + reach, ang, {"att": 0.0, "edge": o.get("edge", 0.35), "shadow": true, "nogi": true, "fog": 0.0, "soft": o.get("soft", 0.2),
		"spec": o.get("spec", 0.5), "bias": o.get("bias", 0.05), "nbias": o.get("nbias", 1.4), "name": nm})
	var t := spot(at + dir * FAR, at, Color.WHITE, 0.001, FAR + reach, ang, {"att": 0.0, "edge": o.get("edge", 0.35), "shadow": true, "fog": 0.0, "spec": 0.0, "name": nm + "Twin"})
	t.shadow_caster_mask = 0      # (it draws nothing: the bake asks its voxels what stands in the way)
	suns.append({"l": l, "twin": t, "at": at, "e": e, "az": o.get("az", Vector2(-200, 400)), "b": float(o.get("bounce", 1.0)), "k": -1.0, "was": Vector3.ZERO, "t": 0.0})
	return l


func _look(l: Light3D, at: Vector3, dir: Vector3) -> void:
	l.transform = Transform3D(Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT), at + dir * FAR)


## (several times a second, while the zone is seen: the host asks the sky)
func at_sun(dir: Vector3, k: float, col: Color, now := false) -> void:
	var az := rad_to_deg(atan2(dir.x, -dir.z))
	for s: Dictionary in suns:
		var w: Vector2 = s["az"]
		var a := az
		while a < w.x - 180.0:
			a += 360.0
		var kk := k * smoothstep(w.x - 5.0, w.x + 5.0, a) * (1.0 - smoothstep(w.y - 5.0, w.y + 5.0, a))
		var l: SpotLight3D = s["l"]
		var t: SpotLight3D = s["twin"]
		l.visible = kk > 0.003
		if l.visible:
			_look(l, s["at"], dir)
			l.light_energy = float(s["e"]) * kk
			l.light_color = col
		s["t"] = float(s["t"]) - 0.25
		# (a lamp the bounce knows of has the whole grid lit anew when anything about it changes: so its twin goes in steps)
		if now or float(s["t"]) <= 0.0 or absf(kk - float(s["k"])) > 0.06 or (s["was"] as Vector3).angle_to(dir) > 0.012:
			s["t"] = 4.0
			s["k"] = kk
			s["was"] = dir
			t.visible = kk > 0.003
			if t.visible:
				_look(t, s["at"], dir)
				t.light_color = col
				t.light_indirect_energy = 1000.0 * float(s["e"]) * kk * float(s["b"])
	_tick_beams()


func shafts(nm: String, fr: Transform3D, wins: Array, lamp: Light3D, lo: Vector3, hi: Vector3, o := {}) -> MeshInstance3D:
	var mi := super.shafts(nm, fr, wins, lamp, lo, hi, o)
	if mi != null:
		var m := mi.material_override as ShaderMaterial
		m.shader = load("res://longsong/shaders/ls_beam.gdshader")
		m.set_shader_parameter("net", o.get("net", 1.0))
	return _beam(mi, lamp, fr, o.get("grey", 0.3))


func fall(nm: String, c: Vector3, foot: Vector2, head: Vector2, lamp: Light3D, o := {}) -> MeshInstance3D:
	return _beam(super.fall(nm, c, foot, head, lamp, o), lamp, Transform3D(), -1.0)


func _beam(mi: MeshInstance3D, lamp: Light3D, fr: Transform3D, grey: float) -> MeshInstance3D:
	if mi != null:
		var full := lamp.light_energy
		for s: Dictionary in suns:
			if s["l"] == lamp:
				full = s["e"]
		beams.append([mi, (mi.material_override as ShaderMaterial).get_shader_parameter("col"), lamp, maxf(full, 0.0001), fr, grey])
	return mi


func _tick_beams() -> void:
	for q: Array in beams:      # (what is drawn of a lamp in the air goes where the lamp goes, and out with it)
		if not is_instance_valid(q[0]) or not is_instance_valid(q[2]):
			continue
		var l: Light3D = q[2]
		var e := l.light_energy / float(q[3]) if l.visible else 0.0
		var mi: MeshInstance3D = q[0]
		mi.visible = e > 0.004
		if not mi.visible:
			continue
		var m := mi.material_override as ShaderMaterial
		if float(q[5]) >= 0.0:
			var c := l.light_color.srgb_to_linear()
			var g := c.get_luminance()
			c = c.lerp(Color(g, g, g), float(q[5]))
			m.set_shader_parameter("sun", (q[4] as Transform3D).affine_inverse() * l.position)
			m.set_shader_parameter("col", Vector3(c.r, c.g, c.b) * l.light_energy)
		else:
			m.set_shader_parameter("col", (q[1] as Vector3) * e)


# ------------------------------------------------------------------ the hours
func lit(l: Light3D, when: String, least := 0.0) -> Light3D:
	hours.append([l, l.light_energy, when, least, -1.0])
	return l


## a lamp that is what comes down the shaft: it goes out for a breath at every bell (longsong.gd, the wink)
func star(l: Light3D, least := 0.0) -> Light3D:
	l.set_meta("star", least)
	return lit(l, "day", least)


func wink(k: float) -> void:
	for q: Array in hours:
		if is_instance_valid(q[0]) and (q[0] as Light3D).has_meta("star"):
			(q[0] as Light3D).light_energy = float(q[1]) * maxf(float(q[4]), 0.0) * k
	_tick_beams()


## day: how much light the sky has (0 at night, and very little in the Dark); h: the clock
func at_hour(day: float, h: float) -> void:
	for q: Array in hours:
		var l: Light3D = q[0]
		if not is_instance_valid(l):
			continue
		var k := day
		match str(q[2]):
			"night": k = 1.0 - smoothstep(0.15, 0.75, day)
			"dusk": k = 1.0 - smoothstep(0.55, 1.0, day)
			"office": k = (1.0 - smoothstep(0.15, 0.75, day)) * maxf(smoothstep(4.3, 4.7, h) - smoothstep(6.9, 7.3, h), smoothstep(16.3, 16.8, h) - smoothstep(20.2, 20.6, h))      # (for the Opening and the Closing)
			"sleep": k = (1.0 - smoothstep(0.15, 0.75, day)) * (1.0 if h < 20.0 or h >= 23.9 else 0.0)
		k = lerpf(float(q[3]), 1.0, k)
		if absf(k - float(q[4])) < 0.012 and k > 0.004 and k < 0.995:
			continue      # (a lamp that bounces lights the whole grid anew: not for a hundredth)
		q[4] = k
		l.light_energy = float(q[1]) * k
		l.visible = k > 0.004
	_tick_beams()


## as the Sanctum's, and `when`: a use that is there only while this is so. (act takes the interaction's Dictionary and says whether it did anything; one that
## takes nothing and says nothing will do)
func use(p: Vector3, prompt: String, act: Callable, o := {}) -> Dictionary:
	if act.get_argument_count() == 0:
		var bare := act
		act = func(_c: Dictionary) -> bool:
			bare.call()
			return true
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
			is_in = Vector2(d.x, d.z).length() < float(q["r"]) and absf(d.y) < 1.4
		if is_in and not bool(q["in"]) and bool(q["armed"]) and (not (q["when"] as Callable).is_valid() or bool((q["when"] as Callable).call())):
			q["armed"] = bool(q["again"])
			(q["act"] as Callable).call()
		elif not is_in and bool(q["in"]) and (q["out"] as Callable).is_valid():
			(q["out"] as Callable).call()
		q["in"] = is_in


## (the Sanctum's stores and hangings are its own plan's: this house draws its stores where its rooms are drawn)
func stores() -> void:
	if ResourceLoader.exists("res://longsong/ls_stores.gd"):
		(load("res://longsong/ls_stores.gd") as Script).call("draw", self)


func portieres(_kit: Kit, _o: Dictionary) -> void:
	pass


## somebody arrives here who did not come by the door (the lift, a sleep): the builder may have something ready for it (meta "receive")
func receive(how: String) -> void:
	if has_meta("receive"):
		(get_meta("receive") as Callable).call(how)


## WHAT HANGS CLOSE OVER A LAMP STAYS OUT OF THE BAKE (BUILDING.md section 9): the parts whose names begin with one of these. Called before they are put up. dull: only that half of a
## part which throws a shadow (an umbrella's wood, and not its paper)
func thin(parts: Array, dull := []) -> void:
	child_entered_tree.connect(func(n: Node) -> void:
		if n is MultiMeshInstance3D and (parts.any(func(q: String) -> bool: return String(n.name).begins_with("P_" + q)) or dull.any(func(q: String) -> bool: return String(n.name).begins_with("P_" + q) and not String(n.name).contains("_lit"))):
			(n as MultiMeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED)


## THE NIGHT'S STEPS. The light a `bounce` hands round is kept in eight bits; its range is how bright the last step is, 2.0 as the house has it. By night a whole ceiling lies in the
## first two or three of them, and white lime has dark red stains. So the range goes down with the light. dim: where in the zone (from x, from z, how wide, how deep) it is night all day
func fine(night: float, by_day := 2.0, dim := Rect2()) -> void:
	var st := {"r": -1.0}
	tick(func(_dt: float) -> void:
		var d := float(host.get("day_now"))
		if dim.has_area():
			var e: Vector3 = global_transform.affine_inverse() * (host.call("eye_feet") as Vector3)
			if dim.has_point(Vector2(e.x, e.z)):
				d = 0.0
		var r := night if d < 0.06 else (lerpf(night, by_day, 0.35) if d < 0.35 else by_day)
		var v := gi as VoxelGI
		if r != float(st["r"]) and v != null and v.data != null:
			st["r"] = r
			v.data.dynamic_range = r)
