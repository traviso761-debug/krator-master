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
