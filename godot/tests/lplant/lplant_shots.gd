extends SceneTree
## KLPLANT in the open world (xanadu_open.tscn): GPU shots on the RTX lane, never headless.
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/lplant/lplant_shots.gd -- --out=<dir> [--mode=bush|graft|info]
## The spot is the perf gate's meadow (the first land 3-9 km round Erehwon in no town's footprint), so it is a real place of
## the open world with its own trees, sward and sky.
##   --mode=info    the trees within 60 m of the spot, by prototype (which species to graft)
##   --mode=bush    a field of bushes round the spot (40 m), shot from a walker's eye at the nearest bush, and wider
##   --mode=graft   (with KRATOR_LPLANT_GRAFT=<species> in the environment) the nearest tree of a grafted prototype
##   --mode=flowers (with --drawn) the stylised wildflowers (krator/wildflowers) in drifts round the spot: eye, knee, close;
##                  --layout=clusters [--coverage=0.1] [--palette=psychedelic] big carpets over 110 m, shot at the nearest
##   --mode=wired   (with KRATOR_XA_WILDFLOWERS and/or KRATOR_LPLANT_TREES set) Xanadu as the switches draw it: the walker's eye,
##                  the knee, from 14 m up, and a look over the trees
##   --mode=protos  (with --drawn) the kit's own prototypes named by --only=<pkey,pkey> (e.g. 0|40|0|2), each on its studio disc,
##                  whole and close
##   --mode=lineup  (with --drawn) every Xanadu species' pair, the kit's left and KLPLANT's right; --only=<key,key> a few
## --hour=<h> sets the sky's hour (15.0).

var only_keys := PackedStringArray()
var wf_opts := {}

const KLPlantField := preload("res://krator/lplant/lplant_field.gd")
const KLPlantGraft := preload("res://krator/lplant/lplant_graft.gd")
const KWildflowersScript := preload("res://krator/wildflowers/wildflowers.gd")

var scene: Node3D = null
var region: RefCounted = null
var out_dir := ""
var mode := "bush"
var hour := 15.0
var spot := Vector2.INF
var dir := Vector2.ZERO
var phase := 0
var t0 := 0
var frames := 0
var shots: Array = []         # [name, eye scene, target scene]
var shot_i := 0
var field: Node3D = null
## --snow=<0..1> holds that much snow on the plants (Atmos.snow_hold); --gale=<x> the wind's scale (Atmos.wind_scale, 1 calm)
var snow := -1.0
var gale := -1.0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		elif a.begins_with("--mode="):
			mode = a.get_slice("=", 1)
		elif a.begins_with("--only="):
			only_keys = a.get_slice("=", 1).split(",", false)
		elif a.begins_with("--layout=") or a.begins_with("--palette=") or a.begins_with("--coverage="):
			var kv := a.substr(2).split("=")
			wf_opts[kv[0]] = float(kv[1]) if kv[0] == "coverage" else kv[1]
		elif a.begins_with("--snow="):
			snow = float(a.get_slice("=", 1))
		elif a.begins_with("--gale="):
			gale = float(a.get_slice("=", 1))
		elif a.begins_with("--hour="):
			hour = float(a.get_slice("=", 1))
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/lplant")
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	t0 = Time.get_ticks_msec()


func _h(x: float, z: float) -> float:
	return float(region.call("height_at", x, z))


func _find_spot() -> void:
	var er := Vector2.ZERO
	for r_v: Variant in (scene.get("towns_table") as Array):
		var r: Dictionary = r_v
		if str(r["id"]) == "s57bkv9741":
			er = Vector2(float(r["sx"]), float(r["sz"]))
	var fl: Object = scene.get("flora")
	for r: float in [3000.0, 4500.0, 6000.0, 9000.0]:
		for k in 24:
			var a := TAU * k / 24.0
			var q := er + Vector2(r * cos(a), r * sin(a))
			if (region.call("lake_at", q.x, q.y) as Dictionary).is_empty() and (fl == null or not bool(fl.call("_in_house", q.x, q.y, 300.0))):
				spot = q
				dir = Vector2(-sin(a), cos(a))
				return


func _look(eye: Vector3, at: Vector3) -> void:
	var o: Vector2 = region.get("origin")
	scene.set("walk_mode", false)
	scene.call("_look_from", Vector3(eye.x - o.x, eye.y, eye.z - o.y), Vector3(at.x - o.x, at.y, at.z - o.y))


