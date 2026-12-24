extends Node3D
## The effects' test scene (README.md in this folder): each effect alone on a test ground, or placed in a real scene at
## the spot its camera looks at, as "before" (what Krator drew there until now) and "after" (the new effect), for shots
## and for cost.
##
##   <godot> --path godot res://krator/fx/fx_lab.tscn '--' --fx=fire --variant=both --shot=<png>
##   ... '--' --scene=res://crater_fire.tscn --view=camp --fx=fire --variant=after --wait=400 --shot=<png>
##   ... '--' --scene=res://biome_testbed.tscn --biome=ancientsvalley --station=overlook --hour=23 --fx=aurora --shot=<png>
##   ... '--' --fx=fire --perf=10           frame time (ms p50/p90) and GPU time with the effect, then without it
##
## --fx: crack | crack-ground | ice | fire | lightning | aurora | aurora8 | wet | rain | snow | sand | ash | frost | haze | splash | burn@p | dissolve@a | shield | steam | all    --variant: before | after | both (side by side)
## --cam=x,y,z --look=x,y,z: the camera (world metres; the wrapped scene's camera is overridden)
## --at=x,z: where the effect stands (default: the ground the camera looks at); --spread=<m>: the gap between before and after
## --wait=<frames> (240): frames for the scene to build before the effect is placed; the shot is 90 frames after it
## The wrapped scene reads the same arguments (its own --hour, --station, --view); give it no --shot of its own.

var args := {}
var host: Node = null
var cam: Camera3D = null
var fx_root: Node3D = null
var frame := 0
var placed_at := -1
var wait := 240
var perf_s := 0.0
var _perf: Array = []
var _perf_phase := 0
var _perf_t0 := 0
var _gpu: Array = []
var _sky_node: Node = null
var _before_nodes: Array = []
var _after_nodes: Array = []
var steps: Array = []     # --seq: [fx, variant] still to do
var _overlaid: Array = []  # [mesh, its material_override before the crack overlay], put back between steps
var _replay: Array = []     # slash effects played again and again (their own play())
var _replay_t := 0
var _shot_taken := false
var _perf_only: Array = []  # when set, --perf hides only these (the haze, not its fire; the splashes, not the rain)


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	wait = int(args.get("wait", "240"))
	# --seq=fire:both,lightning:both,...  several effects in one run (the lanes' queue is long): each gets its shot,
	# <--shots dir>/<fx>-<variant>.png, and its --perf in turn
	if args.has("seq"):
		for it: String in String(args["seq"]).split(","):
			var p := it.split(":")
			# label=fx: a gallery row's name for its shot (its fx holds / @ +)
			var lf := p[0].split("=", true, 1)
			steps.append([lf[lf.size() - 1], p[1] if p.size() > 1 else "after", lf[0] if lf.size() > 1 else lf[0]])
		args["fx"] = steps[0][0]
		args["variant"] = steps[0][1]
		args["label"] = steps[0][2]
		steps.pop_front()
	perf_s = float(args.get("perf", "0"))
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	var sc := String(args.get("scene", ""))
	if sc != "":
		host = (load(sc) as PackedScene).instantiate()
		add_child(host)
	else:
		_test_ground()
	fx_root = Node3D.new()
	fx_root.name = "FxLab"
	add_child(fx_root)


## a plain place to look at an effect: a dull ground, the shared sky at the given hour, a camera
func _test_ground() -> void:
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.3, 0.24)
	gm.roughness = 0.95
	g.material_override = gm
	add_child(g)
	var sky = load("res://krator/sky.gd").new()
	sky.hour = float(args.get("hour", "17.5"))
	add_child(sky)
	_sky_node = sky
	cam = Camera3D.new()
	cam.far = 4000.0
	add_child(cam)
	cam.current = true
	_test_cam(String(args.get("fx", "fire")))


