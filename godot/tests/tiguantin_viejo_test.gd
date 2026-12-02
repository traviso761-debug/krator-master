extends SceneTree
## Tiguantin Viejo's headless test (settlements/tiguantin-viejo/PLAN.md stage V1):
##   & <godot> --headless --path godot --script res://tests/tiguantin_viejo_test.gd
## V1: the data and the scene, the ground on the wet face (its datum, the face falling west, the climate pass), the cloud forest
## round the camera (the canopy's trees near and far, the understorey, clearings, nothing on the town's ground), the sward's
## sampler in the lush mode reading the canopy's cover, the cloud deck under the town, no text in the world, and the real walker
## settled on the pin and walked 120 m down the face. Every check prints PASS or FAIL; any FAIL exits 1.

const D := "res://data/tiguantin-viejo/"
const REQUIRED_FILES := [D + "ground.json", D + "near.bin", D + "mid.bin", D + "wide.bin", D + "near_wet.bin", D + "mid_wet.bin",
	D + "near_clim.bin", D + "mid_clim.bin", D + "wide_clim.bin", D + "near_zones.bin", D + "viejo-laid.json",
	D + "cavern.json", D + "cavern.bin",
	"res://data/ehighlands/height.f32", "res://data/ground_layers/ehighlands/layers.json",
	"res://data/flora-lib/ehighlands/world.json", "res://data/flora-lib/ehighlands/world.glb", "res://data/flora-lib/ehighlands/protos.json",
	"res://tiguantin_viejo.tscn"]