func _settled() -> bool:
	var fl: Object = scene.get("flora")
	if fl == null or not bool(fl.get("lib_ok")) or bool(fl.call("stale")):
		return false
	var wfn: Object = fl.get("wildflowers")
	if wfn != null and (wfn.get("stats") as Dictionary).is_empty():
		return false
	return bool(region.call("is_settled"))


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	frames += 1
	# a hard cap: a script error repeating every frame must not hold the GPU lane
	var cap_ms := 1200000 if mode == "lineup" else 480000
	if Time.get_ticks_msec() - t0 > cap_ms:
		print("lplant shots: FAIL, still running after %d s (phase %d)" % [cap_ms / 1000, phase])
		quit(1)
		return true
	match phase:
		0:
			region = scene.get("region")
			if region == null:
				return false
			_find_spot()
			print("lplant shots: spot %s (scene frame), along %s" % [str(spot), str(dir)])
			scene.set("clock_rate", 0.0)
			scene.call("jump_to", spot.x, spot.y, 1.7, false)
			_look(Vector3(spot.x, _h(spot.x, spot.y) + 1.7, spot.y), Vector3(spot.x + dir.x * 40.0, _h(spot.x, spot.y) + 1.5, spot.y + dir.y * 40.0))
			var sky: Object = scene.get("sky")
			sky.set("hour", hour)
			sky.call("_update")
			var atm: Node = root.get_node_or_null("Atmos")
			if atm != null and snow >= 0.0:
				atm.set("snow_hold", snow)
			if atm != null and gale >= 0.0:
				atm.set("weather_on", false)
				atm.set("wind_scale", gale)
			var host: Object = scene.get("host")
			if host != null:
				host.call("set_chrome", false)
			phase = 1
			frames = 0
		1:
			if (frames > 30 and _settled()) or Time.get_ticks_msec() - t0 > 240000:
				print("lplant shots: settled after %d ms (%s)" % [Time.get_ticks_msec() - t0, "ok" if _settled() else "timed out"])
				_prepare()
				phase = 2
				frames = 0
		2:
			if shot_i >= shots.size():
				print("lplant shots: done")
				quit(0)
				return true
			if frames == 1:
				var s: Array = shots[shot_i]
				_look(s[1], s[2])
			if frames == 150:
				var s: Array = shots[shot_i]
				var p := out_dir.path_join("%s.png" % s[0])
				root.get_viewport().get_texture().get_image().save_png(p)
				print("lplant shots: %s  eye %s -> %s" % [p, str(s[1]), str(s[2])])
				shot_i += 1
				frames = 0
	return false


## the trees near the spot by prototype: [pkey, scene position] of every instance within r
func _trees_near(r: float, only: Dictionary = {}) -> Array:
	var fl: Object = scene.get("flora")
	var out: Array = []
	var pools: Dictionary = fl.get("tile_pools")
	var protos: Dictionary = fl.get("protos")
	for tk_v: Variant in pools.keys():
		var tk := str(tk_v)
		var pk := tk.get_slice("@", 0)
		if pk.begins_with("ug|"):
			continue
		if not only.is_empty() and not only.has(pk):
			continue
		var nodes: Array = pools[tk_v]
		if nodes.is_empty():
			continue
		var mmi := nodes[0] as MultiMeshInstance3D
		if mmi == null or not mmi.visible or mmi.multimesh == null:
			continue
		var mm := mmi.multimesh
		for i in range(mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count):
			var p := mm.get_instance_transform(i).origin
			if Vector2(p.x, p.z).distance_to(spot) <= r:
				out.append([pk, p, float((protos.get(pk, {}) as Dictionary).get("H", 10.0))])
	return out


