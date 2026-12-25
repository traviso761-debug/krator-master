extends SceneTree
## THE RIFT BY NIGHT (xanadu/xa_rift_glow.gd, shaders/rift_glow.gdshader): each far light is a tree of the plants' own lattice, and one the
## lattice draws already is not lit again; the ground's pieces carry the light by night alone, in the Rift alone; the plants one stands
## among are lit by the same hours as at their stations. It draws, so it is never headless (a small window will do):
##   python tools/harness.py lock --lane auto -- <godot> --path godot --resolution 320x180 --script res://tests/xanadu_rift_glow_test.gd
## Needs godot/data/xanadu-drawn with the west in it (openworld/xanadu-sphere/tools/bake_west_expansion.py).

const KRand := preload("res://tests/rand/krand.gd")
const Region := preload("res://krator/xa_region_ground.gd")
const XaFlora := preload("res://xanadu/xa_flora.gd")
const XaWest := preload("res://xanadu/xa_west.gd")
const Glow := preload("res://xanadu/xa_rift_glow.gd")
const RfFlora := preload("res://rift/rf_alien_flora.gd")
const HALF := 300.0                  # the square looked down on: half its width, m
const SHOT := 900                    # the picture's width, px
const UPWARD := deg_to_rad(35.0)     # the eye's height over it
const CROWN := 11.0                  # how high a light hangs (the shader's), m
const FLOOR := Vector2(-260243.0, -71121.0)      # the Rift's floor, the drawn world's own metres
# where the dice are thrown (the drawn world's metres), as warm and as wet as this: the hot floor twice, the cool heights, the Rift's edge
const PLACES := {"the jungle": [Vector2(-255555.0, -57805.0), 24.0, 1600.0], "the floor": [FLOOR, 21.0, 700.0],
	"the heights": [Vector2(-261951.0, -68564.0), 9.0, 1000.0], "the edge": [Vector2(-262600.0, -74650.0), 19.0, 900.0]}
# the kinds whose light is seen from 35 degrees up (the lacecap's hangs under its caps and the hood palm's under its hood)
const UP := ["abyssal_frill_column", "maw_trumpet_colony", "reef_chimney_coral", "cloud_beard_lantern"]

class Sites extends RefCounted:
	var mats := {"biolum_gill": StandardMaterial3D.new(), "lantern_warm_pod": StandardMaterial3D.new()}
	func rift_library() -> Dictionary:
		return {"mats": mats}

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	root.disable_3d = true
	if DisplayServer.get_name() == "headless":
		print("FAIL  it draws: run it without --headless")
		quit(1)
		return
	var anchor := Node3D.new()
	root.add_child(anchor)
	var region: RefCounted = Region.new()
	region.set("anchor", anchor)
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1)
		return
	var land := Node3D.new()
	var water := Node3D.new()
	anchor.add_child(land)
	anchor.add_child(water)
	region.call("build", land, water)
	var sites := Sites.new()
	var glow: RefCounted = Glow.make(region, sites)
	ok("there is a glow where the west is baked", glow != null)
	if glow != null:
		_hours(glow, sites)
		_pods()
		await _caps()
		await _dice(region, glow)
		await _pieces(region, glow)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