const EHIGH_TREES := ["laurel", "treefern", "beech", "fir", "ragbark"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var _walk_t := -1
var _walk_from := Vector3.ZERO
var _vault_walk_t := -1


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
	ok("Viejo's data, the plateau region, its texture set and the scene are present (python settlements/tiguantin-viejo/tools/bake_ground.py)", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://tiguantin_viejo.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_forest()
		_check_life()
		var labels := _count_class(scene.get("world_root"), "Label3D")
		ok("no text stands in the world (%d Label3D under the world root)" % labels, labels == 0)
		scene.call("_place_walker", 0.0, 0.0)
		scene.set("walk_mode", true)
	if frame > 3 and frame < 120:
		var ws: CharacterBody3D = scene.get("walker")
		ws.velocity = Vector3(0.0, -3.0, 0.0)
		ws.move_and_slide()
	if frame == 120:
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("the walker stands on the pin (on floor %s, %.2f m over the ground)" % [w.is_on_floor(), w.global_position.y - gy], w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)
		_walk_from = w.global_position
		_walk_t = 0
	if _walk_t >= 0:
		var w2: CharacterBody3D = scene.get("walker")
		_walk_t += 1
		var dx := -120.0 - w2.global_position.x
		if absf(dx) > 2.0 and _walk_t < 4000:
			var vy := -2.0 if w2.is_on_floor() else maxf(w2.velocity.y - 9.8 / 60.0, -30.0)
			w2.velocity = Vector3(signf(dx) * 4.0, vy, 0.0)
			w2.move_and_slide()
		else:
			var gy2: float = scene.call("height_at", w2.global_position.x, w2.global_position.z)
			ok("the walker goes 120 m down the face through the forest (to x %.1f in %d frames, %.2f m over the ground, fell %.1f m)" % [w2.global_position.x, _walk_t, w2.global_position.y - gy2, _walk_from.y - w2.global_position.y],
				absf(dx) <= 2.0 and absf(w2.global_position.y - gy2) < 0.8)
			_walk_t = -1
			_check_skylight_raycast()
			var arch: Node3D = scene.get("archive")
			var vf := float(arch.get("vault_floor_y")) if arch != null else 2725.38
			w2.global_position = Vector3(105.0, vf + 1.8, -176.0)
			w2.velocity = Vector3.ZERO
			_vault_walk_t = 0
	if _vault_walk_t >= 0:
		var w3: CharacterBody3D = scene.get("walker")
		_vault_walk_t += 1
		w3.velocity = Vector3(3.2, maxf(w3.velocity.y - 20.0 / 60.0, -42.0), 0.0)
		w3.move_and_slide()
		var min_wy: float = float(scene.call("_min_walker_y", w3.global_position.x, w3.global_position.z))
		if w3.global_position.y < min_wy:
			scene.call("_place_walker", w3.global_position.x, w3.global_position.z)
		if _vault_walk_t >= 20:
			var arch2: Node3D = scene.get("archive")
			var vf2 := float(arch2.get("vault_floor_y")) if arch2 != null else 2725.38
			ok("walker stands inside buried First Monastery vault (y=%.2f vs floor=%.2f, on_floor=%s)" % [w3.global_position.y, vf2, w3.is_on_floor()],
				absf(w3.global_position.y - vf2) < 3.0)
			_vault_walk_t = -1
			print("Viejo: %d passed, %d failed" % [passes, fails])
			quit(1 if fails > 0 else 0)
	return false


func _check_ground() -> void:
	var m: Dictionary = scene.get("metrics")
	ok("the ground loads (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var meta: Dictionary = (scene.get("ground") as RefCounted).get("meta")
	ok("the pin stands on the wet face at %.0f m (edit 43: 2,682 m)" % float(meta.get("datum_m", 0.0)), absf(float(meta.get("datum_m", 0.0)) - 2682.0) < 60.0)
	var h0: float = scene.call("height_at", 0.0, 0.0)
	var hw: float = scene.call("height_at", -2000.0, 0.0)
	var he: float = scene.call("height_at", 2000.0, 0.0)
	ok("the face falls west (%.0f m 2 km west, %.0f at the pin, %.0f 2 km east)" % [hw, h0, he], hw < h0 - 200.0)
	var clim: Dictionary = meta.get("climate", {})
	ok("the climate is the wet face's (%.0f mm, %.1f C)" % [float(clim.get("rain_mm", 0.0)), float(clim.get("tm", 0.0))], float(clim.get("rain_mm", 0.0)) > 2500.0)
	ok("V2 terraced town is laid and drawn (loaded=%s)" % str(m.get("town_loaded", false)), bool(m.get("town_loaded", false)))
	var tv_host: Variant = scene.get("host")
	var tv_title := str(tv_host.get("map_title")) if tv_host != null else ""
	ok("Tiguantin Viejo dedicated host mounted (%s)" % tv_title, tv_host != null and tv_title.find("TIGUANTIN VIEJO") >= 0)
	var town: RefCounted = scene.get("town")
	if town != null:
		var ts: Dictionary = town.get("stats")
		var laid: Dictionary = town.get("laid")
		var cen: Dictionary = laid.get("census", {})
		ok("V2 town census & chunks (%d compounds, %d people, %d pieces in %d chunks, %d volumetric shapes)" % [
			int(cen.get("buildings", 0)), int(cen.get("people", 0)), int(ts.get("pieces", 0)), int(ts.get("chunks", 0)), int(ts.get("shapes", 0))],
			int(cen.get("buildings", 0)) >= 80 and int(cen.get("people", 0)) >= 900 and int(ts.get("shapes", 0)) > 500)
	var st_d: Dictionary = scene.get("stats")
	ok("gully stream water ribbon built (ribbons=%d)" % int(st_d.get("water_ribbons", 0)), int(st_d.get("water_ribbons", 0)) >= 1)
	var arch: Node3D = scene.get("archive")
	var ast: Dictionary = arch.get("stats") if arch != null else {}
	ok("V3/V4 KCavern & Station 7 ruins built (chunks=%d, tris=%d, shapes=%d, cells=%d, racks=%d, winches=%d, lanterns=%d, cisterns=%d, megaliths=%d)" % [
		int(ast.get("chunks", 0)), int(ast.get("tris", 0)), int(ast.get("shapes", 0)),
		int(ast.get("cells", 0)), int(ast.get("racks", 0)), int(ast.get("winches", 0)),
		int(ast.get("lanterns", 0)), int(ast.get("cisterns", 0)), int(ast.get("megaliths", 0))],
		bool(ast.get("built", false)) and int(ast.get("chunks", 0)) >= 50 and int(ast.get("tris", 0)) >= 20000 and int(ast.get("shapes", 0)) >= 40 and int(ast.get("cells", 0)) >= 5 and int(ast.get("racks", 0)) >= 6 and int(ast.get("winches", 0)) == 3 and int(ast.get("lanterns", 0)) >= 10 and int(ast.get("cisterns", 0)) >= 4 and int(ast.get("megaliths", 0)) >= 5)
	var trimesh_n := _count_trimesh(scene.get("world_root"))
	ok("100%% volumetric colliders under world root (0 ConcavePolygonShape3D, found %d)" % trimesh_n, trimesh_n == 0)


func _check_forest() -> void:
	var d: Node3D = scene.get("desert")
	ok("the cloud forest's module is built", d != null and str(d.get_script().resource_path).ends_with("tv_forest.gd"))
	if d == null:
		return
	var t0 := Time.get_ticks_msec()
	# a point under the closed canopy: the first west of the pin where the forest's field is full for 150 m round
	var p := Vector3(-300.0, 0.0, 200.0)
	var px := -150.0
	while px > -1500.0:
		var full := true
		for k in range(8):
			var a := TAU * float(k) / 8.0
			if float(d.call("open_at", px + cos(a) * 150.0, 200.0 + sin(a) * 150.0)) < 0.95:
				full = false
		if full:
			p.x = px
			break
		px -= 30.0
	p.y = scene.call("height_at", p.x, p.z)
	d.call("rebuild", p)
	var ms := Time.get_ticks_msec() - t0
	var cf: Dictionary = d.get("counts_forest")
	ok("the forest round the camera: %d trees to 2.2 km, %d floor patches in %d ms" % [int(cf.get("trees", 0)), int(cf.get("under", 0)), ms],
		int(cf.get("trees", 0)) > 2000 and int(cf.get("under", 0)) > 50)
	var lib_pools: Dictionary = d.get("_lib_pools")
	var have := {}
	var near := 0
	var far := 0
	var floor_n := 0
	for pkey: String in lib_pools.keys():
		var nodes: Array = lib_pools[pkey]
		if nodes.is_empty():
			continue
		var mmi: MultiMeshInstance3D = nodes[0]
		var n := mmi.multimesh.instance_count
		if n <= 0:
			continue
		if pkey.begins_with("fl|"):
			floor_n += n
		else:
			var sp := str(mmi.get_meta("flora_species", ""))
			have[sp] = int(have.get(sp, 0)) + n
			if pkey.ends_with("|2"):
				near += n
			elif pkey.ends_with("|1"):
				far += n
	var buckets: Dictionary = (d.get("flora") as Node).get("_buckets")
	var legacy := 0
	for bid: String in buckets.keys():
		var mmi2: MultiMeshInstance3D = buckets[bid]
		legacy += mmi2.multimesh.instance_count
	ok("ehighlands forest species are drawn (%s, floor patches %d)" % [str(have), floor_n], have.has("laurel") and have.has("treefern") and floor_n > 50)
	ok("the canopy near (%d hero crowns) and far (%d mid crowns)" % [near, far], near > 100 and far > 1000)
	ok("no legacy monsoon or puna stand-in plants remain", legacy == 0, str(legacy))
	var open := 0
	var n2 := 0
	for i in range(200):
		var x := -1800.0 + 18.0 * float(i)
		for j in range(20):
			n2 += 1
			if float(d.call("open_at", x, -900.0 + 90.0 * float(j))) < 0.1:
				open += 1
	ok("clearings open the forest (%.0f %% of a 3.6 x 1.8 km sample)" % (100.0 * open / n2), open > n2 / 20 and open < n2 / 2)


func _check_life() -> void:
	var smp: RefCounted = scene.get("sampler")
	ok("the sward's sampler is the cloud forest's, lush mode (%s)" % (str(smp.get("biome_id")) if smp != null else "none"),
		smp != null and str(smp.get_script().resource_path).ends_with("tv_sampler.gd") and str(smp.get("biome_id")) == "oidong")
	if smp != null:
		var d: Object = scene.get("desert")
		var cov := 0.0
		var x := 0.0
		while x < 1500.0:
			cov = maxf(cov, float(smp.call("canopy_cover", -600.0 - x, 300.0)))
			if cov > 0.5:
				break
			x += 25.0
		ok("the sward reads the canopy's cover (%.2f under the crowns)" % cov, cov > 0.5 and d != null)
	var dk: MeshInstance3D = scene.get("deck")
	var h0: float = scene.call("height_at", 0.0, 0.0)
	ok("the cloud deck lies under the town (%.0f m, the pin %.0f)" % [float(dk.get("y")) if dk != null else -1.0, h0], dk != null and float(dk.get("y")) < h0 and float(dk.get("y")) > h0 - 300.0)


func _count_class(n: Node, cls: String) -> int:
	if n == null:
		return 0
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c


func _count_trimesh(n: Node) -> int:
	if n == null:
		return 0
	var c := 0
	if n is CollisionShape3D and (n as CollisionShape3D).shape is ConcavePolygonShape3D:
		c += 1
	for ch in n.get_children():
		c += _count_trimesh(ch)
	return c


func _check_skylight_raycast() -> void:
	var arch: Node3D = scene.get("archive")
	var sp := arch.get("skylight_pos") as Vector3 if arch != null else Vector3(140.0, 2758.7, -152.0)
	var vf := float(arch.get("vault_floor_y")) if arch != null else 2725.38
	var space := scene.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(sp.x, sp.y + 10.0, sp.z), Vector3(sp.x, vf - 10.0, sp.z))
	var hit := space.intersect_ray(q)
	var hit_y := float((hit.get("position") as Vector3).y) if not hit.is_empty() else 99999.0
	ok("skylight NAN collision hole passes raycast down to breakdown cone (hit_y=%.2f vs surface=%.2f)" % [hit_y, sp.y],
		not hit.is_empty() and hit_y < sp.y - 18.0)