func _prepare() -> void:
	var fl: Object = scene.get("flora")
	# every mode says which trees stand near (the species a graft run can take)
	var by := {}
	for t_v: Variant in _trees_near(120.0):
		var pk := str((t_v as Array)[0])
		by[pk] = int(by.get(pk, 0)) + 1
	print("lplant shots: trees within 120 m by prototype: %s" % JSON.stringify(by))
	if mode == "info":
		return
	if mode == "bush" or mode == "both":
		field = KLPlantField.new()
		field.name = "LPlantField"
		var rg := region
		field.call("setup", "bush", 7, spot, 40.0, func(x: float, z: float) -> float: return float(rg.call("height_at", x, z)),
			func(x: float, z: float) -> bool: return not (rg.call("lake_at", x, z) as Dictionary).is_empty())
		(scene.get("anchor") as Node3D).add_child(field)
		field.call("rebuild")
		print("lplant shots: field %s" % JSON.stringify(field.get("stats")))
		# the bush nearest a point 5 m ahead, seen from 3.2 m off at a walker's eye, then the field from further back
		var ahead := spot + dir * 5.0
		var best := Vector3.INF
		for t in (field.get("placed") as Array):
			var p: Vector3 = (t as Transform3D).origin
			if best == Vector3.INF or Vector2(p.x, p.z).distance_to(ahead) < Vector2(best.x, best.z).distance_to(ahead):
				best = p
		var side := Vector2(dir.y, -dir.x)
		var e2 := Vector2(best.x, best.z) - dir * 3.0 + side * 0.8
		shots.append(["bush_near", Vector3(e2.x, _h(e2.x, e2.y) + 1.6, e2.y), best + Vector3(0.0, 0.75, 0.0)])
		var e3 := spot - dir * 4.0
		shots.append(["bush_field", Vector3(e3.x, _h(e3.x, e3.y) + 1.7, e3.y), Vector3(spot.x + dir.x * 30.0, _h(spot.x + dir.x * 30.0, spot.y + dir.y * 30.0) + 1.0, spot.y + dir.y * 30.0)])
	if mode == "flowers":
		# the stylised wildflowers (krator/wildflowers) in drifts round the spot, seen as the owner's reference is: from a
		# walker's knee and eye along the meadow, and a close look at one drift
		var wf: Node3D = KWildflowersScript.new()
		wf.name = "Wildflowers"
		var rg2 := region
		var wf_r := 110.0 if str(wf_opts.get("layout", "")) == "clusters" else 45.0
		wf.call("configure", wf_opts)
		wf.call("setup", 7, spot, wf_r, func(x: float, z: float) -> float: return float(rg2.call("height_at", x, z)),
			func(x: float, z: float) -> bool: return not (rg2.call("lake_at", x, z) as Dictionary).is_empty())
		(scene.get("anchor") as Node3D).add_child(wf)
		wf.call("rebuild")
		print("lplant shots: wildflowers %s" % JSON.stringify(wf.get("stats")))
		var cps: PackedVector2Array = wf.get("cluster_points")
		if not cps.is_empty():
			# a carpet: the nearest point well inside one; stand in it at a walker's eye looking across it, at the knee, and
			# from 12 m up 25 m back
			var best := cps[0]
			for q: Vector2 in cps:
				if q.distance_to(spot) < best.distance_to(spot):
					best = q
			var dv := (best - spot).normalized() if best.distance_to(spot) > 1.0 else dir
			var ac := best + dv * 20.0
			shots.append(["flowers_carpet", Vector3(best.x, _h(best.x, best.y) + 1.6, best.y), Vector3(ac.x, _h(ac.x, ac.y) + 0.3, ac.y)])
			shots.append(["flowers_carpet_knee", Vector3(best.x, _h(best.x, best.y) + 0.75, best.y), Vector3(ac.x, _h(ac.x, ac.y) + 0.6, ac.y)])
			var er := best - dv * 25.0
			shots.append(["flowers_carpet_rise", Vector3(er.x, _h(er.x, er.y) + 12.0, er.y), Vector3(best.x, _h(best.x, best.y), best.y)])
			return
		var side2 := Vector2(dir.y, -dir.x)
		var e5 := spot - dir * 6.0
		var a5 := spot + dir * 24.0
		shots.append(["flowers_eye", Vector3(e5.x, _h(e5.x, e5.y) + 1.5, e5.y), Vector3(a5.x, _h(a5.x, a5.y) + 0.6, a5.y)])
		shots.append(["flowers_knee", Vector3(e5.x, _h(e5.x, e5.y) + 0.7, e5.y), Vector3(a5.x, _h(a5.x, a5.y) + 0.9, a5.y)])
		var e6 := spot + side2 * 3.0
		var a6 := spot + side2 * 3.0 + dir * 4.0
		shots.append(["flowers_close", Vector3(e6.x, _h(e6.x, e6.y) + 0.9, e6.y), Vector3(a6.x, _h(a6.x, a6.y) + 0.2, a6.y)])
		return
	if mode == "wired":
		var wfn: Object = fl.get("wildflowers")
		print("lplant shots: wired: wildflowers %s, KRATOR_LPLANT_TREES=%s" % [JSON.stringify(wfn.get("stats")) if wfn != null else "off", OS.get_environment("KRATOR_LPLANT_TREES")])
		var e7 := spot - dir * 2.0
		var a7 := spot + dir * 30.0
		shots.append(["wired_eye", Vector3(e7.x, _h(e7.x, e7.y) + 1.7, e7.y), Vector3(a7.x, _h(a7.x, a7.y) + 1.2, a7.y)])
		shots.append(["wired_knee", Vector3(e7.x, _h(e7.x, e7.y) + 0.75, e7.y), Vector3(a7.x, _h(a7.x, a7.y) + 0.9, a7.y)])
		var e8 := spot - dir * 20.0
		shots.append(["wired_rise", Vector3(e8.x, _h(e8.x, e8.y) + 14.0, e8.y), Vector3(spot.x + dir.x * 25.0, _h(spot.x, spot.y), spot.y + dir.y * 25.0)])
		var a9 := spot + dir * 90.0
		shots.append(["wired_trees", Vector3(e7.x, _h(e7.x, e7.y) + 6.0, e7.y), Vector3(a9.x, _h(a9.x, a9.y) + 8.0, a9.y)])
		# the far field: the land 60 to 400 m out from 25 m up, where the near ring has faded
		var e10 := spot - dir * 30.0
		var a10 := spot + dir * 220.0
		shots.append(["wired_far", Vector3(e10.x, _h(e10.x, e10.y) + 25.0, e10.y), Vector3(a10.x, _h(a10.x, a10.y), a10.y)])
		var s10 := Vector2(dir.y, -dir.x)
		var a11 := spot + s10 * 200.0
		shots.append(["wired_far_side", Vector3(spot.x, _h(spot.x, spot.y) + 4.0, spot.y), Vector3(a11.x, _h(a11.x, a11.y) + 2.0, a11.y)])
		return
	if mode == "protos":
		_protos_row()
		return
	if mode == "lineup":
		_lineup()
		return
	if mode == "tree":
		# the kit's haze blossom (left) beside KLPLANT's (right), in open ground 58 m ahead of the spot
		var kbs: Dictionary = fl.get("by_species")
		var kprotos: Dictionary = fl.get("protos")
		var kpk := ""
		for tier: String in ["hero", "mid"]:
			var lst: Array = (kbs.get("hazeblossom", {}) as Dictionary).get(tier, [])
			if kpk == "" and not lst.is_empty():
				kpk = str(lst[0])
		var lp: Dictionary = (preload("res://krator/lplant/lplant_lib.gd").variants("hazeblossom", 7, 2, 3) as Array)[0]
		var lab: AABB = (lp["meshes"][0] as Mesh).get_aabb()
		var tc := spot + dir * 62.0
		var tside := Vector2(dir.y, -dir.x)
		var tanchor: Node3D = scene.get("anchor")
		var gap := 11.0
		var kH := 10.0
		for k in 2:
			var q := tc + tside * gap * (-1.0 if k == 0 else 1.0)
			var holder := Node3D.new()
			holder.name = "TreePair%d" % k
			holder.position = Vector3(q.x, _h(q.x, q.y) - 0.08, q.y)
			tanchor.add_child(holder)
			if k == 0:
				if kpk == "" or not kprotos.has(kpk):
					print("lplant shots: no kit haze blossom prototype")
					continue
				kH = float((kprotos[kpk] as Dictionary).get("H", 10.0))
				for pt_v: Variant in ((kprotos[kpk] as Dictionary).get("parts", []) as Array):
					var pt: Dictionary = pt_v
					var mi := MeshInstance3D.new()
					mi.mesh = pt["mesh"]
					if pt.get("material") != null:
						mi.material_override = pt["material"]
					holder.add_child(mi)
			else:
				var mi2 := MeshInstance3D.new()
				mi2.mesh = lp["meshes"][0]
				mi2.material_override = lp["material"]
				holder.add_child(mi2)
		print("lplant shots: the kit's haze blossom %s (%.1f m) left; KLPLANT's right: %.1f m tall, %.1f m across, %s triangles, %d cards, built in %.0f ms" % [kpk, kH, lab.end.y, maxf(lab.size.x, lab.size.z), str(lp["tris"]), lp["leaves"], lp["ms"]])
		var tH := maxf(kH, lab.end.y)
		var te := tc - dir * (tH * 2.6)
		shots.append(["tree_pair", Vector3(te.x, _h(te.x, te.y) + 1.7, te.y), Vector3(tc.x, _h(tc.x, tc.y) + tH * 0.45, tc.y)])
		var qr := tc + tside * gap
		var te2 := qr - dir * (lab.end.y * 1.3) - tside * 2.0
		shots.append(["tree_lplant", Vector3(te2.x, _h(te2.x, te2.y) + 1.7, te2.y), Vector3(qr.x, _h(qr.x, qr.y) + lab.end.y * 0.5, qr.y)])
		var ql := tc - tside * gap
		var te3 := ql - dir * (kH * 1.3) + tside * 2.0
		shots.append(["tree_kit", Vector3(te3.x, _h(te3.x, te3.y) + 1.7, te3.y), Vector3(ql.x, _h(ql.x, ql.y) + kH * 0.5, ql.y)])
		var te4 := qr - dir * 2.5
		shots.append(["tree_under", Vector3(te4.x, _h(te4.x, te4.y) + 1.6, te4.y), Vector3(qr.x + dir.x * 3.0, _h(qr.x, qr.y) + lab.end.y * 0.75, qr.y + dir.y * 3.0)])
		return
	if mode == "graft" or mode == "both":
		var grafted := {}
		var protos: Dictionary = fl.get("protos")
		for pk: String in protos.keys():
			for pt_v: Variant in ((protos[pk] as Dictionary).get("parts", []) as Array):
				if bool((pt_v as Dictionary).get("lplant", false)):
					grafted[pk] = true
		print("lplant shots: %d grafted prototypes" % grafted.size())
		# a prototype with spreading rod boughs (its wood reaches the upper crown and spreads), not a hull or a column:
		# set twice in open ground ahead of the spot, without its sprays (left) and with them (right)
		var best_pk := ""
		var best_s := 0.0
		var keys := grafted.keys()
		keys.sort()
		for pk_v: Variant in keys:
			var pr: Dictionary = protos[pk_v]
			var H0 := float(pr.get("H", 0.0))
			if H0 < 8.0 or H0 > 22.0:
				continue
			var ab := AABB()
			var first := true
			for pt_v: Variant in (pr.get("parts", []) as Array):
				if KLPlantGraft.is_wood(pt_v as Dictionary):
					var mab: AABB = ((pt_v as Dictionary)["mesh"] as Mesh).get_aabb()
					ab = mab if first else ab.merge(mab)
					first = false
			if first or ab.end.y < 0.6 * H0:
				continue
			var spread := maxf(ab.size.x, ab.size.z) / H0
			if spread > best_s:
				best_s = spread
				best_pk = str(pk_v)
		if best_pk == "":
			print("lplant shots: no grafted prototype with spreading boughs")
			return
		var sp_name := "?"
		var bs: Dictionary = fl.get("by_species")
		for s_v: Variant in bs.keys():
			for tier: String in ["hero", "mid"]:
				if ((bs[s_v] as Dictionary).get(tier, []) as Array).has(best_pk):
					sp_name = str(s_v)
		var prb: Dictionary = protos[best_pk]
		for pt_v: Variant in (prb.get("parts", []) as Array):
			if bool((pt_v as Dictionary).get("lplant", false)):
				var gm: Mesh = (pt_v as Dictionary)["mesh"]
				var gi: Variant = gm.surface_get_arrays(0)[Mesh.ARRAY_INDEX]
				print("lplant shots: its grafted part: %d triangles, %s" % [(gi as PackedInt32Array).size() / 3, str(gm.get_aabb())])
		var H := float(prb.get("H", 10.0))
		var c := spot + dir * 58.0
		var side := Vector2(dir.y, -dir.x)
		var anchor: Node3D = scene.get("anchor")
		for k in 2:
			var q := c + side * (H * 0.55) * (-1.0 if k == 0 else 1.0)
			var holder := Node3D.new()
			holder.name = "GraftPair%d" % k
			holder.position = Vector3(q.x, _h(q.x, q.y) - 0.1, q.y)
			anchor.add_child(holder)
			for pt_v: Variant in (prb.get("parts", []) as Array):
				var pt: Dictionary = pt_v
				if k == 0 and bool(pt.get("lplant", false)):
					continue
				var mi := MeshInstance3D.new()
				mi.mesh = pt["mesh"]
				if pt.get("material") != null:
					mi.material_override = pt["material"]
				holder.add_child(mi)
		print("lplant shots: the pair: %s (%s), %.1f m tall, boughs spread %.2f H; left without the sprays, right with them" % [best_pk, sp_name, H, best_s])
		var cy := _h(c.x, c.y)
		var e := c - dir * (H * 1.5)
		shots.append(["graft_tree", Vector3(e.x, _h(e.x, e.y) + 1.7, e.y), Vector3(c.x, cy + H * 0.5, c.y)])
		var q2 := c + side * (H * 0.55)
		var e4 := q2 - dir * (H * 0.55) - side * (H * 0.2)
		shots.append(["graft_close", Vector3(e4.x, _h(e4.x, e4.y) + 1.7, e4.y), Vector3(q2.x, _h(q2.x, q2.y) + H * 0.7, q2.y)])