# ---- the hours, and the two lights of the plants
func _hours(glow: RefCounted, sites: Sites) -> void:
	var theirs := FileAccess.get_file_as_string("res://rift/rf_station_look.gd")
	var worst := 0.0
	for i in 97:
		var hr := float(i) * 0.25
		worst = maxf(worst, absf(Glow.night(hr) - maxf(smoothstep(17.4, 20.4, hr), 1.0 - smoothstep(4.6, 7.3, hr))))
	ok("the night comes and goes by the stations' hours", worst < 1.0e-6 and theirs.contains("maxf(smoothstep(17.4, 20.4, hr), 1.0 - smoothstep(4.6, 7.3, hr))"))
	ok("  and the plants' two lights go from and to what the stations have", theirs.contains("lerpf(%.2f, %.2f, night_k)" % [Glow.GILL.x, Glow.GILL.y])
		and theirs.contains("lerpf(%.2f, %.2f, night_k)" % [Glow.LANTERN.x, Glow.LANTERN.y]))
	var g: StandardMaterial3D = sites.mats["biolum_gill"]
	var l: StandardMaterial3D = sites.mats["lantern_warm_pod"]
	glow.step(12.0, Vector3.ZERO, 0.0)
	var day := Vector2(g.emission_energy_multiplier, l.emission_energy_multiplier)
	glow.step(23.0, Vector3.ZERO, 0.0)
	var late := Vector2(g.emission_energy_multiplier, l.emission_energy_multiplier)
	ok("the plants one stands among are turned up at night", day.is_equal_approx(Vector2(Glow.GILL.x, Glow.LANTERN.x)) and late.is_equal_approx(Vector2(Glow.GILL.y, Glow.LANTERN.y)), "%s by day, %s at night" % [day, late])
	ok("nothing is seen from afar by day", Glow.far(Glow.GILL, 0.0) == 0.0 and Glow.far(Glow.GILL, 1.0) == Glow.GILL.y)


# ---- the lantern tree keeps its lanterns past the hero mesh's reach
func _pods() -> void:
	var has := func(b: Dictionary) -> int:
		for p: Dictionary in b["parts"]:
			if p["rf_mat"] == "lantern_warm_pod":
				return (p["mesh"] as ArrayMesh).surface_get_array_len(0)
		return 0
	var none := 0
	var most := 0
	for variant in 2:
		for stage in [2, 3, 4]:
			var n: int = has.call(RfFlora._build_cloud_beard_lantern(variant, false, stage))
			none += int(n == 0)
			most = maxi(most, n)
	ok("the lantern tree has its pods in the coarse mesh too", none == 0 and most < 400, "%d vertices at the most" % most)
	ok("  negative: the table pine has none", has.call(RfFlora._build_horst_table_pine(0, false, 3)) == 0)


