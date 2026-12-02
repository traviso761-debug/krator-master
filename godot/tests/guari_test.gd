extends SceneTree
## Guari's headless test (biomes/ehighlands/PLAN-PLATEAU.md section 7, G1; Mantis's harness shape, godot/tests/mantis_test.gd):
##   & <godot> --headless --path godot --script res://tests/guari_test.gd
## Stage G1: the data, the scene, the ground (its three rings of megabreccia, the plateau region's float far land, the puna's
## texture set, the climate pass and the season's snowline), the streams' bofedales and the lagunas, the puna's plants round
## the camera (yareta in clusters), no text in the world, and the real walker onto a bofedal. Stage G6a: the town (every laid
## piece drawn in chunks, volumetric shapes only) and the real walker in from the south road's end along the avenue, across the
## plaza and up the huaca's ramps into its shrine. Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/guari/ground.json", "res://data/guari/near.bin", "res://data/guari/mid.bin",
	"res://data/guari/near_wet.bin", "res://data/guari/mid_wet.bin", "res://data/guari/wide.bin", "res://data/guari/near_clim.bin",
	"res://data/guari/mid_clim.bin", "res://data/guari/wide_clim.bin", "res://data/ehighlands/height.png", "res://data/ehighlands/height.f32", "res://data/ehighlands/meta.json",
	"res://data/ground_layers/ehighlands/layers.json", "res://data/guari/guari-laid.json", "res://guari.tscn"]