func _test_cam(fx: String) -> void:
	if _sky_node != null and host == null:
		_sky_node.set("hour", float(args.get("night_hour", "23.0")) if fx.begins_with("aurora") else float(args.get("hour", "17.5")))
		if _sky_node.has_method("_update"):
			_sky_node.call("_update")
	if host != null or args.has("cam"):
		return
	var eye := Vector3(0, 2.2, 9.0)
	var at := Vector3(0, 1.0, 0)
	if fx == "lightning":
		eye = Vector3(0, 6, 140)
		at = Vector3(0, 60, 0)
	elif fx.begins_with("aurora"):
		eye = Vector3(0, 2, 0)
		at = Vector3(0, 40, -100)
	elif fx in ["crack", "crack-ground", "ice", "wet", "rain", "snow", "sand", "ash", "frost"] or fx.begins_with("hz@"):
		eye = Vector3(0, 7, 12)
		at = Vector3(0, 0, 0)
	elif fx == "splash":
		eye = Vector3(0, 1.3, 4.2)
		at = Vector3(0, 0, 0)
	elif fx == "haze" or fx.begins_with("slash") or fx.begins_with("st@") or fx.begins_with("ab@"):
		eye = Vector3(0, 1.4, 4.5)
		at = Vector3(0, 1.4, 0)
	cam.look_at_from_position(eye, at)


func _v3(s: String) -> Vector3:
	var p := s.split(",")
	return Vector3(float(p[0]), float(p[1]), float(p[2]))


func _ground(x: float, z: float) -> float:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 6000.0, z), Vector3(x, -6000.0, z))
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		return (hit["position"] as Vector3).y
	if host != null and host.has_method("height"):
		return float(host.call("height", x, z))
	if host != null and host.has_method("height_at"):
		return float(host.call("height_at", x, z))
	return 0.0


func _process(_dt: float) -> void:
	frame += 1
	if frame == wait:
		_place()
	if placed_at < 0:
		return
	var since := frame - placed_at
	# the slashes are a fraction of a second long: replay them every 0.7 s, and shoot --slash_ms (150) after a replay
	var now_ms := Time.get_ticks_msec()
	for r: Node in _replay:
		if is_instance_valid(r) and r is KCombatFx:
			(r as KCombatFx).step(_dt)
	if not _replay.is_empty() and (since == 80 or (since > 80 and now_ms - _replay_t > int(args.get("replay_ms", "700")))):
		_replay_t = now_ms
		for r: Node in _replay:
			if not is_instance_valid(r):
				continue
			if r.has_meta("lab_blast"):
				var lb: Array = r.get_meta("lab_blast")
				r.call("blast", lb[0], lb[1], 6.0, lb[2])
			elif r.has_method("play"):
				r.call("play")
	var shoot := since == int(args.get("shot_frame", "90"))
	if not _replay.is_empty():
		shoot = since > 80 and not _shot_taken and now_ms - _replay_t >= int(args.get("shot_ms", args.get("slash_ms", "150")))
	if shoot and (args.has("shot") or args.has("shots")):
		_shot_taken = true
		var img := get_viewport().get_texture().get_image()
		var p := String(args.get("shot", ""))
		if args.has("shots"):
			p = String(args["shots"]).path_join("%s-%s.png" % [args.get("label", args["fx"]), args["variant"]])
		DirAccess.make_dir_recursive_absolute(p.get_base_dir())
		img.save_png(p)
		print("shot: ", p)
		if perf_s <= 0.0:
			_step_done()
			return
	if perf_s > 0.0:
		_perf_step()


## the step's shot (and perf) taken: the next --seq step, or quit
func _step_done() -> void:
	if steps.is_empty():
		get_tree().quit()
		return
	for c in fx_root.get_children():
		c.queue_free()
	_before_nodes = []
	_after_nodes = []
	_perf_only = []
	_replay = []
	_shot_taken = false
	for mo: Array in _overlaid:
		(mo[0] as MeshInstance3D).material_override = mo[1]
	_overlaid = []
	if _sky_node != null:
		KAurora.remove(_sky_node.get("mat"))
	var st: Array = steps.pop_front()
	args["fx"] = st[0]
	args["variant"] = st[1]
	args["label"] = st[2] if st.size() > 2 else st[0]
	_perf_phase = 0
	_test_cam(String(st[0]))
	wait = frame + 30
	placed_at = -1