## every Xanadu species the method grows beside the kit's (the kit's left, KLPLANT's right), all placed at once before
## the first shot on a studio row of flat discs 400 m over the meadow (the ground round the spot is all slopes), each shot square on to its pair. Placed
## once and left: a tree mesh added, hidden or moved once the shots had begun did not draw in the open world (a plain box
## beside it did; 2026-12-15), so nothing here changes after _prepare.
func _lineup() -> void:
	var KLX: Script = load("res://krator/lplant/lplant_xanadu.gd")
	var Lib: Script = load("res://krator/lplant/lplant_lib.gd")
	var fl: Object = scene.get("flora")
	var kbs: Dictionary = fl.get("by_species")
	var kprotos: Dictionary = fl.get("protos")
	var tanchor: Node3D = scene.get("anchor")
	var rows: Array = []
	var total := 0.0
	for k_v: Variant in KLX.call("keys"):
		var key := str(k_v)
		if not only_keys.is_empty() and not only_keys.has(key):
			continue
		var lp: Dictionary = (Lib.call("variants", "xa." + key, 7, 1, 1) as Array)[0]
		var ab: AABB = (lp["meshes"][0] as Mesh).get_aabb()
		var kpk := ""
		for tier: String in ["hero", "mid"]:
			var lst: Array = (kbs.get(key, {}) as Dictionary).get(tier, [])
			if kpk == "" and not lst.is_empty() and kprotos.has(str(lst[0])):
				kpk = str(lst[0])
		var r := {"key": key, "lp": lp, "lH": ab.end.y, "lR": maxf(ab.size.x, ab.size.z) * 0.5, "kpk": kpk, "kH": 0.0, "kR": 3.0}
		if kpk != "":
			r["kH"] = float((kprotos[kpk] as Dictionary).get("H", 8.0))
			r["kR"] = float((kprotos[kpk] as Dictionary).get("crown_r", 3.0))
		r["w"] = 2.0 * (float(r["kR"]) + float(r["lR"])) + 40.0
		total += float(r["w"])
		rows.append(r)
	# a studio: a row of flat discs 400 m over the meadow (no slope, no other plant in frame, the world's own sun and sky)
	var Y := _h(spot.x, spot.y) + 400.0
	var rad := dir
	# the camera's right when it looks along dir (Godot: looking down -z, +x is right)
	var tan := Vector2(-dir.y, dir.x)
	var at := -total * 0.5
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.40, 0.24)
	gm.roughness = 1.0
	for r: Dictionary in rows:
		var mid := spot + tan * (at + float(r["w"]) * 0.5)
		at += float(r["w"])
		var gap := float(r["kR"]) + float(r["lR"]) + 2.0
		# looking along +rad, the kit's on the left (-tan)
		var ql := mid - tan * (gap * 0.5)
		var qr := mid + tan * (gap * 0.5)
		var disc := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = float(r["w"]) * 0.5 - 1.0
		pm.bottom_radius = pm.top_radius
		pm.height = 0.4
		pm.radial_segments = 48
		pm.material = gm
		disc.mesh = pm
		disc.position = Vector3(mid.x, Y - 0.2, mid.y)
		tanchor.add_child(disc)
		if r["kpk"] != "":
			var hk := Node3D.new()
			hk.position = Vector3(ql.x, Y - 0.05, ql.y)
			tanchor.add_child(hk)
			for pt_v: Variant in ((kprotos[r["kpk"]] as Dictionary).get("parts", []) as Array):
				var pt: Dictionary = pt_v
				var mi := MeshInstance3D.new()
				mi.mesh = pt["mesh"]
				if pt.get("material") != null:
					mi.material_override = pt["material"]
				hk.add_child(mi)
		var lp: Dictionary = r["lp"]
		var hl := Node3D.new()
		hl.position = Vector3(qr.x, Y - 0.05, qr.y)
		tanchor.add_child(hl)
		var mi2 := MeshInstance3D.new()
		mi2.mesh = lp["meshes"][0]
		mi2.material_override = lp["material"]
		hl.add_child(mi2)
		var tH := maxf(float(r["kH"]), float(r["lH"]))
		var span := gap + float(r["kR"]) + float(r["lR"])
		var dist := maxf(tH * 1.7, span * 1.15) + 4.0
		var e := mid - rad * dist
		shots.append(["lineup_" + str(r["key"]), Vector3(e.x, Y + 1.7 + tH * 0.12, e.y), Vector3(mid.x, Y + tH * 0.45, mid.y)])
		print("lplant lineup: %-14s kit %s %.1f m r %.1f | KLPLANT %.1f m r %.1f, %s tris, %d cards" % [r["key"], r["kpk"] if r["kpk"] != "" else "(none)", r["kH"], r["kR"], r["lH"], r["lR"], str(lp["tris"]), lp["leaves"]])
	print("lplant lineup: a studio row of %.0f m at %.0f m" % [total, Y])


