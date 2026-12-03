extends SceneTree
## A probe: which nodes in Skywatch run code every frame (_process / _physics_process on), counted by script, and what a
## frame of each kind costs when its _process is called by hand over a sample. Prints; asserts nothing.
##   godot --headless --path godot --script res://tests/skywatch_process_probe.gd
var sw: Node3D = null
var f := 0


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _walk(n: Node, out: Dictionary) -> void:
	var on_p := n.is_processing() and n.has_method("_process")
	var on_ph := n.is_physics_processing() and n.has_method("_physics_process")
	if on_p or on_ph:
		var scr: Script = n.get_script()
		var key := (scr.resource_path if scr != null else n.get_class()) + (" [process]" if on_p else "") + (" [physics]" if on_ph else "")
		if not out.has(key):
			out[key] = []
		(out[key] as Array).append(n)
	for c in n.get_children():
		_walk(c, out)


func _count(n: Node, out: Dictionary) -> void:
	var key := ""
	if n is AnimationMixer:
		var am := n as AnimationMixer
		var playing := (n as AnimationPlayer).is_playing() if n is AnimationPlayer else true
		key = "%s active %s mode %s playing %s visible-parent %s" % [n.get_class(), str(am.active), ["physics", "idle", "manual"][am.callback_mode_process], str(playing),
			str((n.get_parent() as Node3D).is_visible_in_tree() if n.get_parent() is Node3D else true)]
	elif n is Skeleton3D:
		key = "Skeleton3D modifiers %d visible %s" % [(n as Skeleton3D).get_child_count(), str((n as Node3D).is_visible_in_tree())]
		for ch in n.get_children():
			var sc: Script = ch.get_script()
			var k2 := "  under a skeleton: %s %s active %s" % [ch.get_class(), (sc.resource_path if sc != null else ""), str(ch.get("active"))]
			out[k2] = int(out.get(k2, 0)) + 1
	elif n is GPUParticles3D or n is CPUParticles3D:
		key = n.get_class() + " emitting " + str(n.get("emitting"))
	elif n is SoftBody3D:
		key = "SoftBody3D"
	elif n is OmniLight3D or n is SpotLight3D:
		key = n.get_class() + " visible " + str((n as Node3D).is_visible_in_tree()) + " shadow " + str((n as Light3D).shadow_enabled)
	if key != "":
		out[key] = int(out.get(key, 0)) + 1
	for c in n.get_children():
		_count(c, out)


func _skels(n: Node, out: Array) -> void:
	if n is Skeleton3D and (n as Node3D).is_visible_in_tree():
		out.append(n)
	for c in n.get_children():
		_skels(c, out)


func _process(_dt: float) -> bool:
	f += 1
	if f != 30:
		return false
	var groups := {}
	_walk(root, groups)
	var rows: Array = []
	for key: String in groups:
		var arr: Array = groups[key]
		var us := 0.0
		if key.contains("[process]") and not key.contains("skywatch.gd") and not key.contains("sw_sim_layer"):
			var t0 := Time.get_ticks_usec()
			for n: Node in arr:
				n.call("_process", 1.0 / 60.0)
			us = float(Time.get_ticks_usec() - t0)
		rows.append([us, key, arr.size()])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	for r: Array in rows:
		print("PROC %8.2f ms  x%-5d %s" % [float(r[0]) / 1000.0, int(r[2]), str(r[1])])
	# the engine's own per-frame work: animation players and mixers that run themselves, skeletons, particles, cloth
	var kinds := {}
	_count(root, kinds)
	for k: String in kinds:
		print("NODES %-90s %d" % [k, int(kinds[k])])
	# a skeleton's modifiers run when its pose is next drawn: time a forced update of every visible one
	var sks: Array = []
	_skels(root, sks)
	var t1 := Time.get_ticks_usec()
	for sk: Skeleton3D in sks:
		sk.force_update_all_bone_transforms()
	print("SKEL forced update of %d visible skeletons: %.1f ms" % [sks.size(), float(Time.get_ticks_usec() - t1) / 1000.0])
	quit(0)
	return true
