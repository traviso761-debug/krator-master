extends Node
## Pipelines compiled in play, with and without the warm-up (2026-12-23). A --script run skips a town's staged load and
## with it the warm-up, so this is a scene: it loads the town as a player's start does (its load screen, then KWarmup),
## then turns the eye once round and counts what the engine still had to compile, and the worst frame of the turn.
##   python tools/harness.py lock --priority --lane rtx -- godot --path godot res://tests/perf/warmup_play_probe.tscn -- --scene=res://girder.tscn
##   ... the same with --no-warmup (KWarmup walks and draws nothing): the A/B
## Prints "WARMPROBE RESULT ..." and quits. Needs the Forward+ renderer: the counters are all 0 headless.
const KWarmup := preload("res://krator/kwarmup.gd")
const SPIN := 360        # frames of the turn
const SETTLE := 20       # frames after the load screen goes, before the count starts
const TIMEOUT := 20000   # frames: a load that never ends

var scene_path := "res://girder.tscn"
var host: Node
var cam: Camera3D
var base_xf := Transform3D.IDENTITY
var phase := 0
var frames := 0
var settle := 0
var p_ready := {}
var worst_ms := 0.0
var slow := 0            # frames of the turn over 50 ms
var last_u := 0
var load_ms := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			scene_path = a.substr(8)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	load_ms = Time.get_ticks_msec()
	host = (load(scene_path) as PackedScene).instantiate()
	host.set_meta("krator_staged_load", true)
	add_child(host)
	print("WARMPROBE scene %s no_warmup=%s" % [scene_path, str(OS.get_cmdline_user_args().has("--no-warmup"))])


func _process(_dt: float) -> void:
	frames += 1
	if phase == 0:
		var busy := bool(host.get("loading")) or host.get_node_or_null("KWarmup") != null
		settle = 0 if busy else settle + 1
		if settle >= SETTLE or frames > TIMEOUT:
			var c0 := get_viewport().get_camera_3d()
			base_xf = c0.global_transform if c0 != null else Transform3D(Basis(), Vector3(0.0, 3.0, 0.0))
			cam = Camera3D.new()
			cam.far = c0.far if c0 != null else 4000.0
			cam.fov = c0.fov if c0 != null else 60.0
			add_child(cam)
			p_ready = KWarmup.pipelines()
			print("WARMPROBE ready: frame %d, %d ms, timed_out=%s, pipelines %s" % [frames, Time.get_ticks_msec() - load_ms, str(frames > TIMEOUT), str(p_ready)])
			phase = 1
			frames = 0
			last_u = Time.get_ticks_usec()
	elif phase == 1:
		var now := Time.get_ticks_usec()
		if frames > 2:
			var ms := (now - last_u) / 1000.0
			worst_ms = maxf(worst_ms, ms)
			if ms > 50.0:
				slow += 1
		last_u = now
		cam.global_transform = Transform3D(Basis(Vector3.UP, TAU * float(frames) / float(SPIN)) * base_xf.basis, base_xf.origin)
		cam.current = true
		if frames >= SPIN:
			var p := KWarmup.pipelines()
			print("WARMPROBE RESULT no_warmup=%s compiled_in_play=%d surface=%d specialization=%d worst_frame_ms=%.1f frames_over_50ms=%d" % [
				str(OS.get_cmdline_user_args().has("--no-warmup")), int(p["total"]) - int(p_ready["total"]),
				int(p["surface"]) - int(p_ready["surface"]), int(p["specialization"]) - int(p_ready["specialization"]), worst_ms, slow])
			phase = 2
			get_tree().quit(0)