## the kit's prototypes named by --only, each on a flat disc 400 m over the meadow (as the lineup's studio), whole and close
func _protos_row() -> void:
	var fl: Object = scene.get("flora")
	var kprotos: Dictionary = fl.get("protos")
	var tanchor: Node3D = scene.get("anchor")
	var Y := _h(spot.x, spot.y) + 400.0
	var tan := Vector2(-dir.y, dir.x)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.40, 0.24)
	gm.roughness = 1.0
	var at := 0.0
	for pk in only_keys:
		if not kprotos.has(pk):
			print("lplant shots: no prototype %s" % pk)
			continue
		var pr: Dictionary = kprotos[pk]
		var H := float(pr.get("H", 8.0))
		var R := float(pr.get("crown_r", 3.0))
		var w := 2.0 * R + 30.0
		var mid := spot + tan * (at + w * 0.5)
		at += w
		var disc := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = w * 0.5 - 1.0
		pm.bottom_radius = pm.top_radius
		pm.height = 0.4
		pm.material = gm
		disc.mesh = pm
		disc.position = Vector3(mid.x, Y - 0.2, mid.y)
		tanchor.add_child(disc)
		var hk := Node3D.new()
		hk.position = Vector3(mid.x, Y - 0.05, mid.y)
		tanchor.add_child(hk)
		for pt_v: Variant in (pr.get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var mi := MeshInstance3D.new()
			mi.mesh = pt["mesh"]
			if pt.get("material") != null:
				mi.material_override = pt["material"]
			hk.add_child(mi)
		var nm := pk.replace("|", "_")
		var d1 := maxf(H * 1.5, R * 2.6) + 3.0
		var e1 := mid - dir * d1
		shots.append(["proto_%s" % nm, Vector3(e1.x, Y + H * 0.35, e1.y), Vector3(mid.x, Y + H * 0.5, mid.y)])
		var e2 := mid - dir * (R + H * 0.45) + tan * (R * 0.3)
		shots.append(["proto_%s_close" % nm, Vector3(e2.x, Y + H * 0.85, e2.y), Vector3(mid.x, Y + H * 0.72, mid.y)])
		print("lplant shots: proto %s  H %.1f m  crown %.1f m" % [pk, H, R])