extends SceneTree
## The hero slice keeps up: what the engine makes again in a frame, and how the slice finds the look a card can draw in time.
##   godot --headless --path godot --script res://tests/hero/hero_pace_test.gd                                # the choice alone
##   (drawn, without --headless) ... --rendering-driver vulkan --resolution 480x270 --script res://tests/hero/hero_pace_test.gd    # and the frames
## Drawn, it needs data/hero (git lfs pull --include="godot/data/hero/**").

const HeroPace := preload("res://krator/hero/hero_pace.gd")
const HeroLight := preload("res://krator/hero/hero_light.gd")

var passes := 0
var fails := 0


func ok(what: String, good: bool, more := "") -> void:
	passes += int(good)
	fails += int(not good)
	print(("PASS  " if good else "FAIL  ") + what + ("  (" + more + ")" if more != "" else ""))


# where a card ends that takes so many ms for each rung
func ends(ms: Array, room := 1000.0 / 60.0 * 0.95) -> int:
	var r := 0
	while true:
		var to := HeroPace.after(r, ms[r], room)
		if to == r:
			return r
		r = to
	return r


# words of a rung that no tier knows, or whose value is of another kind
func strangers(rungs: Array) -> Array:
	var high: Dictionary = KratorLook.tier("high")
	var out := []
	for r: Dictionary in rungs:
		for k: String in r:
			if k != "says" and (not high.has(k) or (high[k] is String) != (r[k] is String)):
				out.append(k)
	return out


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# the choice
	ok("a card with time to spare keeps the whole look", ends([6.0, 4.0, 3.0, 2.0, 2.0, 1.0]) == 0)
	ok("a laptop's card at 37 ms steps down to the first rung that fits a frame", ends([37.0, 25.0, 19.0, 14.5, 12.0, 8.0]) == 3)
	ok("  negative: asked for 20 frames a second it stops sooner", ends([37.0, 25.0, 19.0, 14.5, 12.0, 8.0], 50.0) == 0)
	ok("a card that fits none stays on the last", ends([900.0, 800.0, 700.0, 600.0, 500.0, 400.0]) == HeroPace.RUNGS.size() - 1)
	ok("one slow frame among twelve does not move it", HeroPace.middle([9.0, 9.1, 9.0, 80.0, 9.2, 9.0, 9.1, 9.0, 9.3, 9.0, 9.1, 9.0] as Array[float]) < 10.0)
	ok("every rung speaks krator/look.gd's language", strangers(HeroPace.RUNGS).is_empty())
	ok("  negative: a misspelt setting is caught", strangers([{"says": "", "shadow_atlass": 4096}, {"says": "", "msaa": "2"}]) == ["shadow_atlass", "msaa"])
	var less := true
	for i in range(1, HeroPace.RUNGS.size()):
		var a: Dictionary = KratorLook.tier("high").merged(HeroPace.RUNGS[i - 1], true)
		var b: Dictionary = KratorLook.tier("high").merged(HeroPace.RUNGS[i], true)
		less = less and b["scale"] <= a["scale"] and b["msaa"] <= a["msaa"] and b["lod_px"] >= a["lod_px"] and b["shadow_atlas"] <= a["shadow_atlas"]
	ok("no rung asks more of a card than the one above it", less)
	if DisplayServer.get_name() != "headless":
		await _drawn()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


# pipelines made a frame, once settled
func _made(each: Callable) -> float:
	var n := 0
	for i in 5:
		if i == 2:
			n = _pipes()
		each.call()
		await RenderingServer.frame_post_draw
	return (_pipes() - n) / 3.0


func _pipes() -> int:
	var n := 0
	for k: int in [RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE,
		RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION]:
		n += RenderingServer.get_rendering_info(k)
	return n


func _drawn() -> void:
	var scene: Node3D = (load("res://hero_walk.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	scene._batch = [{}]                    # the scene leaves him and the camera to this script
	if scene.walker == null:
		ok("the slice is built", false, "git lfs pull --include=\"godot/data/hero/**\"")
		return
	root.scaling_3d_scale = 0.25
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	for i in 8:
		await RenderingServer.frame_post_draw
	# (a player's scene settles its look as it starts, and stops the clock when it is done: here it has been taken over, so it must not)
	ok("a scene that a test takes over leaves the card's clock running", RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()) > 0.0)
	# THE PIPELINES. A call that sets the shadow filter to what it already is makes the engine build every one again; asked for each
	# frame, that was 30 ms of processor time on the owner's laptop
	var still := await _made(func() -> void: pass)
	ok("a settled frame makes no pipeline", still == 0.0, "%.0f a frame" % still)
	var set_ := await _made(func() -> void: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH))
	ok("  negative: with the shadow filter set each frame it makes them all", set_ > 20.0, "%.0f a frame" % set_)
	# a rung is what the picture is drawn by
	HeroPace.take(scene.light, root, 3)
	ok("a rung is set where the engine draws by it", is_equal_approx(root.scaling_3d_scale, 0.77) and root.msaa_3d == Viewport.MSAA_2X and not (scene.light["env"] as Environment).ssil_enabled)
	ok("  and the slice's own sun stands through it", is_equal_approx((scene.light["sun"] as DirectionalLight3D).light_angular_distance, 0.9))
	HeroPace.take(scene.light, root, 0)
	ok("  negative: back on the first rung they are the tier's again", is_equal_approx(root.scaling_3d_scale, 1.0) and root.msaa_3d == Viewport.MSAA_4X and (scene.light["env"] as Environment).ssil_enabled)