const PUNA := ["savanna_grass", "shear_cushion", "bobby_sedge", "alpine_poppy"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var _phase := 0
var _settle := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("Guari's data, the plateau region, the puna's texture set and the scene are present (python settlements/guari/tools/bake_ground.py; biomes/ehighlands/tools/export_region.py; godot/tools/pack_ground_layers.py --set ehighlands)",
		missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://guari.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_flora()
		_check_no_text()
		_check_life()
		_check_town()
		_start_walk(_town_walk())
	if frame > 3 and _phase == 0:
		_step_walk()
		if _walk_done:
			var br := _bridge_walk()
			if br.is_empty():
				ok("a bridge over the spring's canal to walk", false, "none in the laid records")
				_phase = 10
			else:
				_walk_done = false
				_walk_frames = 0
				_walk_best = INF
				_walk_since = 0
				_walk_tight = 0
				_walk_top = -INF
				_walk_name = "the walker crosses the spring's canal by its bridge where a street meets the north road"
				_start_walk(br)
				_phase = 5
	elif _phase == 5:
		_step_walk()
		if _walk_done:
			var hw := _hamlet_walk()
			if hw.is_empty():
				ok("a hamlet to walk into", false, "none in the laid records")
				_phase = 10
			else:
				_walk_done = false
				_walk_frames = 0
				_walk_best = INF
				_walk_since = 0
				_walk_tight = 9999
				_walk_top = -INF
				_walk_name = "the walker leaves the road and walks into a hamlet by its lane, to its green"
				_start_walk(hw)
				_phase = 6
	elif _phase == 6:
		_step_walk()
		if _walk_done:
			_phase = 10
	elif _phase == 10:
		var bof: Vector3 = scene.call("bofedal_near", 500.0)
		scene.call("_place_walker", bof.x, bof.z)
		_phase = 1
		_settle = 0
	elif _phase == 1:
		_settle += 1
		var w: CharacterBody3D = scene.get("walker")
		w.velocity = Vector3(0, -3.0, 0)
		w.move_and_slide()
		if _settle == 40:
			_check_walker_settled("on the bofedal north of the seat")
			_phase = 2
	elif _phase == 2:
		_waited += 1
		var fa: RefCounted = scene.get("fauna")
		# the sward streams round the eye on workers: the eye came from the town (no grass there), so give it a few seconds
		if (_waited > 600 and (fa == null or bool(fa.call("poll")))) or _waited > 3000:
			_finish()
			return true
	if frame == 15000:
		ok("the test finishes", false, "timed out")
		_finish()
		return true
	return false


func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground's data loads and builds in under 25 s (%d ms, %d chunks)" % [int(m.get("ground_ms", -1)), int((scene.get("stats") as Dictionary).get("ground_chunks", 0))],
		bool(m.get("ground_loaded", false)) and int(m.get("ground_ms", 99999)) < 25000)
	var site: Vector2 = g.get("site_px")
	ok("the frame is Guari's seat (px %s)" % str(site), site.distance_to(Vector2(1095, 911)) < 0.001)
	var seat: float = g.height_at(0.0, 0.0)
	ok("the seat stands on the plateau (%.1f m)" % seat, seat > 3400.0 and seat < 3700.0)
	ok("the far land is the plateau region's, named by ground.json (%s), not the catch-bowl's, read at full precision (%d floats)" % [str(g.get("region_dir")), (g.get("far_f32") as PackedFloat32Array).size()],
		str(g.get("region_dir")) == "res://data/ehighlands/" and g.get("far_img") != null and (g.get("far_f32") as PackedFloat32Array).size() > 1000)
	ok("the wide ring runs the megabreccia to 40 km (%d x %d at %.0f m)" % [int(g.get("n_wide")), int(g.get("n_wide")), float(g.get("c_wide"))],
		int(g.get("n_wide")) > 100 and absf(float(g.get("h_wide")) - 40000.0) < 1.0)
	var far0: float = g.far_at(0.0, 0.0)
	ok("the far land agrees with the bake at the seat (far %.0f m, near %.0f m: the blocks stand off the model's 2 km cells)" % [far0, seat], absf(far0 - seat) < 300.0)
	var top: Vector3 = scene.call("summit_near", 0.0, 0.0, 4000.0)
	ok("the blocks rise round the capital's basin (%.0f m over the seat within 4 km, at %.0f, %.0f)" % [top.y - seat, top.x, top.z], top.y - seat > 250.0)
	# the rings meet: the mid grid against the near one inside the near ring, and the far land against the mid at its edge
	var worst := 0.0
	for k in range(-5, 6):
		var x := 2200.0
		var z := k * 400.0
		worst = maxf(worst, absf(g.call("_near_at", x, z) - g.call("_mid_at", x, z)))
	# the near grid's 4 m cells hold the megabreccia's 50 m knolls and its blocks' edges, which the mid's 32 m cells cannot: a
	# few metres apart inside the near ring (the skirts close the seam at its edge)
	ok("the near and the mid grids agree inside the near ring (worst %.2f m)" % worst, worst < 3.0)
	var bad := 0
	for zi in range(-38, 39, 2):
		for xi in range(-38, 39, 2):
			var h: float = g.height_at(xi * 250.0, zi * 250.0)
			if is_nan(h) or h < 2400.0 or h > 4500.0:
				bad += 1
	ok("no NaN or wild heights on a 500 m lattice over 19 km (%d bad)" % bad, bad == 0)
	var bof: Vector3 = scene.call("bofedal_near", 500.0)
	ok("a bofedal near the seat is wet (%.2f at %.0f, %.0f); the seat is dry (%.2f); no salt crust (%.2f)" % [g.wet_at(bof.x, bof.z), bof.x, bof.z, g.wet_at(0.0, 0.0), g.crust_at(bof.x, bof.z)],
		g.wet_at(bof.x, bof.z) > 0.6 and g.wet_at(0.0, 0.0) < 0.1 and g.crust_at(bof.x, bof.z) < 0.01)
	var lk: Array = g.get("lakes")
	var st: Dictionary = scene.get("stats")
	ok("the lagunas stand in the blocks' hollows (%d in ground.json, %d drawn)" % [lk.size(), int(st.get("lakes", 0))], lk.size() >= 5 and int(st.get("lakes", 0)) == lk.size())
	var sl_n: int = ((g.get("meta") as Dictionary).get("streams_lines", []) as Array).size()
	ok("the streams run as water (%d in ground.json, %d ribbons drawn)" % [sl_n, int(st.get("water_ribbons", 0))], sl_n >= 8 and int(st.get("water_ribbons", 0)) == sl_n)
	var c0: Vector3 = g.call("clim_at", 0.0, 0.0)
	var lits := {}
	for k in range(40):
		lits[int(floor((g.call("clim_at", -9000.0 + k * 450.0, 3000.0) as Vector3).z * 5.0))] = true
	ok("the climate bytes: %d mm and %.1f C at the seat; the rock varies block to block (%d of 5 rocks on a 18 km line)" % [int(c0.x), c0.y, lits.size()],
		c0.x > 300.0 and c0.y > 0.0 and c0.y < 12.0 and lits.size() >= 4)
	var mat: ShaderMaterial = g.get("mat_ground")
	var base: Variant = mat.get_shader_parameter("tex_base_albedo")
	var rock: Variant = mat.get_shader_parameter("tex_rock_albedo")
	ok("the ground wears the puna's set (%s: base %s, rock %s, base tile %.2f m)" % [str(g.get("layers_dir")), str(base != null), str(rock != null), float(mat.get_shader_parameter("tex_base_tile"))],
		str(g.get("layers_dir")) == "res://data/ground_layers/ehighlands/" and base != null and rock != null and absf(float(mat.get_shader_parameter("tex_base_tile")) - 2.2) < 0.01)
	var sl: float = float(mat.get_shader_parameter("snow_line"))
	ok("the climate pass is on, the snowline the season's (%.0f m, ground.json %s)" % [sl, str((g.get("meta") as Dictionary)["climate"].get("snowline_m"))],
		float(mat.get_shader_parameter("climate_on")) > 0.5 and absf(sl - float((g.get("meta") as Dictionary)["climate"]["snowline_m"])) < 1.0)
	var wt: Variant = mat.get_shader_parameter("wet_tint")
	var wc: Variant = mat.get_shader_parameter("wet_color")
	ok("the wet field greens the bofedales (wet tint %s, drawn %.2f toward %s)" % [str(wt), float(mat.get_shader_parameter("wet_mix")), str(wc)],
		wt is Vector3 and (wt as Vector3).y > (wt as Vector3).x and wc is Vector3 and (wc as Vector3).y > (wc as Vector3).x and float(mat.get_shader_parameter("wet_mix")) > 0.5)


func _check_flora() -> void:
	var d: Node3D = scene.get("desert")
	ok("the puna's module is built", d != null and d.get_script() != null and str(d.get_script().resource_path).ends_with("gu_puna.gd"))
	if d == null:
		return
	var t0 := Time.get_ticks_msec()
	# the ring round a point 150 m beyond the nearest bofedal (outside the town): the bog, the open puna and the blocks' faces
	var bof: Vector3 = scene.call("bofedal_near", 500.0)
	var pr := Vector3(bof.x, 0.0, bof.z) * (1.0 + 150.0 / maxf(Vector2(bof.x, bof.z).length(), 1.0))
	d.call("rebuild", Vector3(pr.x, scene.call("height_at", pr.x, pr.z), pr.z))
	var st: Dictionary = d.get("stats")
	ok("the puna's plants round the camera: %d in %d ms (stones %d, outcrops %d)" % [int(st.get("scrub", 0)), Time.get_ticks_msec() - t0, int(st.get("stones", 0)), int(st.get("outcrops", 0))],
		int(st.get("scrub", 0)) > 8000 and int(st.get("outcrops", 0)) > 0)
	# every puna species drawn, and none of the desert's (no tamarisk, aloe, saltbush, broom or thorn on the plateau)
	var fl: Node3D = d.get("flora")
	var buckets: Dictionary = fl.get("_buckets")
	var have := {}
	var desert := 0
	for bid: String in buckets.keys():
		var mmi: MultiMeshInstance3D = buckets[bid]
		if mmi.multimesh.instance_count <= 0:
			continue
		for sp: String in PUNA:
			if bid.begins_with(sp + "_"):
				have[sp] = int(have.get(sp, 0)) + mmi.multimesh.instance_count
		for ds: String in ["tamarisk", "desert_aloe", "saltbush", "broom", "thorn_scrub", "shore_reed"]:
			if bid.begins_with(ds + "_"):
				desert += mmi.multimesh.instance_count
	ok("the puna's species are all drawn (%s) and no desert plant is (%d)" % [str(have), desert], have.size() == PUNA.size() and desert == 0)
	var cn: Dictionary = d.get("counts")
	ok("the yareta grows in clusters (%d round the eye)" % int(cn.get("yareta_clusters", 0)), int(cn.get("yareta_clusters", 0)) > 20)


## the plateau's life and air (the benchmark pass: every Godot port that applies)
func _check_life() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var wx: Node = scene.get("wx")
	ok("the weather cells run (krator/atmos_wx_host.gd: %d map draws, the eye's cover %.2f, fog %.2f, snow %.2f)" % [int((wx.get("stats") as Dictionary).get("map_draws", 0)) if wx != null else 0,
		float((wx.get("live") as Dictionary).get("cover", 0.0)) if wx != null else -1.0, float((wx.get("live") as Dictionary).get("fog", 0.0)) if wx != null else -1.0, float((wx.get("live") as Dictionary).get("snow", 0.0)) if wx != null else -1.0],
		wx != null and int((wx.get("stats") as Dictionary).get("map_draws", 0)) > 0 and (wx.get("live") as Dictionary).has("cover"))
	var box: Variant = wx.get("box") if wx != null else null
	ok("the coverage map is the global atm_wx_map round the camera (atm_wx_box %s)" % str(box), box is Vector4 and (box as Vector4).w > 0.5 and absf((box as Vector4).z - 48000.0) < 1.0)
	var A := root.get_node_or_null("/root/Atmos")
	ok("the Atmos autoload takes the cells' weather (W mode %s)" % (str((A.get("W") as Dictionary).get("mode")) if A != null else "none"), A != null and bool(A.get("weather_on")) and str((A.get("W") as Dictionary).get("mode")) == "live")
	var dk: MeshInstance3D = scene.get("deck")
	ok("the cloud sea is core/atmos's deck at %.0f m, reading the ground and the cells" % (float(dk.get("y")) if dk != null else -1.0),
		dk != null and absf(float(dk.get("y")) - 2400.0) < 1.0 and (dk.get("height_fn") as Callable).is_valid() and (dk.material_override as ShaderMaterial).shader.code.contains("atm_wx_map"))
	var sky_n: Node = scene.get("sky")
	ok("the sky's clouds are the volumes (%s)" % str(sky_n.get("cloud_quality")), str(sky_n.get("cloud_quality")) == "volumes")
	var lf: Node = scene.get("landforms")
	var lc: Dictionary = lf.get("landform_counts") if lf != null else {}
	ok("the megabreccia's landforms (krator/biome_testbed_landforms.gd, breccia: %s)" % str(lc), lf != null and int(lc.get("total", 0)) > 20)
	var sp: Node = scene.get("setpieces")
	ok("the cairn on the summit crag (%d placed)" % ((sp.get("spawned_entries") as Array).size() if sp != null else 0), sp != null and (sp.get("spawned_entries") as Array).size() >= 1)
	ok("the weather's rain, the snow and the air are attached (%s, %s, %s)" % [str(scene.get("weather_fx") != null), str(scene.get("snow_fx") != null), str(scene.get("air") != null)],
		scene.get("weather_fx") != null and scene.get("snow_fx") != null and scene.get("air") != null)
	print("life: grass %d ms, landforms %d ms, fauna %d ms" % [int(m.get("grass_ms", -1)), int(m.get("landforms_ms", -1)), int(m.get("fauna_ms", -1))])


func _check_no_text() -> void:
	var labels := _count_class(scene.get("world_root"), "Label3D")
	ok("no text stands in the world (%d Label3D under the world root)" % labels, labels == 0)


func _check_walker_settled(where: String, tol := 0.6) -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the ground %s (on floor %s, %.2f m over it)" % [where, w.is_on_floor(), w.global_position.y - gy],
		w.is_on_floor() and absf(w.global_position.y - gy) < tol)


