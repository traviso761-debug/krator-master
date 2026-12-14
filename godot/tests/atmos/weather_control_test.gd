# The weather toggle and the full weather (krator/weather_control.gd, krator/weather_volumes.gd, the forced kinds in
# krator/atmos_wx_host.gd, xanadu/xa_weather_climate.gd; 2026-12-14). Headless: the logic and the wiring, not the look (the
# GPU shots are tests/atmos/weather_shots.gd's).
#   godot --headless --path godot --script res://tests/atmos/weather_control_test.gd      exits 0 when every check passes
# Negative-paired where a check could pass by doing nothing: the climate gate offers snow on a tundra and not in a rainforest;
# off puts back what a weather changed, after the weather changed it.
extends SceneTree

const WCtl := preload("res://krator/weather_control.gd")
const Volumes := preload("res://krator/weather_volumes.gd")
const XaClimate := preload("res://xanadu/xa_weather_climate.gd")
const SkyScript := preload("res://krator/sky.gd")

## ATMOS.boltPath(seed, [10, 1600, -20], [10, 0, -20]) from the page (node, fx/89-atmos-fx-lightning.js): the count, and
## segments 0, 5 and the last
const BOLT_GOLD := [
	[12345, 196, [[10, 1600, -20], [71.601564, 1589.33957, 21.276172], 2.6, 0], [[152.506308, 1480.573141, 23.614416], [175.77392, 1437.827515, 21.155538], 2.488281, 0], [[48.267036, 23.492262, 16.558495], [10, 0, -20], 1.192344, 0]],
	[0, 220, [[10, 1600, -20], [17.338159, 1562.332209, -52.471417], 2.6, 0], [[86.278612, 1438.239348, 25.400707], [206.645786, 1366.414958, 88.1484], 1.129781, 1], [[9.346549, 18.427388, -27.19354], [10, 0, -20], 1.192344, 0]],
	[987654321, 200, [[10, 1600, -20], [16.382675, 1583.459986, -24.437921], 2.6, 0], [[53.736443, 1548.445779, 61.362511], [52.840995, 1529.457374, 68.738961], 1.049344, 1], [[11.605795, 20.026178, -51.725128], [10, 0, -20], 1.192344, 0]],
]

