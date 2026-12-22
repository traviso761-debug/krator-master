extends SceneTree
## The audio host (krator/audio/kaudio_host.gd and its helpers), headless on the dummy driver:
##   <godot> --headless --path godot -s res://tests/audio/kaudio_host_test.gd
## The clip folders are emptied for the run, so every clip is missing here as on a machine without the audio folder:
## what plays is the stand-ins, and the rest is silent and listed. Each part has a fault that must be caught.
const Host := preload("res://krator/audio/kaudio_host.gd")
const Buses := preload("res://krator/audio/kaudio_buses.gd")
const Clips := preload("res://krator/audio/kaudio_clips.gd")
const Synth := preload("res://krator/audio/kaudio_synth.gd")
const Foot := preload("res://krator/audio/kaudio_foot.gd")
const Zone := preload("res://krator/audio/kaudio_room_zone.gd")
const KSoundscape := preload("res://tests/audio/ksoundscape.gd")

var host: Node = null
var cam: Camera3D = null
var wx_a: Node3D = null
var wx_b: Node3D = null
var wall: StaticBody3D = null
var emitter: AudioStreamPlayer3D = null
var f := 0
var phase := 0
var t_wait := 0
var fails := 0
var passes := 0
var layout_from_file := false
var absent_before := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _weather_node() -> Node3D:
	var s := GDScript.new()
	s.source_code = "extends Node3D\nsignal thunder(dist: float, power: float)\n"
	s.reload()
	var n := Node3D.new()
	n.set_script(s)
	return n


func _send(bus: StringName) -> String:
	return String(AudioServer.get_bus_send(AudioServer.get_bus_index(bus)))


func _has_fx(bus: StringName, cls: String) -> bool:
	var bi := AudioServer.get_bus_index(bus)
	if bi < 0:
		return false
	for e in AudioServer.get_bus_effect_count(bi):
		if AudioServer.get_bus_effect(bi, e).is_class(cls):
			return true
	return false


func _ticks(n: int, dt: float) -> void:
	for i in n:
		host.call("tick", dt)


