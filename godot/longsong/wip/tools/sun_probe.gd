extends SceneTree
## what the suns of a zone do at --hour, and what stands in the way of a ray from the sun to a point (--zone=, --to=x,y,z in the zone's axes)
var host: Node
var n := 0
func _initialize() -> void:
	host = (load("res://longsong.tscn") as PackedScene).instantiate()
	root.add_child(host)
func _arg(k: String, d: String) -> String:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--%s=" % k):
			return q.trim_prefix("--%s=" % k)
	return d
func _process(_dt: float) -> bool:
	n += 1
	if n < 30:
		return false
	var z: Node3D = (host.get("zones") as Dictionary)[_arg("zone", "asking")]
	print("SUN hour %s dir %s alt %s k %s col %s day %s hidden %s" % [host.get("sim_hour"), host.get("sun_dir"), host.get("sun_alt"), host.get("sun_k"), host.get("sun_col"), host.get("day_now"), host.get("hidden")])
	for s: Dictionary in (z.get("suns") as Array):
		var l: SpotLight3D = s["l"]
		print("SUN %s visible %s e %.3f pos %s ang %.2f range %.1f mask %x cast %x shadow %s" % [l.name, l.visible, l.light_energy, l.position, l.spot_angle, l.spot_range, l.light_cull_mask, l.shadow_caster_mask, l.shadow_enabled])
	var c := _arg("to", "0,0,4").split_floats(",")
	var to := z.transform * Vector3(c[0], c[1], c[2])
	var dir: Vector3 = host.get("sun_dir")
	var ray := PhysicsRayQueryParameters3D.create(to + dir * 60.0, to + dir * 0.05)
	var h := z.get_world_3d().direct_space_state.intersect_ray(ray)
	print("SUN ray to %s: %s" % [to, h.get("position", "free")])
	quit(0)
	return true
