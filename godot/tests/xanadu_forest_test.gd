extends SceneTree
## The Xanadu sphere's far forest and tree line, headless (xanadu_open.gd ground_look, esper/es_ground.gdshader forest_far):
##   & <godot> --headless --path godot --script res://tests/xanadu_forest_test.gd '--' --drawn --no-flora --no-grass --no-life
## Each check has a negative. The look (the canopy, the line's edge) is judged on GPU shots on the RTX lane, not here.
##   - the tree line from the site's climate: tm at the datum carried up by the lapse rate to 6.4 C (negative: no climate, no line);
##   - the ground material takes it, the far forest on (negative: the default material has neither);
##   - Abora's flanks thinned round its centre, and its rim under the line (negative: the line's own height is not under it);
##   - the noise fields keyed to the scene frame: noise_off follows the origin through a jump (negative: a stale offset is caught).

var XO: GDScript = null             # xanadu_open.gd, loaded once the autoloads stand (a preload compiles before them)
var scene: Node3D = null
var fails := 0
var passes := 0
var frame := 0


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


func _process(_dt: float) -> bool:
	frame += 1
	if frame == 20:
		XO = scene.get_script()
		var region: RefCounted = scene.get("region")
		var meta: Dictionary = region.get("meta")
		var clim: Dictionary = meta.get("climate", {})
		var want := float(meta.get("datum_m", -512.0)) + (float(clim.get("tm", 0.0)) - 6.4) / (float(clim.get("lapse_c_per_km", 6.5)) / 1000.0)
		var tl := float(XO.call("tree_line_m", meta))
		ok("the tree line from the site's climate (%.0f m above sea level; tm %.1f C at %.0f m)" % [tl, float(clim.get("tm", 0.0)), float(meta.get("datum_m", -512.0))],
			clim.has("tm") and absf(tl - want) < 0.5 and tl > 0.0 and tl < 5000.0)
		ok("  negative: no climate, no line", float(XO.call("tree_line_m", {})) > 90000.0)
		var mg: ShaderMaterial = region.get("mat_ground")
		ok("the ground takes the line and the far forest", absf(float(mg.get_shader_parameter("tree_line")) - tl) < 0.5 and float(mg.get_shader_parameter("forest_far")) > 0.5)
		# the headless renderer gives no uniform defaults back: read them from the shader's text
		var code := mg.shader.code
		ok("  negative: the shader's defaults draw no forest and no line (every other scene)",
			code.contains("uniform float forest_far = 0.0;") and code.contains("uniform float tree_line = 99999.0;"))
		ok("the line sits between the warm valley and the snow (%.0f m, seasonal snow %.0f m)" % [tl, float(clim.get("snowline_m", 0.0))],
			tl > float(meta.get("datum_m", -512.0)) + 1000.0 and tl < float(clim.get("snowline_m", 99999.0)))
		var ab: Dictionary = (region.get("idx") as Dictionary).get("abora", {})
		var thin: Vector3 = mg.get_shader_parameter("forest_thin")
		var ac: Vector2 = region.call("sphere_to_scene", float((ab["centre"] as Array)[0]), float((ab["centre"] as Array)[1]))
		ok("Abora's flanks thinned round its centre (r %.0f m)" % thin.z, thin.z > 1000.0 and Vector2(thin.x, thin.y).distance_to(ac) < 1.0)
		var rim := float(ab.get("rim_mean", 0.0))
		ok("Abora's rim (%.0f m) stands under the tree line, %.0f m below it" % [rim, tl - rim], rim > 0.0 and rim < tl)
		var snow_m := float(clim.get("snowline_m", 99999.0))
		ok("  negative: the snow line (%.0f m) is caught above it" % snow_m, not (snow_m < tl))
		# the noise offset follows the origin
		scene.call("jump_to", 6000.0, -4000.0, 50.0, false)
	elif frame == 24:
		var region: RefCounted = scene.get("region")
		var mg: ShaderMaterial = region.get("mat_ground")
		var o: Vector2 = region.get("origin")
		var no: Vector2 = mg.get_shader_parameter("noise_off")
		ok("the noise fields follow the origin through a jump (%s)" % str(o), no.distance_to(o) < 0.01 and o.length() > 1.0, str(no))
		ok("  negative: the offset before the jump is stale", no.distance_to(Vector2.ZERO) > 1.0)
		print("%d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false