func _initialize() -> void:
	# what the engine loaded by itself (res://default_bus_layout.tres), then the same start with it not picked up
	layout_from_file = AudioServer.get_bus_index(&"rev_hall") >= 0 and AudioServer.get_bus_index(&"sfx") >= 0
	while AudioServer.bus_count > 1:
		AudioServer.remove_bus(AudioServer.bus_count - 1)
	while AudioServer.get_bus_effect_count(0) > 0:
		AudioServer.remove_bus_effect(0, 0)
	absent_before = AudioServer.get_bus_index(&"rev_hall") < 0 and AudioServer.get_bus_index(&"sfx") < 0
	cam = Camera3D.new()
	root.add_child(cam)
	cam.current = true
	wx_a = _weather_node()
	root.add_child(wx_a)
	host = Host.new()
	host.set("clips", Clips.new([]))
	host.set("follow_atmos", false)
	host.set("music_on", false)
	host.set("listener", cam)
	root.add_child(host)
	host.set_process(false)


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if phase == 0:
		_checks()
		phase = 1
		t_wait = Time.get_ticks_msec()
		return false
	if phase == 1:
		# the wall between the listener and the emitter: the physics tick finds it
		if bool(host.call("is_occluded", emitter)) or Time.get_ticks_msec() - t_wait > 6000:
			ok("occlusion: a source behind a wall moves to the low-passed bus", bool(host.call("is_occluded", emitter)) and emitter.bus == Buses.OCCLUDED,
				"bus " + String(emitter.bus))
			wall.queue_free()
			phase = 2
			t_wait = Time.get_ticks_msec()
		return false
	if phase == 2:
		if not bool(host.call("is_occluded", emitter)) or Time.get_ticks_msec() - t_wait > 6000:
			ok("... and comes back when the wall is gone", not bool(host.call("is_occluded", emitter)) and emitter.bus == Buses.SFX, "bus " + String(emitter.bus))
			phase = 3
		return false
	print("RESULT pass=%d fail=%d" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _checks() -> void:
	var clips: RefCounted = host.get("clips")

	# ---- 1. buses
	print("INFO  default_bus_layout.tres loaded by the engine at start: ", layout_from_file)
	ok("the engine loads res://default_bus_layout.tres (reverb and sfx buses there before any code)", layout_from_file)
	ok("negative: with the layout stripped, no reverb or sfx bus before the host starts", absent_before)
	var all_there := true
	for nm: StringName in Buses.ORDER:
		all_there = all_there and AudioServer.get_bus_index(nm) >= 0
	ok("after start: Master > rev_hall/vault/cave/street, music, ambience, sfx, voice, ui, sfx_occ", all_there and AudioServer.bus_count == Buses.ORDER.size() + 1,
		"%d buses" % AudioServer.bus_count)
	ok("... a reverb on every room bus, a low-pass on sfx_occ (sent to sfx), compressor and limiter on Master",
		_has_fx(&"rev_hall", "AudioEffectReverb") and _has_fx(&"rev_vault", "AudioEffectReverb") and _has_fx(&"rev_cave", "AudioEffectReverb")
		and _has_fx(&"rev_street", "AudioEffectReverb") and _has_fx(&"sfx_occ", "AudioEffectLowPassFilter") and _send(&"sfx_occ") == "sfx"
		and _has_fx(&"Master", "AudioEffectCompressor") and _has_fx(&"Master", "AudioEffectHardLimiter"))
	ok("... every send points left (a reverb bus stands before sfx)", AudioServer.get_bus_index(&"rev_cave") < AudioServer.get_bus_index(&"sfx"))
	ok("ensure() a second time changes nothing", Buses.ensure() == 0)
	AudioServer.remove_bus_effect(AudioServer.get_bus_index(&"rev_cave"), 0)
	ok("... and repairs a bus that lost its effect", not _has_fx(&"rev_cave", "AudioEffectReverb") and Buses.ensure() == 1 and _has_fx(&"rev_cave", "AudioEffectReverb"))
	ok("bus names resolve: sfx, the cues' amb, and an unknown one to Master", Buses.resolve("sfx") == &"sfx" and Buses.resolve("amb") == &"ambience"
		and Buses.resolve("nope") == &"Master")

	# ---- 2. dynamic mixing
	host.call("duck_bus", "music", 0.4, 0.5)
	_ticks(1, 0.25)
	var mid := Buses.gain(&"music")
	_ticks(3, 0.25)
	var low := Buses.gain(&"music")
	host.call("duck_bus", "music", 1.0, 0.5)
	_ticks(4, 0.25)
	ok("a duck lowers the music bus over its fade and restores it", mid < 0.95 and mid > 0.45 and absf(low - 0.4) < 0.01 and absf(Buses.gain(&"music") - 1.0) < 0.01,
		"mid %.2f low %.2f back %.2f" % [mid, low, Buses.gain(&"music")])
	host.call("apply_music_command", {"type": "duck_bus", "bus": "ambience", "targetGain": 0.6, "fadeTime": 0.5})
	_ticks(4, 0.25)
	var amb_low := Buses.gain(&"ambience")
	host.call("apply_music_command", {"type": "duck_bus", "bus": "ambience", "targetGain": 1.0, "fadeTime": 0.5})
	_ticks(4, 0.25)
	ok("KMusic's duck_bus command does the same to ambience", absf(amb_low - 0.6) < 0.01 and absf(Buses.gain(&"ambience") - 1.0) < 0.01, "%.2f" % amb_low)
	host.call("duck_bus", "no_such_bus", 0.1, 0.1)
	_ticks(2, 0.25)
	ok("negative: a duck on a bus that does not exist leaves Master alone", absf(Buses.gain(&"Master") - 1.0) < 0.001)

	# ---- 3. the soundscape director
	host.call("set_time", 12.0)
	host.call("set_weather", {"rain": 0.0, "wind": 1.0, "fog": 0.0})
	host.call("set_place", "zone.erehwon.lake")
	_ticks(2, 0.25)
	var noon: Array = host.call("active_layer_keys")
	var want := []
	var scapes: Dictionary = host.get("scapes")
	for t: Dictionary in KSoundscape.blend(scapes, {"erehwon-lake": 1.0}, 12.0, {"rain": 0.0, "wind": 1.0, "fog": 0.0})["tracks"]:
		if t["track"]["mode"] == "bed":
			want.append("erehwon-lake/" + String(t["track"]["id"]))
	want.sort()
	ok("the lake at noon, dry: the beds KSoundscape.blend gives (water and air; no rain, no night shore)",
		noon == want and noon.has("erehwon-lake/lap") and noon.has("erehwon-lake/air") and not noon.has("erehwon-lake/rain") and not noon.has("erehwon-lake/night-shore"), str(noon))
	ok("... and its event tracks are being called (moorings by day, no owl)", (host.call("active_callers") as Array).has("erehwon-lake/moorings")
		and not (host.call("active_callers") as Array).has("erehwon-lake/owl"), str(host.call("active_callers")))
	host.call("set_time", 23.0)
	host.call("set_weather", {"rain": 0.8, "wind": 1.0, "fog": 0.0})
	_ticks(2, 0.25)
	var night: Array = host.call("active_layer_keys")
	ok("the lake at 23h in rain: rain and the night shore come in", night.has("erehwon-lake/rain") and night.has("erehwon-lake/night-shore") and night != noon, str(night))
	var lay: Array = host.call("active_layers")
	var air := lay.filter(func(l: Dictionary) -> bool: return l["key"] == "erehwon-lake/air")
	var lap := lay.filter(func(l: Dictionary) -> bool: return l["key"] == "erehwon-lake/lap")
	ok("a wind bed plays a stand-in; the water bed, with nothing to stand for it, is silent", air.size() == 1 and bool(air[0]["stand_in"]) and not bool(air[0]["silent"])
		and lap.size() == 1 and bool(lap[0]["silent"]))
	_ticks(8, 0.25)
	var g_before := float((host.call("active_layers") as Array).filter(func(l: Dictionary) -> bool: return l["key"] == "erehwon-lake/air")[0]["gain"])
	host.call("set_place", "zone.nowhere")
	_ticks(2, 0.25)
	var open: Array = host.call("active_layer_keys")
	var fading: Dictionary = (host.get("_layers") as Dictionary).get("erehwon-lake/air", {})
	ok("negative: an unknown place is the open country (its wind and rain beds only), and the lake fades out, not cuts",
		open.has("host-open/air") and open.has("host-open/rain") and not open.has("erehwon-lake/air")
		and not fading.is_empty() and float(fading["gain"]) > 0.0 and float(fading["gain"]) < g_before, str(open))
	_ticks(20, 0.25)
	ok("... and is gone once faded", not (host.get("_layers") as Dictionary).has("erehwon-lake/air"))

	var got_signals := []
	host.connect(&"soundscape_signal", func(_sc: String, id: String, _cue: String, strokes: int) -> void: got_signals.append([id, strokes]))
	host.call("set_place", "xanadu.erehwon.city")
	host.call("set_time", 11.95)
	_ticks(1, 0.25)
	host.call("set_time", 12.02)
	_ticks(1, 0.25)
	var at_noon := got_signals.duplicate()
	host.call("set_time", 18.5)
	_ticks(1, 0.25)
	ok("the city's noon signal fires as the hour passes 12 (three strokes); a jump of the clock past dusk fires nothing",
		at_noon == [["noon", 3]] and got_signals.size() == 1, str(got_signals))
	host.call("set_place", "")
	_ticks(1, 0.25)

	# ---- 4. thunder
	var v0 := int(host.get("voices_started"))
	wx_a.emit_signal(&"thunder", 1200.0, 0.8)
	var lt: Dictionary = host.get("last_thunder")
	ok("a WeatherVolumes' thunder signal plays a voice (found in the tree at start)", int(host.get("thunders_heard")) == 1 and bool(lt.get("voice", false))
		and int(host.get("voices_started")) == v0 + 1 and bool(lt.get("stand_in", false)), str(lt))
	var near_gain := float(lt["gain"])
	wx_b = _weather_node()
	root.add_child(wx_b)
	wx_b.emit_signal(&"thunder", 6000.0, 0.8)
	lt = host.get("last_thunder")
	ok("... one added later is found too, and far thunder is quieter", int(host.get("thunders_heard")) == 2 and float(lt["gain"]) < near_gain,
		"%.3f < %.3f" % [float(lt["gain"]), near_gain])
	ok("negative: a node with no thunder signal is not bound", not bool(host.call("bind_weather", cam)) and not bool(host.call("bind_weather", wx_a)))

	# ---- 5. footsteps
	ok("surface lookup: paving, planks, sand, snow, gravel, earth by their material keys", Foot.surface_of("paving.cobble") == "stone" and Foot.surface_of("wood.plank") == "wood"
		and Foot.surface_of("ground.park_sand") == "sand" and Foot.surface_of("snow") == "snow" and Foot.surface_of("ground.gravel042") == "sand"
		and Foot.surface_of("earth") == "dirt" and Foot.surface_of("roof.scale.slate") == "stone")
	ok("negative: an unknown key falls back to dirt, and is known to be unknown", Foot.surface_of("xyzzy.plugh") == "dirt" and not Foot.is_known("xyzzy.plugh")
		and Foot.is_known("paving.cobble") and Foot.surface_of(null) == "dirt")
	ok("the open world's ground sample: paving and bare rock are stone, snow cover is snow", Foot.surface_from_ground({"pave": 0.9, "rock": 0.0}) == "stone"
		and Foot.surface_from_ground({"pave": 0.0, "rock": 0.8}) == "stone" and Foot.surface_from_ground({"pave": 0.0, "rock": 0.1}, 0.9) == "snow"
		and Foot.surface_from_ground({"pave": 0.0, "rock": 0.1}) == "dirt")
	var stone_takes: Array = Foot.clips_for("stone", host.call("cue_clips", "sfx.foot.step"))
	ok("the step cue's takes by surface (events.json names them)", stone_takes.size() >= 3 and stone_takes.all(func(c: String) -> bool: return c.begins_with("fs-521590-"))
		and not Foot.clips_for("wood", host.call("cue_clips", "sfx.foot.step")).is_empty(), str(stone_takes.size()))
	var st: Dictionary = host.call("footstep", Vector3(1.0, 0.0, 1.0), "paving.cobble", 1.0)
	ok("a footstep on paving plays a stone take (its stand-in here)", bool(st.get("played", false)) and st.get("surface") == "stone"
		and String(st.get("clip", "")).begins_with("fs-521590-") and bool(st.get("stand_in", false)), str(st))
	var heavy: Dictionary = host.call("footstep", Vector3(1.0, 0.0, 1.0), "wood.plank", 2.0)
	ok("... a heavier walker is louder and lower", float(heavy["gain"]) > float(st["gain"]) and float(heavy["pitch"]) < float(st["pitch"]) and heavy["surface"] == "wood")
	ok("negative: a step out of earshot plays nothing", (host.call("footstep", Vector3(500.0, 0.0, 0.0), "paving.cobble", 1.0) as Dictionary).is_empty())
	var times := PackedFloat32Array()
	var ys := PackedFloat32Array()
	for i in 121:
		times.append(i / 60.0)
		ys.append(0.08 + 0.08 * cos(TAU * (i / 60.0)))
	var plants := Foot.plants_from_heights(times, ys)
	ok("foot plants off a foot's height curve: two strides, two plants (a flat curve gives none)", plants.size() == 2 and absf(plants[0] - 0.5) < 0.2 and absf(plants[1] - 1.5) < 0.2
		and Foot.plants_from_heights(times, PackedFloat32Array([0.1, 0.1, 0.1])).is_empty(), str(plants))

	# ---- 6. clips: missing ones logged once, stand-ins
	clips.call("resolve", "fs-446753", "sfx.weather.thunder")
	var n_missing := (host.call("missing_clips") as Array).size()
	var r1: Dictionary = clips.call("resolve", "fs-446753", "sfx.weather.thunder")
	var uses1 := int((clips.get("missing") as Dictionary)["fs-446753"]["uses"])
	var r2: Dictionary = clips.call("resolve", "fs-446753", "sfx.weather.thunder")
	ok("a missing clip is listed once however often it is asked for, and uses its stand-in", (host.call("missing_clips") as Array).size() == n_missing
		and int((clips.get("missing") as Dictionary)["fs-446753"]["uses"]) == uses1 + 1 and r1["stream"] is AudioStreamWAV and r1["stream"] == r2["stream"]
		and bool(r1["stand_in"]) and r1["family"] == "thunder")
	var crowd: Dictionary = clips.call("resolve", "fs-244107", "crowd The crowd in the bazaar rows")
	ok("a family noise cannot stand for (a crowd) is silent, and listed as silent", crowd["stream"] == null and not bool(crowd["stand_in"])
		and (host.call("silent_clips") as Array).any(func(m: Dictionary) -> bool: return m["clip"] == "fs-244107"))
	ok("negative: a rainforest pad is not rain, a window is not wind; music never gets a stand-in", Clips.family_of("pixabay-rainforest-33441") == ""
		and Clips.family_of("window-shutter") == "" and Clips.family_of("mixkit-wind-blowing-ambience-2658") == "wind"
		and (clips.call("resolve", "pixabay-wind-savannah-74120", "music", true, 0, false) as Dictionary)["stream"] == null)
	ok("the stand-ins: loops loop, every family renders, an unknown family gives nothing", Synth.stream("rain").loop_mode == AudioStreamWAV.LOOP_FORWARD
		and Synth.stream("thunder").loop_mode == AudioStreamWAV.LOOP_DISABLED and Synth.stream("fire") != null and Synth.stream("step.snow", 1) != null
		and Synth.stream("crowd") == null)

	# ---- 7. rooms
	host.call("set_room", "vault")
	var s_vault := _send(&"sfx") == "rev_vault" and _send(&"voice") == "rev_vault"
	host.call("set_room", "")
	ok("a room change switches the sfx and voice sends to its reverb, and back to Master in the open", s_vault and _send(&"sfx") == "Master" and _send(&"voice") == "Master")
	host.call("set_room", "barn")
	ok("negative: an unknown room kind is the open air", _send(&"sfx") == "Master" and String(host.call("room")) == "")
	var z := Zone.make("cave", Vector3(10.0, 6.0, 10.0))
	root.add_child(z)
	z.global_position = Vector3(100.0, 0.0, 0.0)
	_ticks(2, 0.25)
	var out_first := String(host.call("room")) == ""
	cam.global_position = Vector3(101.0, 1.0, 0.0)
	_ticks(2, 0.25)
	var inside := String(host.call("room")) == "cave" and _send(&"sfx") == "rev_cave"
	cam.global_position = Vector3.ZERO
	_ticks(2, 0.25)
	ok("a room zone: the listener walking in takes its reverb, walking out drops it", out_first and inside and String(host.call("room")) == "" and _send(&"sfx") == "Master")
	z.queue_free()

	# ---- 8. the music director through the host
	host.set("music_on", true)
	host.set("combat_intensity", 1)
	_ticks(3, 0.25)
	var mus: Array = host.call("active_music")
	_ticks(4, 0.25)
	ok("a fight starts the combat beat's percussion and ducks ambience", mus.has("cbt:percussion") and not mus.has("cbt:lead") and Buses.gain(&"ambience") < 0.6,
		"%s amb %.2f" % [str(mus), Buses.gain(&"ambience")])
	host.set("combat_intensity", 2)
	_ticks(3, 0.25)
	ok("... escalation adds bass and lead; no ambient piece without a biome fed", (host.call("active_music") as Array).has("cbt:lead")
		and not (host.call("active_music") as Array).any(func(k: String) -> bool: return k.begins_with("amb:")), str(host.call("active_music")))
	host.set("combat_intensity", 0)
	host.set("music_on", false)

	# ---- 9. fire, and the occlusion set-up (checked over the next physics ticks)
	host.call("set_fire", "t", Vector3(3.0, 0.0, 0.0), 9)
	var had_fire := (host.get("_emitters") as Dictionary).has("fire:t")
	host.call("set_fire", "t", Vector3(3.0, 0.0, 0.0), 0)
	ok("a fire crackles by its cell count and stops at none", had_fire and not (host.get("_emitters") as Dictionary).has("fire:t"))
	emitter = host.call("add_emitter", null, "mixkit-wind-blowing-ambience-2658", {"pos": Vector3(0.0, 0.0, -20.0)})
	ok("an emitter of a missing clip plays its stand-in on sfx", emitter != null and emitter.bus == Buses.SFX)
	wall = StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8.0, 8.0, 0.5)
	cs.shape = box
	wall.add_child(cs)
	root.add_child(wall)
	wall.global_position = Vector3(0.0, 0.0, -10.0)