var fails := 0
var passes := 0
var frame := 0
var phase := 0
var scene: Node3D
var cam: Camera3D
var sky: Node
var ctl: Node
var _saved_vf := false


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _v(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _init() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/atmos/wxcells.json"))
	# ---- the climate of a place
	var af := WCtl.climate_for("matronscoast", {"name": "Strand", "summary": "a strand (+4 m, 1.55 atm, Af)"}, "", doc)
	var et := WCtl.climate_for("leucoxene", {"name": "Fell", "summary": "fellfield (0.82 atm, ET)"}, "", doc)
	var bw := WCtl.climate_for("greatchasm", {"name": "Floor", "summary": "the floor, BWk"}, "", doc)
	var vol := WCtl.climate_for("rheolith", {"name": "Pahoehoe", "summary": "the lava field"}, "a volcanic plain of lava and tephra", doc)
	var cr := WCtl.climate_for("xanadu", {"name": "Floor", "summary": "no code here"}, "", doc)
	var al := WCtl.climate_for("bowl-sedesert", {}, "", doc)
	ok("a station's own Koppen code is its climate", str(af["source"]).contains("Af") and float(af["axes"]["warmth"]) > 0.7 and float(af["axes"]["aridity"]) < 0.2, str(af))
	ok("its air from its own pressure (1.55 atm: dense)", float(af["axes"]["pressure"]) == 1.6 and float(et["axes"]["pressure"]) == 0.6)
	ok("a tundra code is cold, a desert code dry, a lava field's words ash", bool(et["climate"].get("cold", false)) and bool(bw["climate"].get("dry", false)) and bool(vol["climate"].get("ash", false)))
	ok("no code: the biome's kits/crops axes (ATMOS.wxAxesFromCrops's, exported)", str(cr["source"]) == "kits/crops xanadu" and is_equal_approx(float(cr["axes"]["warmth"]), float(doc["biomes"]["xanadu"]["warmth"])))
	ok("a testbed id the crops kit names otherwise goes by its alias", str(al["source"]) == "kits/crops sedesert")
	# every testbed biome and station gets a climate, and every one offers live and clear
	var C = load("res://krator/atmos_cells.gd").new(doc["preset"], doc["wind_base"])
	var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/biome-testbed/manifest.json"))
	var n_st := 0
	var n_ok := 0
	var by_src := {"station": 0, "crops": 0, "biome": 0, "words": 0}
	var snow_in := []
	for b in man["biomes"]:
		for s in b["stations"]:
			n_st += 1
			var c := WCtl.climate_for(str(b["id"]), s, str(b.get("region_note", "")), doc)
			var w: Dictionary = C.weights(c["climate"], c["axes"])
			var m := WCtl.modes_for(w, true, true)
			if m.has("live") and m.has("clear") and m.size() >= 4 and not (c["axes"] as Dictionary).is_empty():
				n_ok += 1
			var src := str(c["source"])
			by_src["station" if src.begins_with("station") else ("crops" if src.begins_with("kits/crops") else ("biome" if src.begins_with("biome") else "words"))] += 1
			if m.has("snow") and not snow_in.has(str(b["id"])):
				snow_in.append(str(b["id"]))
	ok("every testbed station has a climate and at least two weathers beside live and clear", n_ok == n_st, "%d of %d stations; by source %s" % [n_ok, n_st, str(by_src)])
	ok("snow is offered only where the climate is cold enough", snow_in.size() > 3 and snow_in.size() < 60, "%d biomes: %s" % [snow_in.size(), ", ".join(snow_in.slice(0, 12))])
	# NEGATIVE PAIR: the gate
	var w_af: Dictionary = C.weights(af["climate"], af["axes"])
	var w_et: Dictionary = C.weights(et["climate"], et["axes"])
	ok("the gate: a rainforest offers rain and no snow; a tundra offers snow", WCtl.modes_for(w_af, true, true).has("rain") and not WCtl.modes_for(w_af, true, true).has("snow") and WCtl.modes_for(w_et, true, true).has("snow"),
		"%s / %s" % [str(WCtl.modes_for(w_af, true, true)), str(WCtl.modes_for(w_et, true, true))])
	# ---- the bolt, the page's line for line
	var bb := 0
	for g in BOLT_GOLD:
		var segs: Array = Volumes.bolt_path(int(g[0]), Vector3(10, 1600, -20), Vector3(10, 0, -20))
		if segs.size() != int(g[1]):
			bb += 1
			print("  seed %d: %d segments, want %d" % [g[0], segs.size(), g[1]])
			continue
		for pair in [[0, g[2]], [5, g[3]], [segs.size() - 1, g[4]]]:
			var s: Dictionary = segs[pair[0]]
			var want: Array = pair[1]
			if (s["a"] as Vector3).distance_to(_v(want[0])) > 1e-3 or (s["b"] as Vector3).distance_to(_v(want[1])) > 1e-3 or absf(float(s["w"]) - float(want[2])) > 1e-5 or int(s["level"]) != int(want[3]):
				bb += 1
				print("  seed %d segment %d: %s want %s" % [g[0], pair[0], str(s), str(want)])
	ok("ATMOS.boltPath in GDScript matches the page's (three seeds, a zero seed is 1; to Vector3's float32, 1 mm)", bb == 0)
	# ---- the veil's numbers
	ok("the veil: thickest in fog, none in clear air", is_equal_approx(Volumes.veil_density({"fog": 1.0}), 0.032) and Volumes.veil_density({}) == 0.0)
	var dc := Volumes.veil_albedo({"dust": 1.0})
	ok("the veil: dust is ochre, ash grey", dc.r > dc.b + 0.2 and absf(Volumes.veil_albedo({"ash": 1.0}).r - Volumes.veil_albedo({"ash": 1.0}).b) < 0.05)
	# ---- the forced kinds (the cells' host)
	var H = load("res://krator/atmos_wx_host.gd").new()
	H.P = doc["preset"]
	var f: Dictionary = {}
	for i in 12:
		f = H.forced_step("snow", 0.5)
	ok("a forced snow eases to the preset's snow row (snow 1, fog 0.3, no rain)", float(f["snow"]) > 0.95 and absf(float(f["fog"]) - 0.3) < 0.02 and float(f["rain"]) < 0.01 and float(f["wet"]) > 0.3, str(f))
	H.free()
	# ---- Greater Xanadu's climate under the eye
	var X = XaClimate.new()
	ok("the sphere's rain bake loads", bool(X.load_data()))
	var M: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/xanadu-sphere/meta.json"))
	var subs := {}
	for s2 in M["subregions"]:
		subs[str(s2["id"])] = s2["center_px"]
	var at := func(px: Array, gh: float) -> Dictionary:
		return X.climate_at((float(px[0]) - 960.0) * 2000.0, (float(px[1]) - 1540.0) * 2000.0, gh, 26.9, -512.0)
	var catch_c: Dictionary = at.call(subs.get("the_catch", [1018, 1440]), 1200.0)
	var gihon_c: Dictionary = at.call(subs.get("gihon_basin", [948, 1598]), -700.0)
	var nail_c: Dictionary = at.call([1039, 1496], 5880.0)
	ok("the Catch's floor is dry (dust), Gihon's basin wet, the Nail's summit cold (snow)",
		bool(catch_c["climate"].get("dry", false)) and float(gihon_c["axes"]["aridity"]) < 0.35 and bool(nail_c["climate"].get("cold", false)),
		"%s | %s | %s" % [catch_c["source"], gihon_c["source"], nail_c["source"]])
	ok("a climate move is seen by the step, a small one is not", WCtl.climate_moved(catch_c, gihon_c) and not WCtl.climate_moved(gihon_c, gihon_c))
	# ---- the live wiring: a scene with a sky, a camera and the toggle
	scene = Node3D.new()
	root.add_child(scene)
	cam = Camera3D.new()
	scene.add_child(cam)
	cam.position = Vector3(0, 30, 0)
	cam.current = true
	sky = SkyScript.new()
	scene.add_child(sky)


func _process(_dt: float) -> bool:
	frame += 1
	var A := root.get_node_or_null("/root/Atmos")
	match phase:
		0:
			if frame < 3:
				return false
			_saved_vf = sky.env.volumetric_fog_enabled
			sky.weather = {"grey": 0.0, "marker": 1}
			ctl = WCtl.make({"sky": sky, "cam": cam, "env": sky.env, "ui_parent": null, "biome": "leucoxene",
				"station": {"summary": "fellfield (0.82 atm, ET)"}, "mode": "off", "seed": 7})
			scene.add_child(ctl)
			phase = 1
			frame = 0
		1:
			if frame < 2:
				return false
			ok("off by default: no weather, no cells, nothing drawn", A != null and not bool(A.get("weather_on")) and ctl.get("wx") == null and not (ctl.get("volumes") as Node3D).visible)
			ctl.call("set_mode", "rain")
			phase = 2
			frame = 0
		2:
			if frame < 30:
				return false
			var a: Dictionary = (ctl.get("volumes") as Node).call("amounts")
			var V: Node = ctl.get("volumes")
			ok("rain: the cells' host is made, the autoload rains, the box emits", ctl.get("wx") != null and bool(A.get("weather_on")) and float(a["rain"]) > 0.0 and (V.get("rain") as GPUParticles3D).emitting, str(a))
			ok("rain: drops stop on what is over the ground and splash (high tier)", (V.get("rain") as GPUParticles3D).sub_emitter != NodePath("") and ((V.get("rain") as GPUParticles3D).process_material as ParticleProcessMaterial).collision_mode == ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT)
			ok("rain: the sky greys and clouds over", float((sky.weather as Dictionary).get("cover", 0.0)) > 0.5)
			var vf_on: bool = sky.env.volumetric_fog_enabled
			ok("a weather turns the scene's volumetric fog on (Forward+ only) at no global density", (vf_on and is_zero_approx(sky.env.volumetric_fog_density)) or RenderingServer.get_current_rendering_method() != "forward_plus",
				"renderer %s" % RenderingServer.get_current_rendering_method())
			ctl.call("set_mode", "snow")
			phase = 3
			frame = 0
		3:
			if frame < 4:
				return false
			var W: Dictionary = A.get("W")
			ok("snow (a forced kind): the autoload goes live on the host's eased row", str(W.get("mode")) == "live" and W.get("live") is Dictionary and str(ctl.get("mode")) == "snow")
			# the shafts: live, at a time a precipitating cell stands near
			ctl.call("set_mode", "live")
			var wx: Node = ctl.get("wx")
			var C: RefCounted = wx.get("C")
			var S: Dictionary = wx.get("S")
			var t_found := -1.0
			for k in 400:
				var tt := float(k) * 60.0
				if not (C.call("shafts", S, 0.0, 0.0, tt) as Array).is_empty():
					t_found = tt
					break
			var V: Node = ctl.get("volumes")
			if t_found >= 0.0:
				V.call("_draw_shafts", t_found, cam.global_position)
			var mm: MultiMesh = (V.get("shafts") as MultiMeshInstance3D).multimesh
			ok("live: the cells' rain shafts are drawn as a MultiMesh, each from the ground to the cloud base", t_found >= 0.0 and mm.visible_instance_count > 0 and mm.visible_instance_count == (V.get("last_shafts") as Array).size() and is_equal_approx(float(V.get("last_shafts")[0]["top"]) - float(V.get("last_shafts")[0]["base"]), float(V.get("cloud_base"))),
				"t %.0f s, %d shafts" % [t_found, mm.visible_instance_count])
			# a strike: the bolt, the flash, the thunder queued
			V.call("strike_at", 900.0, 400.0, 12345, 1.0, false)
			ok("a strike draws the page's bolt and queues its thunder", (V.get("bolt") as MeshInstance3D).mesh != null and (V.get("_thunders") as Array).size() == 1 and float(A.get("flash")) >= 0.0)
			ctl.call("set_mode", "off")
			phase = 4
			frame = 0
		4:
			if frame < 3:
				return false
			ok("off puts it back: no weather, no rain, the cells' host gone, the box hidden", not bool(A.get("weather_on")) and is_zero_approx(float(A.get("rain"))) and ctl.get("wx") == null and not (ctl.get("volumes") as Node3D).visible)
			ok("off puts back the sky's own weather and the volumetric fog as found", int((sky.weather as Dictionary).get("marker", 0)) == 1 and sky.env.volumetric_fog_enabled == _saved_vf)
			# the N key steps through the climate's modes; Shift+N through every one (tundra: snow is in both)
			var ev := InputEventKey.new()
			ev.keycode = KEY_N
			ev.pressed = true
			var seen := []
			for i in 12:
				ctl.call("handle_input", ev)
				seen.append(str(ctl.get("mode")))
			ok("N steps through the climate's modes and comes round", seen.has("live") and seen.has("snow") and seen.has("off"), str(seen.slice(0, 9)))
			ctl.call("set_mode", "off")
			phase = 5
		5:
			print("weather_control_test: %d passed, %d failed" % [passes, fails])
			quit(1 if fails > 0 else 0)
			return true
	return false
