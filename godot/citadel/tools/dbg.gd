extends RefCounted
## questions for a batch's "eval" (godot/citadel.gd): "dbg.casters(self, 524304, 20.0)"


## what may cast a shadow on a layer of `mask`, and how big it is, outside the zones and within them
func casters(host: Node, mask := 0xFFFFF, least := 30.0) -> String:
	var out := "\n"
	for n: Node in host.get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or g.layers & mask == 0 or not g.is_visible_in_tree():
			continue
		var b := g.global_transform * g.get_aabb()
		if b.get_longest_axis_size() >= least:
			out += "    %s  layers %x  %s\n" % [str(host.get_path_to(g)), g.layers, str(b)]
	return out


## every mesh of a zone stops casting (on: casts again)
func casting(z: Node, on: bool) -> int:
	var c := 0
	for n: Node in z.find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c += 1
	return c


## a far lamp moved along its own line
func pull(l: SpotLight3D, from: float, to: float, ang := 0.0) -> Vector3:
	l.position -= l.transform.basis.z * (from - to)
	if ang > 0.0:
		l.spot_angle = ang
	return l.position


## what a zone draws outside a box of its own axes: a piece put in the wrong frame
func strays(z: Node3D, lo: Vector3, hi: Vector3) -> String:
	var out := "\n"
	var box := AABB(lo, hi - lo)
	for n: Node in z.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		var t := z.global_transform.affine_inverse() * g.global_transform
		if g is MultiMeshInstance3D:
			var mm := (g as MultiMeshInstance3D).multimesh
			for i in mm.instance_count:
				var b := t * mm.get_instance_transform(i) * mm.mesh.get_aabb()
				if not box.encloses(b):
					out += "    %s #%d %s\n" % [g.name, i, str(b)]
		elif not box.encloses(t * g.get_aabb()):
			out += "    %s layers %x cast %d %s\n" % [g.name, g.layers, g.cast_shadow, str(t * g.get_aabb())]
	return out


