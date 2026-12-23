extends SceneTree
## The Xanadu sphere's wind and weather, headless (xanadu_open.gd; 01-FLORA-AIR-PLAN.md P3):
##   & <godot> --headless --path godot --script res://tests/xanadu_air_test.gd '--' --drawn --no-flora --no-grass
## Each check has a negative.
##   - one wind: the Atmos autoload's base wind is the weather cells' (the clouds' drift; negative: the autoload's default differs);
##   - the lakes take the wind: their breakup on, the chop growing with the wind (negative: no wind, the calm's chop);
##   - a named weather (--weather=rain): the autoload steps to rain, the sky greys and clouds over (negative: clear holds dry).
## Looks are judged on GPU shots on the RTX lane, not here.

var scene: Node3D = null
var fails := 0
var passes := 0
var lakes40: Array = []             # the lakes standing at frame 40
var frame := 0
var stage := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	if not FileAccess.file_exists("res://data/xanadu-drawn/index.json"):
		ok("the drawn bake is present", false)
		quit(1)
		return
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _lake_mats() -> Array:
	var out: Array = []
	var wr: Node = scene.get("water_root")
	for n: Node in wr.find_children("*", "MeshInstance3D", true, false):
		var m := (n as MeshInstance3D).material_override as ShaderMaterial
		if m != null and m.shader != null and m.shader.resource_path.ends_with("water_still.gdshader"):
			out.append(m)
	return out


func _process(_dt: float) -> bool:
	frame += 1
	var A: Node = root.get_node_or_null("Atmos")
	var wx: Node = scene.get("wx")
	if stage == 0 and frame == 40:
		# the clouds drift (the cells' system wind, S.vx and S.vz) along the wind the grass, the crowns and the lakes take
		var S: Dictionary = wx.get("S")
		var cv := Vector2(float(S.get("vx", 0.0)), float(S.get("vz", 0.0)))
		var w: Vector2 = A.call("wind_now")
		var base: Array = (A.get("wind") as Dictionary)["base"]
		var bv := Vector2(float(base[0]), float(base[1]))
		ok("one wind: the clouds drift along the autoload's base wind", cv.length() > 0.0 and cv.normalized().dot(bv.normalized()) > 0.95,
			"clouds %s, base %s" % [str(cv), str(bv)])
		ok("  negative: a wind across the drift is caught", not (cv.normalized().dot(bv.orthogonal().normalized()) > 0.95))
		var mats := _lake_mats()
		lakes40 = mats
		var amp := float(mats[0].get_shader_parameter("bk_amp")) if mats.size() > 0 else 0.0
		var want := 0.018 + 0.035 * clampf(w.length(), 0.0, 3.0)
		ok("the chop follows the wind (%.4f at wind %.2f)" % [amp, w.length()], absf(amp - want) < 0.004, "want %.4f" % want)
		ok("  negative: the calm's chop (%.3f) is told from it" % 0.018, absf(amp - 0.018) > 0.01)
		stage = 1
	elif stage == 1 and frame == 56:
		# the lakes stream in for some hundred frames and the wind's pass over them runs every 15 (_wind_water): the lakes
		# standing at frame 40 have all had one by now (a lake with none yet reads null)
		var on := 0
		for m: ShaderMaterial in lakes40:
			if m.get_shader_parameter("bk_on") == true:
				on += 1
		ok("the lakes' breakup is on (%d of %d lakes)" % [on, lakes40.size()], lakes40.size() > 0 and on == lakes40.size())
		wx.set("mode", "rain")
		stage = 2
	elif stage == 2 and frame == 500:
		var W: Dictionary = A.get("W")
		var sw: Dictionary = (scene.get("sky") as Node).get("weather")
		ok("--weather=rain: the autoload rains (%.2f)" % float(W["rain"]), str(W["mode"]) == "rain" and float(W["rain"]) > 0.4,
			"mode %s" % str(W["mode"]))
		ok("  the sky greys and clouds over", float(sw.get("grey", 0.0)) > 0.3 and float(sw.get("cover", 0.0)) > 0.5, str(sw))
		wx.set("mode", "clear")
		stage = 3
	elif stage == 3 and frame == 700:
		var W2: Dictionary = A.get("W")
		ok("  negative: clear holds the eye dry (rain %.2f)" % float(W2["rain"]), str(W2["mode"]) == "live" and float(W2["rain"]) < 0.05)
		print("%d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false
