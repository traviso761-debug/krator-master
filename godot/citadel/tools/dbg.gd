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