## only the i-th mesh of the zone casts; its name (i = -1: none)
func alone(z: Node, i: int) -> String:
	casting(z, false)
	var l := z.find_children("*", "GeometryInstance3D", true, false)
	if i < 0 or i >= l.size():
		return "-"
	(l[i] as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return str(l[i].name)


## one mesh of a zone, found by its name: whether it casts
func cast(z: Node, nm: String, how: int) -> String:
	var out := ""
	for n: Node in z.find_children(nm, "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		out += "%s layers %x cast %d -> %d; " % [g.name, g.layers, g.cast_shadow, how]
		g.cast_shadow = how as GeometryInstance3D.ShadowCastingSetting
	return out


## every lamp that shines near a point (the scene's axes), brightest first: name, colour, energy, range; and the air
func lamps(host: Node, p: Vector3, reach := 40.0) -> String:
	var rows: Array = []
	for n: Node in host.get_tree().root.find_children("*", "Light3D", true, false):
		var l := n as Light3D
		if not l.is_visible_in_tree() or l.light_energy < 0.001:
			continue
		var d := 0.0 if l is DirectionalLight3D else l.global_position.distance_to(p)
		if d > reach:
			continue
		var c := l.light_color
		rows.append([l.light_energy, "    %7.3f at %5.1f m  (%.2f %.2f %.2f)  %s %s  mask %x" % [l.light_energy, d, c.r, c.g, c.b, l.get_class(), str(host.get_path_to(l)) if host.is_ancestor_of(l) else str(l.name), l.light_cull_mask]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var e: Environment = host.get_viewport().get_camera_3d().environment
	if e == null:
		e = host.get_viewport().get_camera_3d().get_world_3d().environment
	var out := "\n    air: ambient %s x %.3f source %d sky share %.2f  exposure %.2f  fog %s\n" % [str(e.ambient_light_color), e.ambient_light_energy, e.ambient_light_source, e.ambient_light_sky_contribution, e.tonemap_exposure, str(e.volumetric_fog_density)]
	for q: Array in rows.slice(0, 40):
		out += str(q[1]) + "\n"
	return out


## which lamps light a spot of a surface that looks along n, the strongest first: roughly, and as if nothing stood between
func lit(host: Node, p: Vector3, n: Vector3, most := 9) -> String:
	var rows: Array = []
	for q: Node in host.get_tree().root.find_children("*", "Light3D", true, false):
		var l := q as Light3D
		if not l.is_visible_in_tree() or l.light_energy < 0.0005 or l is DirectionalLight3D:
			continue
		var r := 0.0
		var att := 1.0
		var from: Array = [l.global_position]
		var way := -l.global_transform.basis.z
		var share := 1.0
		if l is OmniLight3D:
			r = (l as OmniLight3D).omni_range
			att = (l as OmniLight3D).omni_attenuation
		elif l is SpotLight3D:
			r = (l as SpotLight3D).spot_range
			att = (l as SpotLight3D).spot_attenuation
			if way.angle_to(p - l.global_position) > deg_to_rad((l as SpotLight3D).spot_angle):
				continue
		else:
			var s: Vector2 = l.get("area_size")
			r = float(l.get("area_range"))
			att = float(l.get("area_attenuation"))
			from = []
			for i in 6:
				for j in 6:
					from.append(l.global_transform * Vector3(((i + 0.5) / 6.0 - 0.5) * s.x, ((j + 0.5) / 6.0 - 0.5) * s.y, 0.0))
			share = s.x * s.y / 36.0 / PI
		var sum := 0.0
		for a: Vector3 in from:
			var d := a.distance_to(p)
			if d >= r:
				continue
			var to := (a - p) / maxf(d, 0.01)
			var c := maxf(0.0, to.dot(n))
			if from.size() > 1:
				c *= maxf(0.0, -to.dot(way)) / maxf(d * d, 0.04) * share
			else:
				c *= pow(maxf(d, 0.05), -att)
			sum += c * pow(1.0 - pow(d / r, 4.0), 2.0) * l.light_energy
		if sum > 0.0003:
			rows.append([sum, "    %7.4f  %s  (%.2f %.2f %.2f) x %.3f%s" % [sum, str(host.get_path_to(l)) if host.is_ancestor_of(l) else str(l.name), l.light_color.r, l.light_color.g, l.light_color.b, l.light_energy, "  shadows" if l.shadow_enabled else ""]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var out := "\n  at %s:\n" % str(p)
	for q: Array in rows.slice(0, most):
		out += str(q[1]) + "\n"
	return out


## all lamps of one class in a zone go out until the next picture (light: "" every class); `but`: a part of the name of those that stay
func mute(host: Node, zone: String, cls := "", but := "-") -> int:
	var n := 0
	for q: Node in (host.get("zones")[zone] as Node).find_children("*", "Light3D", true, false):
		if (cls == "" or q.is_class(cls)) and not str(q.name).contains(but):
			(q as Light3D).light_energy = 0.0
			n += 1
	return n


## the residents' cloth with less of its weave, its creases, its nap (1 = as it is)
func cloth(host: Node, weave := 1.0, creases := 1.0, nap := 1.0) -> String:
	var F: GDScript = load("res://citadel/cd_folk.gd")
	for b: String in ["m", "f", "s"]:
		var m: ShaderMaterial = host.get("folk").call("material", b)
		var s := PackedVector4Array()
		var r := PackedVector4Array()
		for q: Array in (F.get("J") as Dictionary)["cloths"]:
			s.append(Vector4(q[1], q[2], q[3], q[4] * nap))
			r.append(Vector4(q[5] * weave, q[6], q[7] * creases, 0))
		s.resize(32)
		r.resize(32)
		m.set_shader_parameter("stuff", s)
		m.set_shader_parameter("stuff2", r)
	return "weave %.2f creases %.2f nap %.2f" % [weave, creases, nap]


## what stands in the free air of a zone, between lo and hi in its axes: stuffs with triangles longer than `most` whose middle lies in there (a sheet torn out of a wall)
func across(z: Node3D, lo: Vector3, hi: Vector3, most := 1.0) -> String:
	var out := []
	var box := AABB(lo, hi - lo)
	for n in z.find_children("*", "MeshInstance3D", true, false):
		var m := (n as MeshInstance3D).mesh as ArrayMesh
		if m == null:
			continue
		var xf: Transform3D = z.global_transform.affine_inverse() * (n as MeshInstance3D).global_transform
		for s in m.get_surface_count():
			var a := m.surface_get_arrays(s)
			var v: PackedVector3Array = xf * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			if a[Mesh.ARRAY_INDEX] == null:
				continue
			var i: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			var bad := 0
			var eg := ""
			for j in range(0, i.size(), 3):
				var p := v[i[j]]
				var q := v[i[j + 1]]
				var r := v[i[j + 2]]
				if box.has_point((p + q + r) / 3.0) and maxf(p.distance_to(q), maxf(q.distance_to(r), r.distance_to(p))) > most:
					bad += 1
					if eg == "":
						eg = "%s %s %s" % [p.snappedf(0.01), q.snappedf(0.01), r.snappedf(0.01)]
			if bad > 0:
				var mt := m.surface_get_material(s)
				out.append("%s %s: %d of %d (%d points) %s" % [n.name, mt.resource_name if mt != null else "-", bad, i.size() / 3, v.size(), eg])
	return "; ".join(PackedStringArray(out))


## the Valide's table: is it on, how bright is what its eye sees (the least, the mean, the most), and the picture itself into a file
func table(z: Node, to := "") -> String:
	var t: Node = z.find_child("Obscura", true, false)
	if t == null:
		return "no table"
	var vp: SubViewport = t.get("vp")
	var mat: ShaderMaterial = t.get("mat")
	var im := vp.get_texture().get_image()
	if im == null or im.is_empty():
		return "no picture; on %s mode %d" % [mat.get_shader_parameter("on"), vp.render_target_update_mode]
	var lo := 1e9
	var hi := 0.0
	var sum := 0.0
	var n := 0
	for y in range(0, im.get_height(), 16):
		for x in range(0, im.get_width(), 16):
			var c := im.get_pixel(x, y).get_luminance()
			lo = minf(lo, c)
			hi = maxf(hi, c)
			sum += c
			n += 1
	if to != "":
		var out := Image.create(im.get_width(), im.get_height(), false, Image.FORMAT_RGB8)
		for y in im.get_height():
			for x in im.get_width():
				var c := im.get_pixel(x, y)
				out.set_pixel(x, y, Color(c.r / (1.0 + c.r), c.g / (1.0 + c.g), c.b / (1.0 + c.b)).linear_to_srgb())
		out.save_png(to)
	return "on %s bright %s; luminance %.3f .. %.3f, mean %.3f; current %s; mask %x; eye %s" % [mat.get_shader_parameter("on"), mat.get_shader_parameter("bright"), lo, hi, sum / n, t.get("eye").current, t.get("eye").cull_mask, t.get("seat")]


## the light boxes there are: is each shown, was it told first, how many lit things does it count as its own, where it stands (the plan's metres)
func boxes(host: Node) -> String:
	var out := ""
	var zs: Dictionary = host.get("zones")
	for id: String in zs:
		for v: VoxelGI in (zs[id] as Node3D).get_meta("gis", []):
			var c: Vector3 = host.call("here", v.global_position)
			out += "\n    %s %s: %s first %s, %d things, at %.1f %.1f %.1f, %.1f x %.1f x %.1f, energy %.2f" % [id, v.name, "shown" if v.is_visible_in_tree() else "-", v.get_meta("first", false),
				(v.get_meta("lights", []) as Array).size(), c.x, c.y, c.z, v.size.x, v.size.y, v.size.z, v.data.energy if v.data != null else -1.0]
	return out


## every box told anew: each lit thing finds its own first
func again(host: Node) -> String:
	var zs: Dictionary = host.get("zones")
	for id: String in zs:
		for v: VoxelGI in (zs[id] as Node3D).get_meta("gis", []):
			v.set_meta("first", false)
	host.call("_own_light_first")
	return "told anew"


## every burning lamp told its strength anew, a thousandth more: the boxes throw their light again
func relight(host: Node) -> String:
	var n := 0
	var zs: Dictionary = host.get("zones")
	for id: String in zs:
		if (zs[id] as Node3D).visible:
			for l: Light3D in (zs[id] as Node3D).get("lamps"):
				l.light_energy *= 1.001
				n += 1
	return "%d lamps" % n


## the boxes put out and on again (and, if not `alone_`, the pairing told anew)
func blink(host: Node, alone_ := false) -> String:
	var n := 0
	var zs: Dictionary = host.get("zones")
	for id: String in zs:
		for v: VoxelGI in (zs[id] as Node3D).get_meta("gis", []):
			if v.is_visible_in_tree():
				v.visible = false
				v.visible = true
				n += 1
	return "%d boxes%s" % [n, "" if alone_ else ", " + again(host)]


## a part of what makes a picture put out, to find whose fault a pixel is: probes omni spot sun ssr ssao fog glow dust folk mirror, or "@Name": every node of the zones with
## that in its name. (Several with spaces between them. Nothing puts them on again but a new start)
func hush(host: Node, what: String) -> String:
	var n := 0
	var env: Environment = host.get("env")
	for w: String in what.split(" ", false):
		match w:
			"ssr":
				env.ssr_enabled = false
			"ssao":
				env.ssao_enabled = false
			"fog":
				env.volumetric_fog_enabled = false
			"glow":
				env.glow_enabled = false
			"folk":
				(host.get("folk") as Node3D).visible = false
			_:
				var cls: String = {"probes": "ReflectionProbe", "omni": "OmniLight3D", "spot": "SpotLight3D", "sun": "DirectionalLight3D", "dust": "GPUParticles3D", "gi": "VoxelGI", "mist": "FogVolume"}.get(w, "Node3D")
				for q: Node in host.get_tree().root.find_children("*", cls, true, false):
					if not w.begins_with("@") or str(q.name).contains(w.substr(1)):
						(q as Node3D).visible = false
						n += 1
	return "%s: %d put out" % [what, n]


## all that a zone draws but the i-th part of n: two runs of a dozen pictures find whose a wrong pixel is
func slice(host: Node, zone: String, i: int, n: int) -> String:
	var l: Array = ((host.get("zones") as Dictionary)[zone] as Node3D).find_children("*", "GeometryInstance3D", true, false)
	var names := ""
	for j in l.size():
		var g: GeometryInstance3D = l[j]
		if not g.has_meta("shown"):
			g.set_meta("shown", g.visible)
		var off := j >= l.size() * i / n and j < l.size() * (i + 1) / n
		g.visible = bool(g.get_meta("shown")) and not off
		if off:
			names += " " + str(g.name)
	return "%d of %d without%s" % [i, n, names.left(400)]


## which reflections are still owed, nearest first
func owed(host: Node, most := 8) -> String:
	var at: Vector3 = host.call("there", host.call("eye_at"))
	var l: Array = []
	for p: ReflectionProbe in host.get("_line"):
		if (p.get_parent() as Node3D).is_visible_in_tree():
			l.append([((p.global_transform.affine_inverse() * at).abs() - p.size * 0.5).max(Vector3.ZERO).length(), str(p.get_parent().get("id")), host.call("here", p.global_position)])
	l.sort()
	return "%d owed: %s" % [l.size(), str(l.slice(0, most))]


## one part of a thing in plain grey (its surface `s`, or all but that one with -s-1): which stuff is it that breaks a picture?
func plain(host: Node, zone: String, nm: String, s: int) -> String:
	var g: Node = ((host.get("zones") as Dictionary)[zone] as Node3D).find_child(nm, true, false)
	if g == null:
		return "nobody of that name"
	var m: Mesh = (g as MultiMeshInstance3D).multimesh.mesh if g is MultiMeshInstance3D else (g as MeshInstance3D).mesh
	var out := ""
	for i in m.get_surface_count():
		if not m.has_meta("was%d" % i):
			m.set_meta("was%d" % i, m.surface_get_material(i))
		var grey := i == s or (s < 0 and i != -s - 1)
		var mt := StandardMaterial3D.new()
		mt.albedo_color = Color(0.5, 0.5, 0.5)
		m.surface_set_material(i, mt if grey else m.get_meta("was%d" % i))
		out += " %d %s%s" % [i, (m.get_meta("was%d" % i) as Material).resource_name, " grey" if grey else ""]
	return out