func _place() -> void:
	if args.has("cam"):
		var c := Camera3D.new()
		c.far = 8000.0
		add_child(c)
		c.look_at_from_position(_v3(String(args["cam"])), _v3(String(args.get("look", "0,0,0"))))
		c.current = true
		cam = c
	if cam == null:
		cam = get_viewport().get_camera_3d()
	if _sky_node == null:
		_sky_node = _find_sky(self)
	var fx := String(args.get("fx", "fire"))
	var variant := String(args.get("variant", "after"))
	# the spot: --at, else the ground 45% of the way from the camera to where it looks (or 12 m out, level)
	var spot := Vector3.ZERO
	if args.has("at"):
		var p := String(args["at"]).split(",")
		spot = Vector3(float(p[0]), 0.0, float(p[1]))
	else:
		var fwd := -cam.global_basis.z
		# a bolt stands well out (a storm far off), the rest on the near ground
		var d := float(args.get("dist", {"lightning": "130", "splash": "4.4", "haze": "4.5", "slash": "4.5", "st": "4.5", "ab": "4.5", "hz": "7", "burn": "4.5", "dissolve": "4.5", "shield": "4.5", "steam": "6"}.get(fx.split("@")[0], "12")))
		spot = cam.global_position + Vector3(fwd.x, 0.0, fwd.z).normalized() * d
	spot.y = _ground(spot.x, spot.z)
	var side := cam.global_basis.x
	side.y = 0.0
	side = side.normalized()
	var gap := float(args.get("spread", "3.0"))
	var kinds: Array = ["crack", "ice", "fire", "lightning"] if fx == "all" else Array(fx.split("+"))
	var n := 0
	for k: String in kinds:
		var base := spot + side * (float(n) - (kinds.size() - 1) * 0.5) * gap * 2.2
		base.y = _ground(base.x, base.z)
		if variant == "both":
			_put(k, "before", base - side * gap * 0.5)
			_put(k, "after", base + side * gap * 0.5)
		else:
			_put(k, variant, base)
		n += 1
	placed_at = frame
	print("placed %s (%s) at %s, camera %s" % [fx, variant, spot, cam.global_position])


