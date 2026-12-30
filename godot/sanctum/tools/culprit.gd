extends SceneTree
## WHO MAKES THE MARK: stripes, hatching, a stain, a line of light, and nobody knows which lamp or which effect. One view, one or more small
## crops of it: the effects and the lamps are switched off one at a time (the lamps by halves, down to the one) and what fine pattern is
## left in each crop is measured. A step at which it falls by half names the culprit; a step that changes nothing clears one.
##
##   L="python3 tools/harness.py lock --lane arc --stall 8 --desc 'which lamp makes the mark' --"
##   $L godot --path godot --resolution 1280x720 --script res://sanctum/tools/culprit.gd -- --zones=<zone> --job=<job>.json
##
## job: {"zone": "lastlight", "eye": [x, y, z], "at": [x, y, z], "fov": 72, "crops": [[x0, y0, x1, y1]], "out": "<a folder that exists>",
##       "only": [...]}                    eye and at in the world's metres, crops in the picture's pixels
## only (all of them when left out): ssao, ssr, fog, gi, gi_full_size (tries half), roughness_limiter, all_lamps, lamps (by halves),
##       lamp:<part of a name>, noshadow:<part of a name>, probes, probes:<part of a name>, bare (no light at all), normals, msaa:<0 to 3>,
##       soft:<0 to 5> (the shadow filter's quality; ours is 4),
##       set:<name>:<property>=<value>     once the lamp is known: the same lamp with one thing about it altered (set:Ten:shadow_normal_bias=0.0)
## It prints one line a step and keeps each crop five times enlarged in <out>: look at them side by side, the number is only a pointer.
## A drawing (views with "cut": see sanctum.gd, _set_cut) can be looked at as well: give cut, c, size, deep, bright in place of eye and at.
## "first": [{eye, at, fov}, ...] looks at these places before, half a minute of frames each: some faults stand there only on a second visit.
## "whole": true keeps the whole picture of each step as well. (The fog needs some forty frames to forget what a lamp gave it: a step that
## changes only a lamp's light in the fog shows nothing here. Shoot two pictures for that)
var host: Node = null
var job := {}
var n := 0
var wait := 0
var steps: Array = []      # [name, apply Callable, undo Callable]
var cur: Array = []
var base := PackedFloat64Array()
var lamps: Array = []
var zone: Node3D = null
var env: Environment = null

func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--job="):
			job = JSON.parse_string(FileAccess.get_file_as_string(a.substr(6)))
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
	root.add_child(host)


func _go(v: Dictionary) -> void:
	host.set("walk_mode", false)
	if v.has("cut"):
		host.call("_on_batch_hook", v)
		return
	var e := Vector3(v["eye"][0], v["eye"][1], v["eye"][2])
	var a := Vector3(v["at"][0], v["at"][1], v["at"][2])
	var d := (a - e).normalized()
	host.set("yaw", atan2(-d.x, -d.z))
	host.set("pitch", asin(d.y))
	(host.get("cam") as Camera3D).global_position = e
	(host.get("cam") as Camera3D).fov = float(v.get("fov", 72.0))


# what is left of a crop when its own soft tones are taken away, in thousandths
func _fine(nm: String) -> PackedFloat64Array:
	var im := root.get_texture().get_image()
	im.convert(Image.FORMAT_RGB8)
	if nm != "" and job.get("whole", false):      # (the whole picture as well, for a change that is not a pattern but a mood)
		im.save_png(str(job["out"]) + "/%s_whole.png" % nm)
	var out := PackedFloat64Array()
	var i := 0
	for c: Array in (job["crops"] as Array):
		var q := im.get_region(Rect2i(int(c[0]), int(c[1]), int(c[2]) - int(c[0]), int(c[3]) - int(c[1])))
		if nm != "":
			var big := q.duplicate() as Image
			big.resize(q.get_width() * 5, q.get_height() * 5, Image.INTERPOLATE_NEAREST)
			big.save_png(str(job["out"]) + "/%s_%d.png" % [nm, i])
		var s := q.duplicate() as Image
		s.resize(maxi(2, q.get_width() / 14), maxi(2, q.get_height() / 14), Image.INTERPOLATE_LANCZOS)
		s.resize(q.get_width(), q.get_height(), Image.INTERPOLATE_CUBIC)
		var e := 0.0
		for y in q.get_height():
			for x in q.get_width():
				var dd := q.get_pixel(x, y).get_luminance() - s.get_pixel(x, y).get_luminance()
				e += dd * dd
		out.append(sqrt(e / (q.get_width() * q.get_height())) * 1000.0)
		i += 1
	return out