func _count_class(n: Node, cls: String) -> int:
	if n == null:
		return 0
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c


var _walk_pts: Array = []
var _walk_i := 0
var _walk_done := false
var _walk_frames := 0


func _start_walk(pts: Array) -> void:
	_walk_pts = pts
	_walk_i = 1
	scene.call("_place_walker", (pts[0] as Vector2).x, (pts[0] as Vector2).y)


## drive the real walker (move_and_slide) along the town walk: in from the south road's end, along the avenue, across the
## plaza, up the huaca's ramps and into its shrine (the climb tighter: the switchbacks turn on narrow terraces)
func _step_walk() -> void:
	if _walk_done:
		return
	_walk_frames += 1
	var w: CharacterBody3D = scene.get("walker")
	var tgt: Vector2 = _walk_pts[_walk_i]
	var p := Vector2(w.global_position.x, w.global_position.z)
	var dist := p.distance_to(tgt)
	if dist < _walk_best - 0.05:
		_walk_best = dist
		_walk_since = 0
	else:
		_walk_since += 1
	if dist < (0.6 if _walk_i >= _walk_tight else 1.5):
		_walk_best = INF
		_walk_since = 0
		_walk_i += 1
		if _walk_i >= _walk_pts.size():
			_walk_done = true
			ok("%s (%.0f m walked, %d frames; at %.1f m%s)" % [_walk_name, _walk_len, _walk_frames, w.global_position.y, (", the top %.1f m" % _walk_top) if _walk_top > -1e9 else ""],
				w.global_position.y > _walk_top - 0.5)
			return
		tgt = _walk_pts[_walk_i]
	if _walk_frames > 12000 or _walk_since > 300:
		_walk_done = true
		var hit := ""
		for ci in range(w.get_slide_collision_count()):
			var kc := w.get_slide_collision(ci)
			var cn: Node = kc.get_collider() as Node
			hit += " | %s/%s at %s n %s" % [str(cn.get_parent().name) if cn != null and cn.get_parent() != null else "?", str(cn.name) if cn != null else "?", str(kc.get_position()), str(kc.get_normal())]
		ok(_walk_name, false, "stuck at %s (waypoint %d of %d: %s)%s" % [str(w.global_position), _walk_i, _walk_pts.size() - 1, str(tgt), hit])
		return
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 5.0, -2.0, d.y * 5.0)
	w.move_and_slide()