func _put(kind_arg: String, variant: String, at: Vector3) -> void:
	at.y = _ground(at.x, at.z)
	# slash@<element>@<move>: a slash step's element and move (KSlashFx)
	var parts := kind_arg.split("@")
	var kind := parts[0]
	var before := variant == "before"
	var made: Array = []
	match kind:
		"fire":
			var size := float(args.get("size", "1.0"))
			if before:
				# what a fire hazard draws now (khazard_look.gd "fire": KCombatFx puff tongues and its light)
				var area := PI * size * size * 0.25
				var p := KCombatFx.puff({"kind": 0, "c": KCombatFx.FLAME, "amount": clampi(int(area * 7.0 * 6.0), 16, 260), "life": 0.7, "speed": 0.6,
					"up": 2.4 * size, "size": Vector2(0.34, 0.55) * size, "box": Vector3(0.4, 0.05, 0.4) * size, "at": Vector3(0.0, 0.25, 0.0), "spread": 12.0})
				var holder := Node3D.new()
				holder.position = at
				fx_root.add_child(holder)
				holder.add_child(p)
				var l := OmniLight3D.new()
				l.light_color = Color(1.0, 0.45, 0.08)
				l.light_energy = 3.0
				l.omni_range = 9.0
				l.position = Vector3(0, 0.8, 0)
				holder.add_child(l)
				made.append(holder)
			else:
				var f := KRayFire.make(fx_root, at, 0.9 * size, 1.3 * size)
				f.preset(String(args.get("preset", "camp")))
				if args.has("size"):
					f.size(0.9 * size, 1.3 * size)
				made.append(f)
		"lightning":
			var top := at + Vector3(float(args.get("lean", "18")), float(args.get("bolt_h", "260")), 0.0)
			if before:
				made.append(_weather_ribbon(top, at))
			else:
				var b := KLightning.strike(fx_root, top, at, {"life_s": 100000.0, "restrikes": 0, "seed": float(args.get("seed", "3"))})
				made.append(b)
		"crack":
			if not before:
				var hfn := Callable(self, "_ground")
				made.append(KGroundCrack.spawn(fx_root, at, float(args.get("radius", "5")), {"persist": true, "height": hfn, "glow_energy": float(args.get("glow", "1.4"))}))
		"crack-ground":
			if not before:
				_overlay_ground(at)
		"ice":
			if not before:
				var s := float(args.get("radius", "8")) * 2.0
				made.append(KParallaxIce.sheet(fx_root, at + Vector3(0, float(args.get("lift", "0.05")), 0), Vector2(s, s)))
		"aurora", "aurora8":
			if not before and _sky_node != null:
				var ok := KAurora.apply(_sky_node.get("mat"), {"aurora_night_only": float(args.get("night_only", "1")),
					"aurora_layers": 8 if kind == "aurora8" else int(args.get("layers", "20"))})
				print("aurora applied: ", ok)
		"wet", "rain", "snow", "sand", "ash", "frost":
			# the weather cover: one box over the spot, built up at once
			if not before:
				var r := float(args.get("radius", "12"))
				var c := KWeatherCover.spawn(fx_root, at, Vector2(r * 2.0, r * 2.0), kind)
				c.build(1.0, 0.0)
				made.append(c)
		# the fire gallery (README.md, "Fire candidates"): a row of fires side by side, each a token joined by +
		"halo":
			# a candle or lamp flame as interiors draw it now (kinteriors_light.gd: an additive halo billboard and a light)
			var L = load("res://krator/kinteriors_light.gd")
			L._ensure_flame_halo_assets()
			var hm := ShaderMaterial.new()
			hm.shader = L._flame_halo_shader
			var hq := MeshInstance3D.new()
			hq.mesh = L._flame_halo_quad
			hq.material_override = hm
			var r := float(parts[1]) if parts.size() > 1 else 0.06
			hq.scale = Vector3.ONE * r
			hq.position = at + Vector3(0, float(args.get("lift", "1.0")), 0)
			fx_root.add_child(hq)
			var hl := OmniLight3D.new()
			hl.light_color = Color(1.0, 0.62, 0.3)
			hl.light_energy = 0.6
			hl.omni_range = 4.0
			hq.add_child(hl)
			made.append(hq)
		"puff":
			# the fire a hazard draws now (khazard_look.gd: KCombatFx puff tongues), parts[1] its size
			var sz := float(parts[1]) if parts.size() > 1 else 1.0
			var area := PI * sz * sz * 0.25
			var pf := KCombatFx.puff({"kind": 0, "c": KCombatFx.FLAME, "amount": clampi(int(area * 42.0), 16, 260), "life": 0.7, "speed": 0.6,
				"up": 2.4 * sz, "size": Vector2(0.34, 0.55) * sz, "box": Vector3(0.4, 0.05, 0.4) * sz, "at": Vector3(0.0, 0.25, 0.0), "spread": 12.0})
			var ph := Node3D.new()
			ph.position = at
			fx_root.add_child(ph)
			ph.add_child(pf)
			made.append(ph)
		"ray":
			# KRayFire, parts[1] its preset, parts[2] a scale on the preset's size
			var rf := KRayFire.make(fx_root, at, 0.9, 1.3)
			rf.preset(parts[1] if parts.size() > 1 else "camp")
			if parts.size() > 2:
				var pr: Dictionary = KRayFire.PRESETS.get(parts[1], KRayFire.PRESETS["camp"])
				rf.size(float(pr["w"]) * float(parts[2]), float(pr["h"]) * float(parts[2]))
			made.append(rf)
		"blast":
			# KCombatFx.blast as a fight's mine or grenade draws it now; parts[1] the load, parts[2] the radius
			var cfx := KCombatFx.new()
			fx_root.add_child(cfx)
			var bl := parts[1] if parts.size() > 1 else "incendiary"
			var br := float(parts[2]) if parts.size() > 2 else 4.0
			cfx.set_meta("lab_blast", [at, br, bl])
			cfx.blast(at, br, 6.0, bl)
			_replay.append(cfx)
			made.append(cfx)
		"qz":
			# a QZVFX scene (CC0, addons/QZVFX/, installed for the lab): parts[1] its path under addons/QZVFX, parts[2] a scale
			var ps := load("res://addons/QZVFX/" + parts[1]) as PackedScene
			if ps == null:
				push_error("fx_lab: no scene addons/QZVFX/" + parts[1])
			else:
				var q: Node3D = ps.instantiate()
				q.position = at
				if parts.size() > 2:
					q.scale = Vector3.ONE * float(parts[2])
				if parts.size() > 3:
					q.rotation_degrees.y = float(parts[3])   # a jet aims -Z: 90 turns it across the camera
				# parts[4]: a fire's quality, 1 high .. 4 very low, or "ns" (no smoke) / "nsh" (no smoke, no light shadows)
				if parts.size() > 4 and "quality_level" in q:
					var ql := parts[4]
					if ql.begins_with("ns"):
						q.set("custom_smoke", false)
						q.set("custom_light_shadows", ql != "nsh")
						q.set("quality_level", 5)
					else:
						q.set("quality_level", int(ql))
				if "free_when_done" in q:
					q.set("free_when_done", false)
				fx_root.add_child(q)
				if parts[1].begins_with("explosion/"):
					_replay.append(q)
				made.append(q)
		"slash":
			# Krator drew no swing before: "before" is the bare spot. The swing is side-on to the camera, a hit 1.2 m ahead
			if not before:
				var fwd := cam.global_basis.x
				fwd.y = 0.0
				fwd = fwd.normalized()
				var b := Basis.looking_at(fwd, Vector3.UP)
				var el := parts[1] if parts.size() > 1 else "slash"
				var mv := parts[2] if parts.size() > 2 else "slash_right"
				var s := KSlashFx.swing(fx_root, Transform3D(b, at + Vector3(0, 1.15, 0)), mv, el)
				var h := KSlashFx.hit(fx_root, at + fwd * 1.3 + Vector3(0, 1.1, 0), el)
				for n: Node3D in [s, h]:
					if n != null:
						n.set("free_when_finished", false)
						_replay.append(n)
						made.append(n)
		"haze":			# a KRayFire both sides; "after" adds the heat haze over it
			var size := float(args.get("size", "1.0"))
			var f := KRayFire.make(fx_root, at, 0.9 * size, 1.3 * size)
			f.preset(String(args.get("preset", "camp")))
			f.size(0.9 * size, 1.3 * size)
			made.append(f)
			if host == null:
				made.append(_backdrop(at))
			if not before:
				var h := KHeatHaze.over(f)
				h.strength = float(args.get("strength", "0.012"))
				_perf_only.append(h)
		"splash":
			var rp := _rain_patch(at, float(args.get("radius", "1.4")), not before)
			made.append(rp)
			_perf_only.append(rp.get_node("Splash"))
		# statuses, hazards and abilities (README.md, "Statuses, hazards and abilities"): on a stand-in figure
		"st":
			# st@<status>@<level>: before, KCombatFx's particles for it as a fight draws them; after, KStatusFx's
			var man := _mannequin(at)
			made.append(man)
			var stn := parts[1] if parts.size() > 1 else "burning"
			var lv := float(parts[2]) if parts.size() > 2 else 1.0
			if before:
				var spec: Dictionary = KCombatFx.PARTICLE_EFFECTS.get(stn, {})
				if not spec.is_empty():
					var sp := spec.duplicate()
					sp["at"] = Vector3(0.0, 1.0, 0.0)
					man.add_child(KCombatFx.puff(sp))
			else:
				var sn := KStatusFx.status_on(man, stn, lv)
				if sn != null:
					_perf_only.append(sn)
		"hz":
			# hz@<kind>@<radius>: a hazard's pack look (no before: KHazardLook needs a record)
			if not before:
				var hn := KStatusFx.hazard_at(fx_root, parts[1] if parts.size() > 1 else "gas", at, float(parts[2]) if parts.size() > 2 else -1.0)
				if hn != null:
					made.append(hn)
					_perf_only.append(hn)
		"ab":
			# ab@<ability id, ':' written '~'>: its moment on a stand-in figure, replayed
			var man2 := _mannequin(at)
			made.append(man2)
			if not before:
				var aid := (parts[1] if parts.size() > 1 else "use~tend").replace("~", ":")
				var an := KStatusFx.ability(fx_root, aid, man2, at + Vector3(0.0, 0.9, 0.9))
				if an != null:
					if "free_when_done" in an:
						an.set("free_when_done", false)
					_replay.append(an)
					made.append(an)
		# burn@<progress>, dissolve@<amount>, shield, steam: README.md, "Burning, dissolving, shields and steam"
		"burn":
			# a timber crate and a figure; after, both burnt to `progress` (0.5 by default)
			var crate := _crate(at + side_of(at) * 0.7)
			var man3 := _mannequin(at - side_of(at) * 0.5)
			made.append_array([crate, man3])
			if not before:
				var pr := float(parts[1]) if parts.size() > 1 else 0.5
				KBurnFx.burn(crate, 0.01, {"to": pr})
				KBurnFx.burn(man3, 0.01, {"to": pr, "seed": 4.2})
		"dissolve":
			var man4 := _mannequin(at)
			made.append(man4)
			if not before:
				KDissolve.out(man4, 0.01, {"to": float(parts[1]) if parts.size() > 1 else 0.45})
		"shield":
			var man5 := _mannequin(at)
			made.append(man5)
			if not before:
				var sh := KShield.make(man5, 1.1)
				made.append(sh)
				_perf_only.append(sh)
				# a blow every 0.45 s from somewhere on the camera's side, so the shot shows ripples
				var tm := Timer.new()
				tm.wait_time = 0.45
				tm.autostart = true
				var k := [0]
				tm.timeout.connect(func() -> void:
					k[0] += 1
					var a := float(k[0]) * 2.1
					sh.hit(sh.global_position + (cam.global_position - sh.global_position).normalized().rotated(Vector3.UP, sin(a) * 0.9) * 1.1 + Vector3(0, cos(a) * 0.5, 0)))
				sh.add_child(tm)
		"steam":
			# a heap of hot stones; after, the steam off them
			var heap := _stones(at)
			made.append(heap)
			if not before:
				var pl := KSteamPlume.make(fx_root, at + Vector3(0, 0.35, 0), 0.7, float(args.get("height", "2.6")), {"seed": 3.0, "puff_rate": float(args.get("puff", "0.25"))})
				made.append(pl)
				_perf_only.append(pl)
	if before:
		_before_nodes.append_array(made)
	else:
		_after_nodes.append_array(made)