# ---- a glowing lining stays under its cap however far off: the two thin out alike (rf_alien_flora.gd _thin_caps)
func _caps() -> void:
	# thinned, each cap is still the whole of its grid of columns and rows, covered once, and joined to no other cap
	var gaps := []
	for g: Vector2i in [Vector2i(24, 5), Vector2i(14, 3), Vector2i(12, 4), Vector2i(9, 4), Vector2i(7, 3)]:      # (the bell-birch of the rim has 9)
		var top := RfFlora._new_buf()
		var under := RfFlora._new_buf()
		for i in 3:
			RfFlora._add_parasol_cap(top, under, Vector3(float(i) * 5.0, 0, 0), Vector3.UP, 2.0, 1.0, 0.4, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, g.x, g.y)
		for B: Dictionary in [top, under]:
			var idx: PackedInt32Array = RfFlora._thin_caps(B).values()[0]
			var cover := 0.0
			for t in range(0, idx.size(), 3):
				var q: Array[Vector2] = []
				for k in 3:
					q.append(Vector2(idx[t + k] % (g.x + 1), idx[t + k] / (g.x + 1)))
				cover += absf((q[1] - q[0]).cross(q[2] - q[0])) * 0.5
				if maxf(maxf(q[0].distance_to(q[1]), q[1].distance_to(q[2])), q[2].distance_to(q[0])) > 2.0 * sqrt(2.0) + 0.01:
					cover = INF
			if absf(cover - float(3 * g.x * g.y)) > 0.01 or idx.size() > (B["idx"] as PackedInt32Array).size() * 2 / 3:
				gaps.append("%d x %d: %.1f of %d" % [g.x, g.y, cover, 3 * g.x * g.y])
	ok("a cap thinned is still whole, of an odd count of columns too", gaps.is_empty(), str(gaps))
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.size = Vector2i(1600, 900)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.background_mode = Environment.BG_COLOR
	we.environment.background_color = Color.BLACK
	vp.add_child(we)
	var cam := Camera3D.new()
	cam.fov = 60.0
	cam.far = 3000.0
	vp.add_child(cam)
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.cull_mode = BaseMaterial3D.CULL_DISABLED
	var black := white.duplicate() as StandardMaterial3D
	black.albedo_color = Color.BLACK
	var kinds := {"a lacecap": RfFlora._build_lacecap_pagoda, "a hood palm": RfFlora._build_mantle_hood_palm}
	var said := ""
	var good := true
	var caught := true
	for kind: String in kinds:
		for d: float in [575.0, 1100.0]:
			cam.look_at_from_position(Vector3(0.0, 8.0 + sin(deg_to_rad(20.0)) * d, cos(deg_to_rad(20.0)) * d), Vector3(0.0, 8.0, 0.0))
			var lit := []            # the lining seen on a dozen of them, m2: the whole mesh, as they are drawn, and as the cook alone thins them
			for way in 3:
				vp.mesh_lod_threshold = 0.0 if way == 0 else 1.0
				var stand := Node3D.new()
				vp.add_child(stand)
				for i in 12:
					for pt: Dictionary in (kinds[kind] as Callable).call(i % 2, false, 3)["parts"]:
						var mi := MeshInstance3D.new()
						mi.mesh = pt["mesh"] if way < 2 else KratorCook.cook_mesh(pt["mesh"])
						mi.material_override = white if str(pt["rf_mat"]) in ["biolum_gill", "lantern_warm_pod"] else black
						mi.position = Vector3(float(i % 4) * 32.0 - 48.0, 0.0, float(i / 4) * 40.0 - 40.0)
						mi.rotation.y = float(i) * 2.4
						stand.add_child(mi)
				for i in 3:
					await RenderingServer.frame_post_draw
				var im := vp.get_texture().get_image()
				var n := 0
				for y in range(300, 600):
					for x in range(560, 1040):
						n += int(im.get_pixel(x, y).r > 0.5)
				lit.append(float(n) * pow(2.0 * d * tan(deg_to_rad(30.0)) / 900.0, 2.0))
				stand.queue_free()
				await process_frame
			good = good and lit[1] <= lit[0] + 8.0
			caught = caught and (d < 1000.0 or lit[2] > lit[0] + 30.0)
			said += "%s%s at %.0f m %.1f, %.1f, %.1f" % ["" if said == "" else "; ", kind, d, lit[0], lit[1], lit[2]]
	ok("a glowing lining stays under its cap however far off", good, "m2 seen on a dozen, whole, as drawn, as the cook thins them: " + said)
	ok("  negative: thinned each by itself it comes out on top", caught)
	vp.queue_free()


# ---- the dice: the light of a flat square seen from far off and 35 degrees up, and the trees the plants' own law gives for it
func _dice(region: RefCounted, glow: RefCounted) -> void:
	var flora: Object = XaFlora.new()
	flora.set("region", region)
	flora.set("rift_stats", {"protos": 1})
	var kinds := {}
	for sp: String in XaFlora.RIFT_FLOOR + XaFlora.RIFT_CLOUD:
		kinds[sp] = {}
	flora.set("by_species", kinds)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.size = Vector2i(SHOT, SHOT)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.background_mode = Environment.BG_COLOR
	we.environment.background_color = Color.BLACK
	vp.add_child(we)
	var cam := Camera3D.new()
	cam.far = 9000.0
	cam.fov = rad_to_deg(2.0 * atan(HALF / 5000.0))
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(0.0, sin(UPWARD), cos(UPWARD)) * 5000.0, Vector3.ZERO)
	var mi := MeshInstance3D.new()
	vp.add_child(mi)
	var mat := (glow.get("mat") as ShaderMaterial).duplicate() as ShaderMaterial
	mat.set_shader_parameter("morph_on", 0.0)
	mat.set_shader_parameter("haze", 0.0)
	var other := mat.duplicate() as ShaderMaterial
	var sh := Shader.new()
	sh.code = mat.shader.code.replace("SEED = 20261201u", "SEED = 20261202u")
	other.shader = sh
	var sum := [0, 0, 0, 0, 0]          # trees that shine, lit in their place, lit where none is, drawn already, those lit all the same
	var off := [0, 0]
	for id: String in PLACES:
		var P: Array = PLACES[id]
		var c := (region.call("sphere_to_scene", (P[0] as Vector2).x, (P[0] as Vector2).y) as Vector2).round()
		mi.mesh = _square(float(P[1]), float(P[2]))
		for stood: Vector3 in [Vector3.ZERO, Vector3(c.x + 120.0, c.y, 400.0)]:
			for m: ShaderMaterial in [mat, other]:
				m.set_shader_parameter("noise_off", c)
				m.set_shader_parameter("stood", stood)
				mi.material_override = m
				for i in 3:
					await RenderingServer.frame_post_draw
				var r := _seen(vp.get_texture().get_image(), flora, cam, c, stood, float(P[1]), float(P[2]))
				if m == other:
					off[0] += r[0]
					off[1] += r[1]
				else:
					for k in 5:
						sum[k] += r[k]
					print("      %s%s: %d trees shine, %d lit in their place, %d px lit where none is; %d drawn already, %d of them lit again" % [
						id, "" if stood.z == 0.0 else ", some of them drawn", r[0], r[1], r[2], r[3], r[4]])
	ok("every tree that shines is lit in its place", sum[0] > 200 and sum[1] == sum[0], "%d of %d" % [sum[1], sum[0]])
	ok("  and nothing is lit but trees", sum[2] <= sum[0] / 20, "%d px" % sum[2])
	ok("  and none that is drawn already", sum[3] > 20 and sum[4] <= sum[3] / 20, "%d of %d" % [sum[4], sum[3]])
	ok("  negative: by another seed's dice they are not where the trees are", off[1] < off[0] / 2, "%d of %d" % [off[1], off[0]])
	vp.queue_free()
	flora.free()