var _walk_name := "the walker comes in by the south road, crosses the plaza and climbs the huaca into its shrine"
var _walk_tight := 9999
var _walk_best := INF
var _walk_since := 0
var _walk_len := 0.0
var _walk_top := 0.0
const GuArch := preload("res://guari/gu_arch.gd")
const KBuildRef := preload("res://krator/kbuild.gd")


## the town walk's waypoints: the south road's end, its avenue back to the plaza, the plaza to the huaca's ramp foot, the climb
func _town_walk() -> Array:
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	var road: Dictionary = {}
	for r_v: Variant in (laid.get("roads", []) as Array):
		if str((r_v as Dictionary)["id"]) == "gu.road.south":
			road = r_v
	var av: Array = []
	for w_v: Variant in (laid.get("ways", []) as Array):
		if str((w_v as Dictionary).get("tag", "")) == str(road.get("name", "-")) and str((w_v as Dictionary)["cls"]) == "avenue":
			av = (w_v as Dictionary)["pts"]
	var pts: Array = [Vector2(float(road["x"]), float(road["z"])) + Vector2(0.0, 25.0)]
	for i in range(av.size() - 1, -1, -1):
		pts.append(Vector2(float(av[i][0]), float(av[i][1])))
	var hu: Dictionary = {}
	for f_v: Variant in (laid.get("fixed", []) as Array):
		if str((f_v as Dictionary)["kind"]) == "platform":
			hu = f_v
	var b := Basis(Vector3.UP, float(hu["yaw"]))
	var o := Vector2(float(hu["x"]), float(hu["z"]))
	_walk_tight = pts.size() + 1
	for c: Vector2 in GuArch.climb_path(hu):
		var q := b * Vector3(c.x, 0.0, c.y)
		pts.append(o + Vector2(q.x, q.z))
	for i in range(1, pts.size()):
		_walk_len += (pts[i] as Vector2).distance_to(pts[i - 1])
	# the shrine's floor: the huaca's floor (the highest ground under it and its ramp, as the builder takes it) and four tiers
	var sp := KBuildRef.ground_span(func(x: float, z: float) -> float: return float(scene.call("height_at", x, z)), o.x, o.y, float(hu["yaw"]), 30.0, 22.0 + 14.26 + 2.0)
	_walk_top = sp.y + 0.2 + 4.0 * 4.6
	return pts