## the camera's side, level, at `at` (for laying two things side by side)
func side_of(_at: Vector3) -> Vector3:
	var s := cam.global_basis.x
	s.y = 0.0
	return s.normalized()


## a timber crate, 1.0 x 0.9 x 0.8 m, subdivided so the char can fall in
func _crate(at: Vector3) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = Vector3(1.0, 0.9, 0.8)
	bm.subdivide_width = 24
	bm.subdivide_height = 24
	bm.subdivide_depth = 24
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.5, 0.33, 0.18)
	m.roughness = 0.8
	mi.material_override = m
	mi.position = Vector3(at.x, _ground(at.x, at.z) + 0.45, at.z)
	fx_root.add_child(mi)
	return mi


## a low heap of dark stones, 0.9 m across
func _stones(at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Stones"
	root.position = at
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.16, 0.15, 0.14)
	m.roughness = 0.9
	for i in 9:
		var sm := SphereMesh.new()
		var r := 0.13 + 0.05 * float(i % 3)
		sm.radius = r
		sm.height = r * 1.6
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.material_override = m
		var a := float(i) * 2.4
		mi.position = Vector3(cos(a) * 0.3 * float(i % 4) / 3.0, r * 0.7 + (0.18 if i == 0 else 0.0), sin(a) * 0.3 * float(i % 4) / 3.0)
		root.add_child(mi)
	fx_root.add_child(root)
	return root