## the lamps of that very name, or, when there is none, those whose name holds it
func _named(part: String) -> Array:
	var exact := lamps.filter(func(l: Light3D) -> bool: return String(l.name) == part)
	return exact if not exact.is_empty() else lamps.filter(func(l: Light3D) -> bool: return String(l.name).contains(part))


func _set_lamps(a: Array, on: bool) -> void:
	for l: Light3D in a:
		l.visible = on


func _process(_d: float) -> bool:
	n += 1
	for c: Node in host.find_children("*", "CanvasLayer", true, false):
		(c as CanvasLayer).visible = false
	if n == 3 and not (job.get("first", []) as Array).is_empty():
		_go((job["first"] as Array).pop_front())
		n = -27
		return false
	if n == 3:
		_go(job)
	if n < 14:
		return false
	if n == 14:
		zone = (host.get("zones") as Dictionary)[job["zone"]]
		for l: Variant in (zone.get("lamps") as Array):
			var li: Light3D = l if l is Light3D else (l[0] if l is Array else null)
			if li != null and li.visible:
				lamps.append(li)
		env = (host.get("cam") as Camera3D).get_world_3d().environment
		base = _fine("base")
		print("CULPRIT %s: %d lamps lit; fine pattern %s" % [job["zone"], lamps.size(), base])
		var gi: VoxelGI = zone.get("gi")
		steps = [["ssao", func() -> void: env.ssao_enabled = false, func() -> void: env.ssao_enabled = true],
			["ssr", func() -> void: env.ssr_enabled = false, func() -> void: env.ssr_enabled = true],
			["fog", func() -> void: env.volumetric_fog_enabled = false, func() -> void: env.volumetric_fog_enabled = true],
			["all_lamps", _set_lamps.bind(lamps, false), _set_lamps.bind(lamps, true)],
			["gi_full_size", func() -> void: RenderingServer.gi_set_use_half_resolution(true), func() -> void: RenderingServer.gi_set_use_half_resolution(false)],
			["roughness_limiter", func() -> void: RenderingServer.screen_space_roughness_limiter_set_active(false, 0.25, 0.18), func() -> void: RenderingServer.screen_space_roughness_limiter_set_active(true, 1.0, 0.40)]]
		if gi != null:
			steps.append(["gi", func() -> void: gi.visible = false, func() -> void: gi.visible = true])
		if job.has("only"):      # (named steps; "lamps" for the halving)
			steps = steps.filter(func(q: Array) -> bool: return (job["only"] as Array).has(q[0]))
			if (job["only"] as Array).has("lamps"):
				_halve(lamps)
			for q: String in (job["only"] as Array):
				if q.begins_with("lamp:"):      # (one lamp by its name, or by a part of it)
					var some := _named(q.substr(5))
					steps.append([q.replace(":", "_"), _set_lamps.bind(some, false), _set_lamps.bind(some, true)])
				elif q.begins_with("set:"):
					var w := q.split(":")
					var pv := w[2].split("=")
					var some := _named(w[1])
					var was := some.map(func(l: Light3D) -> Variant: return l.get(pv[0]))
					steps.append([q.replace(":", "_"), func() -> void:
						for l: Light3D in some:
							l.set(pv[0], str_to_var(pv[1])), func() -> void:
						for j in some.size():
							(some[j] as Light3D).set(pv[0], was[j])])
				elif q.begins_with("msaa:"):
					var ms := root.msaa_3d
					steps.append([q.replace(":", "_"), func() -> void: root.msaa_3d = int(q.substr(5)) as Viewport.MSAA, func() -> void: root.msaa_3d = ms])
				elif q.begins_with("soft:"):      # (at how many points the edge of a shadow is asked for: 4, 4, 8, 12, 24, 32)
					steps.append([q.replace(":", "_"), func() -> void: RenderingServer.positional_soft_shadow_filter_set_quality(int(q.substr(5)) as RenderingServer.ShadowQuality),
						func() -> void: RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)])
				elif q.begins_with("noshadow:"):
					var some := _named(q.substr(9))
					steps.append([q.replace(":", "_"), func() -> void:
						for l: Light3D in some:
							l.shadow_enabled = false, func() -> void:
						for l: Light3D in some:
							l.shadow_enabled = true])
				elif q.begins_with("probes"):      # (all reflection probes, or those whose name holds what follows the colon)
					var some := zone.find_children("*", "ReflectionProbe", true, false).filter(func(l: Node) -> bool: return q == "probes" or String(l.name).contains(q.substr(7)))
					print("CULPRIT %d probes: %s" % [some.size(), ", ".join(some.map(func(l: Node) -> String: return "%s at %s" % [l.name, (l as Node3D).position.snapped(Vector3.ONE * 0.1)]))])
					steps.append([q.replace(":", "_"), func() -> void:
						for l: Node3D in some:
							l.visible = false, func() -> void:
						for l: Node3D in some:
							l.visible = true])
				elif q == "bare":
					steps.append(["bare", func() -> void: root.debug_draw = Viewport.DEBUG_DRAW_UNSHADED, func() -> void: root.debug_draw = Viewport.DEBUG_DRAW_DISABLED])
				elif q == "normals":
					steps.append(["normals", func() -> void: root.debug_draw = Viewport.DEBUG_DRAW_NORMAL_BUFFER, func() -> void: root.debug_draw = Viewport.DEBUG_DRAW_DISABLED])
		else:
			_halve(lamps)
	if cur.size() > 0:
		wait -= 1
		if wait > 0:
			return false
		var f := _fine(str(cur[0]).replace("/", "_").substr(0, 60))
		var t := ""
		for i in f.size():
			t += "  %.2f (%+.0f%%)" % [f[i], (f[i] / maxf(base[i], 1e-6) - 1.0) * 100.0]
		print("CULPRIT without %-46s%s" % [cur[0], t])
		(cur[2] as Callable).call()
		if cur.size() > 3:      # a half of the lamps: go on with it if the pattern went with it
			var worst := 1.0
			for i in f.size():
				worst = minf(worst, f[i] / maxf(base[i], 1e-6))
			if worst < 0.80 and (cur[3] as Array).size() > 1:
				_halve(cur[3])
		cur = []
		wait = 3
		return false
	wait -= 1
	if wait > 0:
		return false
	if steps.is_empty():
		quit()
		return true
	cur = steps.pop_front()
	(cur[1] as Callable).call()
	wait = 3
	return false


func _halve(a: Array) -> void:
	var m := a.size() / 2
	for h: Array in [a.slice(0, m), a.slice(m)]:
		if h.is_empty():
			continue
		var nm := "%d lamps: %s" % [h.size(), ", ".join(h.map(func(l: Light3D) -> String: return str(l.name)))]
		if h.size() == 1:
			var l: Light3D = h[0]
			nm = "%s %s at %s shadow %s" % [l.get_class(), l.name, l.position.snapped(Vector3.ONE * 0.1), l.shadow_enabled]
		steps.push_front([nm.substr(0, 90), _set_lamps.bind(h, false), _set_lamps.bind(h, true), h])