## a flat square of the ground, as warm and as wet as this
func _square(temp: float, rain: float) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	var u := Vector2(rain / 4080.0, (temp + 40.0) / 63.75)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-HALF, 0, -HALF), Vector3(HALF, 0, -HALF), Vector3(HALF, 0, HALF), Vector3(-HALF, 0, HALF)])
	a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	a[Mesh.ARRAY_COLOR] = PackedColorArray([Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([u, u, u, u])
	a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


## [trees that shine, those lit in their place, pixels lit where there is none, trees the lattice draws already, those lit all the same]
func _seen(im: Image, flora: Object, cam: Camera3D, c: Vector2, stood: Vector3, temp: float, rain: float) -> Array:
	var shine: Array[Vector2] = []
	var all: Array[Vector2] = []
	var drawn: Array[Vector2] = []
	var cell := XaFlora.TREE_CELL
	# (a little past the square: a crown before its near edge is seen against it)
	for j in range(int(floor((c.y - HALF) / cell)) - 2, int(floor((c.y + HALF) / cell)) + 3):
		for i in range(int(floor((c.x - HALF) / cell)) - 2, int(floor((c.x + HALF) / cell)) + 3):
			var h := KRand.cell(XaFlora.SEED + 3, i, j)      # (xa_flora.gd _compute's own throws)
			var at := Vector2((float(i) + 0.1 + 0.8 * KRand.unit(h)) * cell, (float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * cell)
			var sp := str(flora.call("_west_tree", at.x, at.y, KRand.unit(KRand.mix32(h + 3)), KRand.unit(KRand.mix32(h + 4)), {"sl": 0.0, "temp": temp, "rain": rain}))
			if sp == "" or sp == "?":
				continue
			var p := cam.unproject_position(Vector3(at.x - c.x, CROWN, at.y - c.y))
			if p.x < 0.0 or p.y < 0.0 or p.x > SHOT or p.y > SHOT:
				continue
			if p.x < 6.0 or p.x > SHOT - 6.0 or absf(at.x - c.x) > HALF - 24.0 or absf(at.y - c.y) > HALF - 24.0:
				all.append(p)      # (at the square's edge a crown's ray may meet no ground)
				continue
			var d := at.distance_to(Vector2(stood.x, stood.y))
			if stood.z > 0.0 and d <= stood.z and KRand.unit(KRand.mix32(h + 2)) <= 1.0 - 0.66 * smoothstep(XaFlora.HERO_R, stood.z, d):
				if sp in UP:
					drawn.append(p)
				continue
			all.append(p)
			if sp in UP:
				shine.append(p)
	var brightest := func(p: Vector2, wipe: bool) -> float:
		var b := 0.0
		for y in range(int(p.y) - 3, int(p.y) + 4):
			for x in range(int(p.x) - 3, int(p.x) + 4):
				if x >= 0 and y >= 0 and x < SHOT and y < SHOT:
					b = maxf(b, im.get_pixel(x, y).get_luminance())
					if wipe:
						im.set_pixel(x, y, Color.BLACK)
		return b
	var lit := 0
	for p: Vector2 in shine:
		lit += int(brightest.call(p, false) > 0.03)
	for p: Vector2 in all:
		brightest.call(p, true)
	var again := 0
	for p: Vector2 in drawn:
		again += int(brightest.call(p, true) > 0.08)
	var stray := 0
	for y in range(6, SHOT - 6):
		for x in range(6, SHOT - 6):
			stray += int(im.get_pixel(x, y).get_luminance() > 0.08)
	return [shine.size(), lit, stray, drawn.size(), again]


# ---- the pieces of the ground that carry it
func _pieces(region: RefCounted, glow: RefCounted) -> void:
	var s: Vector2 = region.call("sphere_to_scene", FLOOR.x, FLOOR.y)
	region.call("rebase_to", s.x, s.y)
	var e: Vector2 = s - (region.get("origin") as Vector2)
	var eye := Vector3(e.x, float(region.call("local_h", e.x, e.y)) + 1.7, e.y)
	for i in 4000:
		region.call("update_local", eye)
		await process_frame
		if i > 3 and bool(region.call("is_settled")):
			break
	glow.step(23.0, Vector3.ZERO, 0.0)
	var n := [0, 0, 0, 0]       # pieces that carry it, that should and do not, that do and should not, all
	for c_v: Variant in (region.get("chunks") as Dictionary).values():
		var c: Dictionary = c_v
		var mi := c.get("node") as MeshInstance3D
		if mi == null:
			continue
		var cm := float(region.call("chunk_m", int(c["lv"])))
		var a := Vector2(float(c["i"]), float(c["j"])) * cm
		var has: bool = mi.material_overlay == glow.get("mat")
		var should: bool = _rift_in(region.call("scene_to_sphere", a.x, a.y), cm)
		n[0] += int(has)
		n[1] += int(should and not has)
		n[2] += int(has and not should)
		n[3] += 1
	ok("at night the pieces the Rift's plants can grow on carry the light, and no others", n[0] > 20 and n[0] < n[3] and n[1] == 0 and n[2] == 0,
		"%d of %d carry it; %d without it that should, %d with it that should not" % [n[0], n[3], n[1], n[2]])
	var us := 0
	for i in 5:
		glow.set("_built", -1)
		glow.step(23.0, Vector3.ZERO, 0.0)
		us = maxi(us, int((glow.get("stats") as Dictionary)["us"]))
	ok("  looked over in under 2 ms", us < 2000, "%.2f ms" % (float(us) * 1.0e-3))
	glow.step(12.0, Vector3.ZERO, 0.0)
	var left := 0
	for c_v: Variant in (region.get("chunks") as Dictionary).values():
		var mi := (c_v as Dictionary).get("node") as MeshInstance3D
		left += int(mi != null and mi.material_overlay != null)
	ok("by day none does", left == 0 and (glow.get("laid") as Dictionary).is_empty(), "%d" % left)


## whether a cell of the Rift or its rim lies within 200 m of a piece of the ground, looked for by hand
func _rift_in(a: Vector2, cm: float) -> bool:
	var z := a.y - 200.0
	while z < a.y + cm + 200.0 + 128.0:
		var x := a.x - 200.0
		while x < a.x + cm + 200.0 + 128.0:
			if XaWest.code_at(minf(x, a.x + cm + 200.0), minf(z, a.y + cm + 200.0)) in [XaWest.RIM, XaWest.RIFT]:
				return true
			x += 128.0
		z += 128.0
	return false