## a stand-in figure for the status lab, 1.8 m: capsules for the body and limbs, a ball for the head (the MakeHuman
## pieces are not in every checkout). The character effects draw on its meshes as they would on a figure's.
func _mannequin(at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Mannequin"
	root.position = at
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.42, 0.38, 0.34)
	m.roughness = 0.8
	# [radius, height, position, roll (degrees, about z)]
	for p: Array in [[0.17, 0.62, Vector3(0, 1.2, 0), 0.0], [0.07, 0.8, Vector3(-0.1, 0.42, 0), 0.0], [0.07, 0.8, Vector3(0.1, 0.42, 0), 0.0],
			[0.055, 0.66, Vector3(-0.3, 1.18, 0), 12.0], [0.055, 0.66, Vector3(0.3, 1.18, 0), -12.0]]:
		var cm := CapsuleMesh.new()
		cm.radius = p[0]
		cm.height = p[1]
		var mi := MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = m
		mi.position = p[2]
		mi.rotation_degrees.z = p[3]
		root.add_child(mi)
	var hm := SphereMesh.new()
	hm.radius = 0.11
	hm.height = 0.24
	var head := MeshInstance3D.new()
	head.mesh = hm
	head.material_override = m
	head.position = Vector3(0, 1.66, 0)
	root.add_child(head)
	fx_root.add_child(root)
	return root


## on the bare test ground the haze has nothing to bend: a checkered wall 3 m behind the fire, square to the camera
func _backdrop(at: Vector3) -> MeshInstance3D:
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var on := ((x / 8) + (y / 8)) % 2 == 0
			img.set_pixel(x, y, Color(0.85, 0.82, 0.75) if on else Color(0.12, 0.13, 0.16))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.uv1_scale = Vector3(1.4, 2, 1)
	var q := QuadMesh.new()
	q.size = Vector2(2.8, 4)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	fx_root.add_child(mi)
	var back := at - cam.global_basis.z * 3.0
	back.y = at.y + 2.0
	mi.look_at_from_position(back, back - cam.global_basis.z, Vector3.UP)
	return mi