## a walk across the spring's canal by its first bridge, from the road's lane on one side to the lane on the other (3.9 m out each way)
func _bridge_walk() -> Array:
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	for c_v: Variant in (laid.get("canals", []) as Array):
		var c: Dictionary = c_v
		if bool(c.get("bridge", false)):
			var o := Vector2(float(c["x"]), float(c["z"]))
			var n := Vector2(sin(float(c["yaw"])), cos(float(c["yaw"])))
			_walk_len = 7.8
			return [o - n * 3.9, o - n * 2.0, o + n * 2.0, o + n * 3.9]
	return []


## a walk into the first hamlet: from its point on the road along its spur lane to its green (G6c)
func _hamlet_walk() -> Array:
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	for h_v: Variant in (laid.get("hamlets", []) as Array):
		var h: Dictionary = h_v
		if h.has("site") and h.has("link"):
			var a := Vector2(float(h["link"]["x"]), float(h["link"]["z"]))
			var b := Vector2(float(h["site"]["x"]), float(h["site"]["z"]))
			_walk_len = a.distance_to(b)
			return [a, a.lerp(b, 0.33), a.lerp(b, 0.66), b]
	return []


## the town (G6a): every laid piece drawn, in chunks; volumetric shapes only
func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var town: RefCounted = scene.get("town")
	var laid: Dictionary = town.get("laid") if town != null else {}
	var st: Dictionary = town.get("stats") if town != null else {}
	var want := 0
	for key: String in ["lots", "fixed", "extras", "canals", "terraces", "stores"]:
		want += (laid.get(key, []) as Array).size()
	if laid.get("spring") is Dictionary:
		want += 2
	for h_v: Variant in (laid.get("hamlets", []) as Array):
		want += ((h_v as Dictionary).get("records", []) as Array).size()
	ok("the town is laid and drawn: %d of %d pieces (%d compounds, %d people) in %d chunks, %d triangles, in %d ms (materials %d ms)" % [int(st.get("pieces", 0)), want,
		(laid.get("lots", []) as Array).size(), int((laid.get("census", {}) as Dictionary).get("people", 0)), int(st.get("chunks", 0)), int(st.get("tris", 0)), int(st.get("ms", -1)), int(m.get("town_mats_ms", -1))],
		bool(m.get("town_loaded", false)) and want > 700 and int(st.get("pieces", 0)) == want)
	var tr: Node3D = scene.get("town_root")
	var mi := _count_class(tr, "MeshInstance3D")
	ok("the town is a few hundred draws (%d MeshInstance3D under the town root)" % mi, mi > 0 and mi < 1200)
	var bare: Array = []
	for m_v: Node in tr.find_children("*", "MeshInstance3D", true, false):
		var m3 := m_v as MeshInstance3D
		if m3.material_override == null and (m3.mesh == null or m3.mesh.surface_get_material(0) == null):
			bare.append(str(m3.name))
	ok("every surface of the town has its material (no key the kit's materials lack)", bare.is_empty(), ", ".join(bare.slice(0, 6)))
	var trimesh := 0
	var shapes := 0
	for cs: Node in tr.find_children("*", "CollisionShape3D", true, false):
		shapes += 1
		if (cs as CollisionShape3D).shape is ConcavePolygonShape3D:
			trimesh += 1
	ok("the town's bodies are volumetric (%d shapes, %d trimesh)" % [shapes, trimesh], shapes > 5000 and trimesh == 0)
	var hs_n := int(m.get("hero_stations", 0))
	ok("Guari Stage G3 hero stations mounted (count=%d)" % hs_n, hs_n == 2)
	ok("the town's works outside it are drawn: %d canal segments, %d terrace flights, %d storehouses; the streets and the plaza as packed earth (%d strips)" % [
		(laid.get("canals", []) as Array).size(), (laid.get("terraces", []) as Array).size(), (laid.get("stores", []) as Array).size(), int(st.get("street_strips", 0))],
		(laid.get("canals", []) as Array).size() > 20 and (laid.get("terraces", []) as Array).size() >= 6 and (laid.get("stores", []) as Array).size() >= 24 and int(st.get("street_strips", 0)) > 100)


## the sward uploads over its first frames: checked at the end
func _check_sward() -> void:
	var gr: Node = scene.get("grass")
	var gc: Dictionary = gr.get("last_counts") if gr != null else {}
	ok("the tussock sward round the eye (krator/biome_testbed_grass.gd, golden steppe: %s)" % str(gc), gr != null and int(gc.get("near", 0)) + int(gc.get("mid", 0)) > 1000)


## the animals: their pack loads on a worker (whose material setup needs this thread, so the test polls it, never waits on it)
func _check_animals() -> void:
	var fa: RefCounted = scene.get("fauna")
	var fs: Dictionary = fa.get("stats") if fa != null else {}
	ok("the animals stand (%s)" % str(fs), fa != null and bool(fa.get("ready")) and int(fs.get("herds", 0)) >= 2 and int(fs.get("llamas", 0)) >= 15 and int(fs.get("flamingos", 0)) >= 10 and int(fs.get("condors", 0)) == 2 and (fs.get("missing", []) as Array).is_empty())


var _waited := 0


func _finish() -> void:
	_check_sward()
	_check_animals()
	print("guari_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