## rain on a square of half-width `r`, as weather_volumes.gd draws it (its streak quad, its 55-65 m/s drops hidden on a
## collision heightfield, one splash a landed drop), denser than its storm so a shot holds a few dozen splashes
## (--rate drops a square metre a second, 60). before: its splash (disc billboards thrown up); after: KRainSplash.apply()
func _rain_patch(at: Vector3, r: float, crown: bool) -> Node3D:
	var root := Node3D.new()
	root.position = at
	fx_root.add_child(root)
	var rate := float(args.get("rate", "60")) * 4.0 * r * r
	var col := GPUParticlesCollisionHeightField3D.new()
	col.size = Vector3(r * 2.0 + 4.0, 40.0, r * 2.0 + 4.0)
	col.position = Vector3(0, 6.0, 0)
	col.resolution = GPUParticlesCollisionHeightField3D.RESOLUTION_512
	root.add_child(col)
	var rain := GPUParticles3D.new()
	rain.name = "Rain"
	rain.lifetime = 0.4
	rain.amount = maxi(int(rate * rain.lifetime), 16)
	rain.local_coords = false
	rain.position = Vector3(0, 18.0, 0)
	rain.visibility_aabb = AABB(Vector3(-r - 2, -24, -r - 2), Vector3(r * 2 + 4, 30, r * 2 + 4))
	rain.collision_base_size = 0.02
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(r, 1.0, r)
	pm.direction = Vector3(0, -1, 0)
	pm.spread = 2.0
	pm.gravity = Vector3.ZERO
	pm.initial_velocity_min = 55.0
	pm.initial_velocity_max = 65.0
	pm.particle_flag_align_y = true
	pm.color = Color(0.8, 0.84, 0.9, 0.5)
	# --collide=hide (weather_volumes.gd's) | rigid; --field=1: the splashes are their own emitter on the ground (QZVFX's
	# way), not thrown by the drops
	var field: bool = String(args.get("field", "0")) == "1"
	if args.get("collide", "hide") == "rigid":
		pm.collision_mode = ParticleProcessMaterial.COLLISION_RIGID
		pm.collision_bounce = 0.0
		pm.collision_friction = 1.0
	else:
		pm.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT
	if not field:
		pm.sub_emitter_mode = ParticleProcessMaterial.SUB_EMITTER_AT_COLLISION
		pm.sub_emitter_amount_at_collision = 1
	rain.process_material = pm
	rain.draw_pass_1 = KratorWeatherVolumes._quad(Vector2(0.05, 2.6), Color(1, 1, 1, 1), BaseMaterial3D.BILLBOARD_FIXED_Y, true)
	root.add_child(rain)
	var splash := GPUParticles3D.new()
	splash.name = "Splash"
	splash.amount = maxi(int(rate * 0.35), 16)
	splash.lifetime = 0.35
	splash.local_coords = false
	splash.visibility_aabb = AABB(Vector3(-r - 2, -4, -r - 2), Vector3(r * 2 + 4, 8, r * 2 + 4))
	if crown:
		KRainSplash.apply(splash)
	else:
		# weather_volumes.gd _ready(), the splash as it is now
		var spm := ParticleProcessMaterial.new()
		spm.direction = Vector3.UP
		spm.spread = 55.0
		spm.initial_velocity_min = 0.8
		spm.initial_velocity_max = 2.2
		spm.gravity = Vector3(0, -9.8, 0)
		spm.scale_min = 0.6
		spm.scale_max = 1.3
		var g := Gradient.new()
		g.set_color(0, Color(0.85, 0.88, 0.95, 0.55))
		g.set_color(1, Color(0.85, 0.88, 0.95, 0.0))
		var gt := GradientTexture1D.new()
		gt.gradient = g
		spm.color_ramp = gt
		splash.process_material = spm
		splash.draw_pass_1 = KratorWeatherVolumes._quad(Vector2(0.09, 0.09), Color(1, 1, 1, 1), BaseMaterial3D.BILLBOARD_ENABLED, true)
	root.add_child(splash)
	if field:
		var fpm := splash.process_material as ParticleProcessMaterial
		fpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		fpm.emission_box_extents = Vector3(r, 0.0, r)
		splash.position = Vector3(0, 0.01, 0)
		splash.preprocess = splash.lifetime
	else:
		rain.sub_emitter = rain.get_path_to(splash)
	rain.emitting = true
	return root


## the storm bolt weather_fx.gd draws today: a jagged ribbon of 15 points, additive, unshaded, 3.2 m wide at the top
func _weather_ribbon(top: Vector3, base: Vector3) -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(0.91, 0.93, 1.0, 1.0)
	var to_cam := (cam.global_position - base)
	var sdir := Vector3(-to_cam.z, 0, to_cam.x).normalized()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var x := top.x
	var z := top.z
	for k in 15:
		var y := top.y + (base.y - top.y) * k / 14.0
		if k > 0:
			x += (rng.randf() - 0.5) * 40.0 * (top.y - base.y) / 440.0
			z += (rng.randf() - 0.5) * 40.0 * (top.y - base.y) / 440.0
		var w := (3.2 - 2.4 * k / 14.0) * (top.y - base.y) / 440.0
		st.add_vertex(Vector3(x, y, z) - sdir * w)
		st.add_vertex(Vector3(x, y, z) + sdir * w)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	fx_root.add_child(mi)
	return mi


## cracked ground over the scene's own terrain: the overlay chained on every mesh under the camera's spot within 60 m
func _overlay_ground(at: Vector3) -> void:
	var o := KGroundCrack.overlay(null, {"cell_m": float(args.get("cell", "1.3")), "crust_amount": float(args.get("crust", "0.0")),
		"flat_min": float(args.get("flat", "0.85")), "patch_m": float(args.get("patch", "30")), "height_max": at.y + float(args.get("above", "6"))})
	var n := 0
	for mi: Node in _all(self):
		if mi is MeshInstance3D and mi != null and not fx_root.is_ancestor_of(mi):
			var m := mi as MeshInstance3D
			if m.mesh == null or m.get_aabb().size.y > 400.0:
				continue
			var gb := m.global_transform * m.get_aabb()
			if gb.size.x < 30.0 and gb.size.z < 30.0:
				continue
			if not gb.grow(1.0).has_point(Vector3(at.x, gb.get_center().y, at.z)):
				continue
			var base: Material = m.material_override if m.material_override != null else m.mesh.surface_get_material(0)
			if base == null:
				continue
			_overlaid.append([m, m.material_override])
			base = base.duplicate()
			var tail := base
			while tail.next_pass != null:
				tail.next_pass = tail.next_pass.duplicate()
				tail = tail.next_pass
			tail.next_pass = o
			m.material_override = base
			n += 1
	print("crack overlay on %d ground meshes" % n)


func _all(n: Node) -> Array:
	var out := [n]
	for c in n.get_children():
		out.append_array(_all(c))
	return out


func _find_sky(n: Node) -> Node:
	if n.get_script() != null and String((n.get_script() as Script).resource_path).ends_with("krator/sky.gd"):
		return n
	for c in n.get_children():
		var s := _find_sky(c)
		if s != null:
			return s
	return null


## --perf: settle 3 s, measure perf_s with the effect, hide it, settle, measure without; print both
func _perf_step() -> void:
	var now := Time.get_ticks_msec()
	if _perf_phase == 0:
		_perf_t0 = now
		_perf_phase = 1
	elif _perf_phase == 1 and now - _perf_t0 > 3000:
		_perf_phase = 2
		_perf_t0 = now
		_perf = []
		_gpu = []
	elif _perf_phase == 2 or _perf_phase == 4:
		_perf.append(get_process_delta_time() * 1000.0)
		_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
		if now - _perf_t0 > perf_s * 1000.0:
			var tag := "with" if _perf_phase == 2 else "without"
			_report(tag)
			if _perf_phase == 2:
				for nd: Node in (_perf_only if not _perf_only.is_empty() else _after_nodes + _before_nodes):
					if is_instance_valid(nd):
						(nd as Node3D).visible = false
						nd.process_mode = Node.PROCESS_MODE_DISABLED
				if String(args.get("fx", "")).begins_with("aurora") and _sky_node != null:
					KAurora.remove(_sky_node.get("mat"))
				_perf_phase = 3
				_perf_t0 = now
			else:
				_step_done()
	elif _perf_phase == 3 and now - _perf_t0 > 3000:
		_perf_phase = 4
		_perf_t0 = now
		_perf = []
		_gpu = []


func _report(tag: String) -> void:
	_perf.sort()
	_gpu.sort()
	var n := _perf.size()
	if n == 0:
		return
	print("perf %s %s %s: frames=%d  frame ms p50=%.2f p90=%.2f  fps(p50)=%.1f  gpu ms p50=%.2f p90=%.2f" % [args.get("fx", ""), args.get("variant", ""), tag, n, _perf[n / 2], _perf[int(n * 0.9)],
		1000.0 / maxf(_perf[n / 2], 0.001), _gpu[n / 2], _gpu[int(n * 0.9)]])
