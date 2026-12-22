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
##   --mode=lineup  (with --drawn) every species' pair, --ns=xa|oi|op (xa: kit left/KLPLANT right; oi/op: KLPLANT left/old right); --only=<key,key> a few
##   --mode=stages  (with --drawn) 5 growth stages left-to-right on a studio disc (--ns=oi|op [--only=<key,key>])
##   --mode=sphere_biomes (with --drawn) jumps to Oidong, High Rift Mirror, and Opal Valley's 5 stations
## --hour=<h> sets the sky's hour (15.0).

var only_keys := PackedStringArray()
var ns := "xa"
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
var shots: Array = []         # [name, eye scene, target scene] or [name, jump_xy, look_offset, look_dist] for sphere_biomes
var shot_i := 0
var shot_sub := 0             # 0=need jump/look, 1=waiting settle, 2=counting render frames
var shot_wait_t0 := 0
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
		elif a.begins_with("--ns="):
			ns = a.get_slice("=", 1).strip_edges().to_lower()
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
	var cap_ms := 1200000 if (mode == "lineup" or mode == "stages" or mode == "sphere_biomes") else 480000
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
			var s: Array = shots[shot_i]
			if s.size() == 4:
				# sphere_biomes entry: [name, anchor_xy (Vector2), back_dist, target_h_off]
				if shot_sub == 0:
					var jxy: Vector2 = s[1]
					scene.call("jump_to", jxy.x, jxy.y, 1.7, false)
					shot_wait_t0 = Time.get_ticks_msec()
					shot_sub = 1
					frames = 0
				elif shot_sub == 1:
					if (frames > 30 and _settled()) or (Time.get_ticks_msec() - shot_wait_t0 > 60000):
						var jxy2: Vector2 = s[1]
						var bdist := float(s[2])
						var hoff := float(s[3])
						var e_xy := jxy2 - Vector2(0.0, 1.0) * bdist
						var t_xy := jxy2 + Vector2(0.0, 1.0) * 18.0
						var eg := _h(e_xy.x, e_xy.y)
						var tg := _h(t_xy.x, t_xy.y)
						var ey := maxf(eg + 8.0, tg + 6.0)
						# ray-check guarantee: never below local ground + 4 m
						ey = maxf(ey, eg + 4.0)
						_look(Vector3(e_xy.x, ey, e_xy.y), Vector3(t_xy.x, tg + hoff, t_xy.y))
						shot_sub = 2
						frames = 0
				elif frames == 120:
					var p2 := out_dir.path_join("%s.png" % s[0])
					root.get_viewport().get_texture().get_image().save_png(p2)
					print("lplant shots: %s  anchor %s (settled=%s)" % [p2, str(s[1]), str(_settled())])
					shot_i += 1
					shot_sub = 0
					frames = 0
			else:
				if frames == 1:
					_look(s[1], s[2])
				if frames == 150:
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
		var lst: Dictionary = fl.get("lplant_stats") if fl.get("lplant_stats") is Dictionary else {}
		var f_live := _count_live_flora_tris(fl)
		print("lplant shots: wired: wildflowers %s, KRATOR_LPLANT_TREES=%s, KRATOR_LPLANT_FRUIT=%s" % [
			JSON.stringify(wfn.get("stats")) if wfn != null else "off",
			OS.get_environment("KRATOR_LPLANT_TREES"), OS.get_environment("KRATOR_LPLANT_FRUIT")])
		print("lplant shots: wired stats: lplant_stats=%s, live_pools=%s" % [JSON.stringify(lst), JSON.stringify(f_live)])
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
		var ns_list := ns.split(",", false)
		var ri := 0
		for n_item_raw: String in ns_list:
			var n_item := n_item_raw.strip_edges().to_lower()
			if n_item == "xa":
				_lineup()
			else:
				_lineup_biome(n_item, -float(ri) * 240.0)
				ri += 1
		return
	if mode == "stages":
		var s_list := ns.split(",", false)
		var si := 0
		for s_item_raw: String in s_list:
			var s_item := s_item_raw.strip_edges().to_lower()
			_stages_row(s_item if s_item != "xa" else "oi", -float(si) * 240.0)
			si += 1
		return
	if mode == "sphere_biomes":
		_sphere_biomes()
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
		var qr := mid if r["kpk"] == "" else (mid + tan * (gap * 0.5))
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
		var SwapS: Script = load("res://krator/lplant/lplant_swap.gd")
		var fms: Array = lp.get("fruit_meshes", [])
		if bool(SwapS.call("fruit_on_for", str(r["key"]))) and not fms.is_empty() and (fms[0] as Mesh).get_surface_count() > 0:
			var fmi := MeshInstance3D.new()
			fmi.mesh = fms[0]
			fmi.material_override = lp.get("fruit_material")
			hl.add_child(fmi)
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


func _attach_lplant_node(parent: Node3D, pname: String, lp: Dictionary, scale_s: float = 1.0, y_lift: float = 0.0, extra_mesh: ArrayMesh = null, extra_mat: Material = null) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = lp["meshes"][0]
	mi.material_override = lp["material"]
	if absf(y_lift) > 0.0001:
		mi.position.y += y_lift
	parent.add_child(mi)
	var pr: Dictionary = (load("res://krator/lplant/lplant_lib.gd") as Script).call("preset", pname)
	var fms: Array = lp.get("fruit_meshes", [])
	if pr.has("fruit") and int(lp.get("fruit_count", 0)) > 0 and not fms.is_empty() and (fms[0] as Mesh).get_surface_count() > 0:
		var fmi := MeshInstance3D.new()
		fmi.mesh = fms[0]
		fmi.material_override = lp.get("fruit_material")
		if absf(y_lift) > 0.0001:
			fmi.position.y += y_lift
		parent.add_child(fmi)
	if extra_mesh != null:
		var emi := MeshInstance3D.new()
		emi.mesh = extra_mesh
		if extra_mat != null:
			emi.material_override = extra_mat
		parent.add_child(emi)
	if bool(pr.get("nacre_caps", false)):
		var op_s := load("res://krator/lplant/lplant_opal.gd") as Script
		var cm: ArrayMesh = op_s.call("build_nacre_caps", pr, int(lp["seed"]), scale_s, true)
		if cm != null:
			var cmi := MeshInstance3D.new()
			cmi.mesh = cm
			var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
			var tmp_p := {"_cap": {"parts": [{"mesh": cm, "opal_mat": "silk_nacre"}]}}
			var OvOpal := preload("res://opalvalley/ov_opal_flora.gd")
			OvOpal.dress_materials(tmp_p, repo, {}, 1.02)
			var cmat: Material = ((tmp_p["_cap"]["parts"] as Array)[0] as Dictionary).get("material")
			if cmat == null:
				var Sw := load("res://krator/lplant/lplant_swap.gd") as Script
				cmat = Sw.call("_fallback_nacre_mat")
			cmi.material_override = cmat
			parent.add_child(cmi)


func _load_old_oidong_lib() -> Dictionary:
	var protos := {}
	var by_sp := {}
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	# 1. Load kit library (oidong / highrift)
	var pjson := "res://data/world-oidong-highrift/flora/protos.json"
	var wjson := "res://data/world-oidong-highrift/flora/world.json"
	if FileAccess.file_exists(pjson) and FileAccess.file_exists(wjson):
		var pd: Variant = JSON.parse_string(FileAccess.get_file_as_string(pjson))
		if pd is Dictionary:
			var meta_by_key := {}
			for pr_v: Variant in ((pd as Dictionary)["protos"] as Array):
				var pr: Dictionary = pr_v
				var key := str(pr["key"])
				meta_by_key[key] = pr
				var sp := str(pr["species"])
				if not by_sp.has(sp):
					by_sp[sp] = {"hero": [], "mid": []}
				if str(pr.get("lv", "2")) == "2":
					(by_sp[sp]["hero"] as Array).append(key)
				else:
					(by_sp[sp]["mid"] as Array).append(key)
			var lib_w := KratorWorld.build(wjson)
			if lib_w != null:
				var items := lib_w.get_node_or_null("Items")
				if items != null:
					for child in items.get_children():
						if not (child is MultiMeshInstance3D):
							continue
						var mmi := child as MultiMeshInstance3D
						var nm := str((mmi.get_meta("krator", {}) as Dictionary).get("name", ""))
						if not nm.begins_with("flora/"):
							continue
						var pkey := nm.get_slice("/", 1)
						var pm: Dictionary = meta_by_key.get(pkey, {})
						if not protos.has(pkey):
							protos[pkey] = {"H": float(pm.get("H", 10.0)), "crown_r": float(pm.get("crownR", 4.0)), "parts": []}
						if mmi.multimesh != null and mmi.multimesh.mesh != null:
							(protos[pkey]["parts"] as Array).append({"mesh": mmi.multimesh.mesh, "material": mmi.material_override})
				lib_w.free()
	# 2. Load oh_flora.gd woody species (allow_lplant = false so right side is always the old mesh)
	var OhFlora := preload("res://oidong_highrift/oh_flora.gd")
	var built := {}
	OhFlora.build_and_dress_prototypes(built, repo, {}, false)
	for sp: String in OhFlora.WOODY_SPECIES:
		var m := built.get(sp + ":mature") as ArrayMesh
		if m == null:
			continue
		var pk := "old_oh|" + sp
		var parts: Array = []
		for s in m.get_surface_count():
			var one := ArrayMesh.new()
			one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(s))
			parts.append({"mesh": one, "material": m.surface_get_material(s)})
		var ab := m.get_aabb()
		protos[pk] = {"H": ab.end.y, "crown_r": maxf(ab.size.x, ab.size.z) * 0.5, "parts": parts}
		by_sp[sp] = {"hero": [pk], "mid": []}
	return {"protos": protos, "by_species": by_sp}


func _load_old_opal_lib() -> Dictionary:
	var protos := {}
	var by_sp := {}
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var OvOpal := preload("res://opalvalley/ov_opal_flora.gd")
	OvOpal.build_prototypes(protos, by_sp)
	OvOpal.dress_materials(protos, repo, {}, 1.02)
	return {"protos": protos, "by_species": by_sp}


func _flat_to_parts_lib(flat_protos: Dictionary, species_keys: Array) -> Dictionary:
	var protos := {}
	var by_sp := {}
	for sp_v: Variant in species_keys:
		var sp := str(sp_v)
		var m := flat_protos.get(sp + ":mature", null) as ArrayMesh
		if m == null or m.get_surface_count() == 0:
			continue
		var pk := "old_flat|" + sp
		var parts: Array = []
		for s in m.get_surface_count():
			var one := ArrayMesh.new()
			one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(s))
			parts.append({"mesh": one, "material": m.surface_get_material(s)})
		var ab := m.get_aabb()
		protos[pk] = {"H": ab.end.y, "crown_r": maxf(ab.size.x, ab.size.z) * 0.5, "parts": parts}
		by_sp[sp] = {"stages": {"mature": [pk]}, "hero": [pk], "mid": []}
	return {"protos": protos, "by_species": by_sp}


func _nested_to_parts_lib(nested_protos: Dictionary, species_keys: Array) -> Dictionary:
	var protos := {}
	var by_sp := {}
	for sp_v: Variant in species_keys:
		var sp := str(sp_v)
		if not nested_protos.has(sp):
			continue
		var entry: Variant = nested_protos[sp]
		var m: ArrayMesh = null
		if entry is Dictionary:
			m = (entry as Dictionary).get("mature", null) as ArrayMesh
		elif entry is Array and (entry as Array).size() > 3:
			m = (entry as Array)[3] as ArrayMesh
		if m == null or m.get_surface_count() == 0:
			continue
		var pk := "old_nested|" + sp
		var parts: Array = []
		for s in m.get_surface_count():
			var one := ArrayMesh.new()
			one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(s))
			parts.append({"mesh": one, "material": m.surface_get_material(s)})
		var ab := m.get_aabb()
		protos[pk] = {"H": ab.end.y, "crown_r": maxf(ab.size.x, ab.size.z) * 0.5, "parts": parts}
		by_sp[sp] = {"stages": {"mature": [pk]}, "hero": [pk], "mid": []}
	return {"protos": protos, "by_species": by_sp}


func _load_old_survey_lib(pfx_name: String) -> Dictionary:
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var protos := {}
	var by_sp := {}
	match pfx_name:
		"oi":
			return _load_old_oidong_lib()
		"op":
			return _load_old_opal_lib()
		"lb":
			var LbFlora := preload("res://labyrinth/lb_steppe_flora.gd")
			LbFlora.build_prototypes(protos, by_sp)
			LbFlora.dress_materials(protos, repo, {})
			return {"protos": protos, "by_species": by_sp}
		"rf":
			var RfFlora := preload("res://rift/rf_alien_flora.gd")
			RfFlora.build_prototypes(protos, by_sp)
			RfFlora.dress_materials(protos, repo, {}, 0.36)
			return {"protos": protos, "by_species": by_sp}
		"rr":
			var RrFlora := preload("res://riftrim/rr_rim_flora.gd")
			RrFlora.build_prototypes(protos, by_sp)
			RrFlora.dress_materials(protos, repo, {}, 0.34)
			return {"protos": protos, "by_species": by_sp}
		"ctb":
			var CtbFlora := preload("res://catch_twins_bowl/ctb_flora.gd")
			var flat := {}
			CtbFlora.dress_materials(flat, repo, {}, false)
			var ctb_s: Script = load("res://krator/lplant/lplant_ctb.gd")
			return _flat_to_parts_lib(flat, ctb_s.call("keys"))
		"ae":
			var AeFlora := preload("res://arid_east/ae_flora.gd")
			var flat_ae := {}
			AeFlora.build_all_prototypes(flat_ae, repo, {}, false)
			var ae_s: Script = load("res://krator/lplant/lplant_arideast.gd")
			return _flat_to_parts_lib(flat_ae, ae_s.call("keys"))
		"tb":
			var TbFlora := preload("res://tectonic_basin/tb_flora.gd")
			var flat_tb := {}
			TbFlora.build_all_prototypes(flat_tb, repo, {}, false)
			var tb_s: Script = load("res://krator/lplant/lplant_tectonic.gd")
			return _flat_to_parts_lib(flat_tb, tb_s.call("keys"))
		"fb":
			# Firebliss originals live in exported world.json buckets/items; render KLPLANT on the left cleanly without fake placeholder
			return {"protos": {}, "by_species": {}}
		"rs":
			var RsLandforms := preload("res://ring_sea_hyperjungle/rs_materials_and_landforms.gd")
			var RsFlora := preload("res://ring_sea_hyperjungle/rs_flora.gd")
			var rs_mats: Dictionary = RsLandforms.build_all_materials(repo, {})
			var rs_nested := {}
			RsFlora.build_all_prototypes(rs_nested, rs_mats, false)
			var rs_s: Script = load("res://krator/lplant/lplant_ringsea.gd")
			return _nested_to_parts_lib(rs_nested, rs_s.call("keys"))
		"cd":
			var CdFlora := preload("res://crater_drylands/cd_flora_and_landforms.gd")
			var cd_mats: Dictionary = CdFlora.build_materials(repo, {})
			var cd_nested := {}
			CdFlora.build_all_prototypes(cd_nested, cd_mats, false)
			var cd_s: Script = load("res://krator/lplant/lplant_crater.gd")
			return _nested_to_parts_lib(cd_nested, cd_s.call("keys"))
		"eh":
			var EhLook := preload("res://ehighlands/eh_region_look.gd")
			var EhFlora := preload("res://ehighlands/eh_flora_and_landforms.gd")
			var eh_lk: Node3D = EhLook.new()
			eh_lk.call("_ensure_materials")
			var eh_mats: Dictionary = eh_lk.get("_mats")
			var eh_nested: Dictionary = EhFlora.build_all_prototypes(eh_mats, false)
			eh_lk.free()
			var eh_s: Script = load("res://krator/lplant/lplant_ehighlands.gd")
			return _nested_to_parts_lib(eh_nested, eh_s.call("keys"))
		"gp":
			var GpLook := preload("res://godstep/gp_region_look.gd")
			var GpFlora := preload("res://godstep/gp_flora_and_landforms.gd")
			var gp_lk: Node3D = GpLook.new()
			gp_lk.call("_ensure_assets")
			var gp_mats: Dictionary = gp_lk.get("_mats")
			var gp_nested: Dictionary = GpFlora.build_all_prototypes(gp_mats, false)
			gp_lk.free()
			var gp_s: Script = load("res://krator/lplant/lplant_godstep.gd")
			return _nested_to_parts_lib(gp_nested, gp_s.call("keys"))
		"sr":
			var SrFlora := preload("res://savannah_rim/sr_flora_and_landforms.gd")
			var sr_mats: Dictionary = SrFlora.build_materials(repo, {})
			var sr_nested := {}
			SrFlora.build_all_prototypes(sr_nested, sr_mats, false)
			var sr_s: Script = load("res://krator/lplant/lplant_savannah.gd")
			return _nested_to_parts_lib(sr_nested, sr_s.call("keys"))
		"nc":
			var NcFlora := preload("res://necanyons/nc_flora_and_traps.gd")
			var fl_m := StandardMaterial3D.new()
			fl_m.vertex_color_use_as_albedo = true
			fl_m.roughness = 0.85
			fl_m.metallic = 0.0
			fl_m.metallic_specular = 0.11
			fl_m.cull_mode = BaseMaterial3D.CULL_DISABLED
			fl_m.emission_enabled = false
			var lure_m := StandardMaterial3D.new()
			lure_m.albedo_color = Color(0.24, 0.54, 0.34)
			lure_m.roughness = 0.76
			lure_m.emission_enabled = false
			var nc_nested: Dictionary = NcFlora.build_all_species_prototypes(fl_m, lure_m, false)
			var nc_s: Script = load("res://krator/lplant/lplant_necanyons.gd")
			return _nested_to_parts_lib(nc_nested, nc_s.call("keys"))
		"hl":
			var HlLandforms := preload("res://highlands_lowlands/hl_materials_and_landforms.gd")
			var HlFlora := preload("res://highlands_lowlands/hl_flora.gd")
			var hl_mats: Dictionary = HlLandforms.build_all_materials(repo, {})
			var hl_nested := {}
			HlFlora.build_all_prototypes(hl_nested, hl_mats, false)
			var hl_s: Script = load("res://krator/lplant/lplant_hl.gd")
			return _nested_to_parts_lib(hl_nested, hl_s.call("keys"))
		"wr":
			var WrLook := preload("res://western_region/wr_region_look.gd")
			var WrFlora := preload("res://western_region/wr_shared_flora.gd")
			var wr_lk: Node3D = WrLook.new()
			wr_lk.call("_ensure_assets", "veiledmountains", "hall")
			var wr_mats: Dictionary = wr_lk.get("_flora_mats")
			var wr_nested := {}
			for bid: String in ["wouterwall", "farside", "crook", "veiledmountains"]:
				var bm: Dictionary = WrFlora.build_biome_prototypes(bid, wr_mats, false)
				for bk: String in bm.keys():
					if not wr_nested.has(bk):
						wr_nested[bk] = bm[bk]
			wr_lk.free()
			var wr_s: Script = load("res://krator/lplant/lplant_wr.gd")
			return _nested_to_parts_lib(wr_nested, wr_s.call("keys"))
		"na":
			var NaLook := preload("res://nw_arch_region/na_region_look.gd")
			var NaFlora := preload("res://nw_arch_region/na_shared_flora.gd")
			var na_lk: Node3D = NaLook.new()
			na_lk.call("_ensure_assets", "arch", "confluence")
			var na_mats: Dictionary = na_lk.get("_flora_mats")
			var na_nested := {}
			for nbid: String in ["arch", "steaming-seamounts", "drownlands", "arcflow"]:
				var nbm: Dictionary = NaFlora.build_all_species_prototypes(nbid, na_mats, false)
				for nbk: String in nbm.keys():
					if not na_nested.has(nbk):
						na_nested[nbk] = nbm[nbk]
			na_lk.free()
			var na_s: Script = load("res://krator/lplant/lplant_na.gd")
			return _nested_to_parts_lib(na_nested, na_s.call("keys"))
		"sp":
			var SpLook := preload("res://springhollows/sp_region_look.gd")
			var SpFlora := preload("res://springhollows/sp_flora_and_karst.gd")
			var sp_lk: Node3D = SpLook.new()
			sp_lk.call("_ensure_assets")
			var sp_mats: Dictionary = sp_lk.get("_mats")
			var sp_nested: Dictionary = SpFlora.build_all_prototypes(sp_mats, false)
			sp_lk.free()
			var sp_s: Script = load("res://krator/lplant/lplant_sp.gd")
			return _nested_to_parts_lib(sp_nested, sp_s.call("keys"))
		"dd":
			var DdLook := preload("res://doubledelta/dd_region_look.gd")
			var DdFlora := preload("res://doubledelta/dd_flora_and_bioherms.gd")
			var dd_lk: Node3D = DdLook.new()
			dd_lk.call("_ensure_assets")
			var dd_mats: Dictionary = dd_lk.get("_mats")
			var dd_nested: Dictionary = DdFlora.build_all_prototypes(dd_mats, false)
			dd_lk.free()
			var dd_s: Script = load("res://krator/lplant/lplant_dd.gd")
			return _nested_to_parts_lib(dd_nested, dd_s.call("keys"))
		"bi":
			var BiLook := preload("res://batteredisle/bi_region_look.gd")
			var BiFlora := preload("res://batteredisle/bi_flora_and_landforms.gd")
			var bi_lk: Node3D = BiLook.new()
			bi_lk.call("_ensure_assets")
			var bi_mats: Dictionary = bi_lk.get("_mats")
			var bi_nested: Dictionary = BiFlora.build_all_prototypes(bi_mats, false)
			bi_lk.free()
			var bi_s: Script = load("res://krator/lplant/lplant_bi.gd")
			return _nested_to_parts_lib(bi_nested, bi_s.call("keys"))
		"mc":
			var McLook := preload("res://matronscoast/mc_region_look.gd")
			var McFlora := preload("res://matronscoast/mc_flora_and_landforms.gd")
			var mc_lk: Node3D = McLook.new()
			mc_lk.call("_ensure_assets")
			var mc_mats: Dictionary = mc_lk.get("_mats")
			var mc_nested: Dictionary = McFlora.build_all_prototypes(mc_mats, false)
			mc_lk.free()
			var mc_s: Script = load("res://krator/lplant/lplant_mc.gd")
			return _nested_to_parts_lib(mc_nested, mc_s.call("keys"))
		"sh":
			var ShLook := preload("res://shroudhills/sh_region_look.gd")
			var ShFlora := preload("res://shroudhills/sh_flora_and_epiphytes.gd")
			var sh_lk: Node3D = ShLook.new()
			sh_lk.call("_ensure_assets")
			var sh_mats: Dictionary = sh_lk.get("_mats")
			var sh_nested: Dictionary = ShFlora.build_all_prototypes(sh_mats, false)
			sh_lk.free()
			var sh_s: Script = load("res://krator/lplant/lplant_sh.gd")
			return _nested_to_parts_lib(sh_nested, sh_s.call("keys"))
		"av":
			var AvLook := preload("res://ancientsvalley/av_region_look.gd")
			var AvFlora := preload("res://ancientsvalley/av_flora_and_anomalies.gd")
			var av_lk: Node3D = AvLook.new()
			av_lk.call("_ensure_assets")
			var av_mats: Dictionary = av_lk.get("_mats")
			var av_lod: Dictionary = av_lk.get("_lod_lib")
			var av_nested: Dictionary = AvFlora.build_all_flora_prototypes(av_mats, av_lod.get("dims", {}), false)
			av_lk.free()
			var av_s: Script = load("res://krator/lplant/lplant_av.gd")
			return _nested_to_parts_lib(av_nested, av_s.call("keys"))
		"tr":
			var TrLook := preload("res://tiers/tr_region_look.gd")
			var TrFlora := preload("res://tiers/tr_flora_and_landforms.gd")
			var tr_lk: Node3D = TrLook.new()
			tr_lk.call("_ensure_assets")
			var tr_mats: Dictionary = tr_lk.get("_mats")
			var tr_nested: Dictionary = TrFlora.build_flora_prototypes(tr_mats["flora_vcol"] as Material, false)
			tr_lk.free()
			var tr_s: Script = load("res://krator/lplant/lplant_tr.gd")
			return _nested_to_parts_lib(tr_nested, tr_s.call("keys"))
		"gs":
			var GsLook := preload("res://greenstep/gs_region_look.gd")
			var GsFlora := preload("res://greenstep/gs_flora_and_rilles.gd")
			var gs_lk: Node3D = GsLook.new()
			gs_lk.call("_ensure_assets")
			var gs_mats: Dictionary = gs_lk.get("_mats")
			var gs_nested: Dictionary = GsFlora.build_flora_prototypes(gs_mats["flora_vcol"] as Material, false)
			gs_lk.free()
			var gs_s: Script = load("res://krator/lplant/lplant_gs.gd")
			return _nested_to_parts_lib(gs_nested, gs_s.call("keys"))
		"ns":
			var NsLook := preload("res://nsemiarid/ns_region_look.gd")
			var NsFlora := preload("res://nsemiarid/ns_flora_and_steppe.gd")
			var ns_lk: Node3D = NsLook.new()
			ns_lk.call("_ensure_assets")
			var ns_mats: Dictionary = ns_lk.get("_mats")
			var ns_nested: Dictionary = NsFlora.build_flora_prototypes(ns_mats["flora_vcol"] as Material, false)
			ns_lk.free()
			var ns_s: Script = load("res://krator/lplant/lplant_ns.gd")
			return _nested_to_parts_lib(ns_nested, ns_s.call("keys"))
		"ar":
			var ArLook := preload("res://arachnoids/ar_region_look.gd")
			var ArFlora := preload("res://arachnoids/ar_flora_and_webs.gd")
			var ar_lk: Node3D = ArLook.new()
			ar_lk.call("_ensure_assets")
			var ar_mats: Dictionary = ar_lk.get("_mats")
			var ar_nested: Dictionary = ArFlora.build_all_flora_prototypes(ar_mats, false)
			ar_lk.free()
			var ar_s: Script = load("res://krator/lplant/lplant_ar.gd")
			return _nested_to_parts_lib(ar_nested, ar_s.call("keys"))
		"ct":
			var CtLook := preload("res://cut/ct_region_look.gd")
			var CtFlora := preload("res://cut/ct_eigen_flora_and_bowl.gd")
			var ct_lk: Node3D = CtLook.new()
			ct_lk.call("_ensure_assets")
			var ct_mats: Dictionary = ct_lk.get("_mats")
			var ct_nested: Dictionary = CtFlora.build_flora_prototypes(ct_mats["flora_vcol"] as Material, ct_lk.get("_glowwillow_mat"), ct_lk.get("_trumpet_pod_mat"), false)
			ct_lk.free()
			var ct_s: Script = load("res://krator/lplant/lplant_ct.gd")
			return _nested_to_parts_lib(ct_nested, ct_s.call("keys"))
		"rp":
			var RpLook := preload("res://ricochetpeaks/rp_region_look.gd")
			var RpFlora := preload("res://ricochetpeaks/rp_flora_and_craters.gd")
			var rp_lk: Node3D = RpLook.new()
			rp_lk.call("_ensure_assets")
			var rp_mats: Dictionary = rp_lk.get("_mats")
			var rp_nested: Dictionary = RpFlora.build_flora_prototypes(rp_mats["flora_vcol"] as Material, false)
			rp_lk.free()
			var rp_s: Script = load("res://krator/lplant/lplant_rp.gd")
			return _nested_to_parts_lib(rp_nested, rp_s.call("keys"))
		"nw":
			var NwLook := preload("res://neouterwall/nw_region_look.gd")
			var NwFlora := preload("res://neouterwall/nw_flora_and_cave.gd")
			var nw_lk: Node3D = NwLook.new()
			nw_lk.call("_ensure_assets")
			var nw_mats: Dictionary = nw_lk.get("_mats")
			var nw_nested: Dictionary = NwFlora.build_all_species_prototypes(nw_mats["flora_vcol"] as Material, false)
			nw_lk.free()
			var nw_s: Script = load("res://krator/lplant/lplant_nw.gd")
			return _nested_to_parts_lib(nw_nested, nw_s.call("keys"))
		"ph":
			var PhLook := preload("res://paintedhighlands/ph_region_look.gd")
			var PhFlora := preload("res://paintedhighlands/ph_flora_and_landforms.gd")
			var ph_lk: Node3D = PhLook.new()
			ph_lk.call("_ensure_assets")
			var ph_mats: Dictionary = ph_lk.get("_mats")
			var ph_nested: Dictionary = PhFlora.build_flora_prototypes(ph_mats, false)
			ph_lk.free()
			var ph_s: Script = load("res://krator/lplant/lplant_ph.gd")
			return _nested_to_parts_lib(ph_nested, ph_s.call("keys"))
		"db":
			var DbLook := preload("res://dambasins/db_region_look.gd")
			var DbFlora := preload("res://dambasins/db_wrecks_and_flora.gd")
			var db_lk: Node3D = DbLook.new()
			db_lk.call("_ensure_assets")
			var db_mats: Dictionary = db_lk.get("_mats")
			var db_nested: Dictionary = DbFlora.build_flora_prototypes(db_mats["flora_vcol"] as Material, false)
			db_lk.free()
			var db_s: Script = load("res://krator/lplant/lplant_db.gd")
			return _nested_to_parts_lib(db_nested, db_s.call("keys"))
		"no":
			var NoLook := preload("res://nwouterwall/no_region_look.gd")
			var NoFlora := preload("res://nwouterwall/no_flora_and_permafrost.gd")
			var no_lk: Node3D = NoLook.new()
			no_lk.call("_ensure_assets")
			var no_mats: Dictionary = no_lk.get("_mats")
			var no_nested: Dictionary = NoFlora.build_flora_prototypes(no_mats["flora_vcol"] as Material, no_lk.get("_deciduous_crown_mat"), false)
			no_lk.free()
			var no_s: Script = load("res://krator/lplant/lplant_no.gd")
			return _nested_to_parts_lib(no_nested, no_s.call("keys"))
		"sc":
			var ScLook := preload("res://scablands/sc_region_look.gd")
			var ScFlora := preload("res://scablands/sc_flora_and_cataracts.gd")
			var sc_lk: Node3D = ScLook.new()
			sc_lk.call("_ensure_assets")
			var sc_mats: Dictionary = sc_lk.get("_mats")
			var sc_nested: Dictionary = ScFlora.build_flora_prototypes(sc_mats["flora_vcol"] as Material, sc_lk.get("_glowwillow_calyx_mat"), false)
			sc_lk.free()
			var sc_s: Script = load("res://krator/lplant/lplant_sc.gd")
			return _nested_to_parts_lib(sc_nested, sc_s.call("keys"))
		"kr":
			var KrLook := preload("res://korona/kr_region_look.gd")
			var KrFlora := preload("res://korona/kr_flora.gd")
			var kr_lk: Node3D = KrLook.new()
			var kr_flat: Dictionary = {}
			KrFlora.build_all_prototypes(kr_flat, repo, Callable(kr_lk, "_tex"), false)
			kr_lk.free()
			var kr_s: Script = load("res://krator/lplant/lplant_kr.gd")
			return _flat_to_parts_lib(kr_flat, kr_s.call("keys"))
		"ol":
			var OlLook := preload("res://outlands_region/ol_region_look.gd")
			var OlFlora := preload("res://outlands_region/ol_flora.gd")
			var ol_lk: Node3D = OlLook.new()
			ol_lk.call("_ensure_assets", "outland-gate", "threshold")
			var ol_mats: Dictionary = ol_lk.get("_flora_mats")
			var ol_nested: Dictionary = OlFlora.build_all_prototypes(ol_mats, false)
			ol_lk.free()
			var ol_s: Script = load("res://krator/lplant/lplant_ol.gd")
			return _nested_to_parts_lib(ol_nested, ol_s.call("keys"))
		"cb":
			var CbLook := preload("res://clivobredos/cb_region_look.gd")
			var CbFlora := preload("res://clivobredos/cb_lung_flora.gd")
			var cb_lk: Node3D = CbLook.new()
			var cb_nested: Dictionary = {}
			var cb_struct: Dictionary = {}
			CbFlora.build_all_prototypes(cb_nested, cb_struct, repo, Callable(cb_lk, "_tex"), false)
			cb_lk.free()
			var cb_s: Script = load("res://krator/lplant/lplant_cb.gd")
			return _nested_to_parts_lib(cb_nested, cb_s.call("keys"))
		"lx":
			var LxLook := preload("res://leucoxene/lx_region_look.gd")
			var LxFlora := preload("res://leucoxene/lx_flora_and_fauna.gd")
			var lx_lk: Node3D = LxLook.new()
			lx_lk.call("_ensure_assets")
			var lx_mats: Dictionary = lx_lk.get("_mats")
			var lx_nested: Dictionary = LxFlora.build_all_prototypes(lx_mats, false)
			lx_lk.free()
			var lx_s: Script = load("res://krator/lplant/lplant_lx.gd")
			return _nested_to_parts_lib(lx_nested, lx_s.call("keys"))
	return {"protos": {}, "by_species": {}}


## Biome lineup: KLPLANT on the LEFT (-tan), old kit/builder tree on the RIGHT (+tan).
func _lineup_biome(pfx_name: String, row_offset_rad: float = 0.0) -> void:
	var Lib: Script = load("res://krator/lplant/lplant_lib.gd")
	var SwS: Script = load("res://krator/lplant/lplant_swap.gd")
	var ns_map: Dictionary = SwS.get("NS_SCRIPTS")
	var pfx := pfx_name + "."
	if not ns_map.has(pfx):
		print("lplant lineup: unknown namespace %s" % pfx_name)
		return
	var sp_script: Script = load(str(ns_map[pfx]))
	var old_lib := _load_old_survey_lib(pfx_name)
	var kbs: Dictionary = old_lib["by_species"]
	var kprotos: Dictionary = old_lib["protos"]
	var tanchor: Node3D = scene.get("anchor")
	var rows: Array = []
	var total := 0.0
	for k_v: Variant in sp_script.call("keys"):
		var key := str(k_v)
		if not only_keys.is_empty() and not only_keys.has(key) and not only_keys.has(pfx + key):
			continue
		var pname := pfx + key
		var lp: Dictionary = (Lib.call("variants", pname, 7, 1, 1) as Array)[0]
		var ab: AABB = (lp["meshes"][0] as Mesh).get_aabb()
		var kpk := ""
		var sp_d: Dictionary = kbs.get(key, {})
		if (sp_d.get("stages", {}) as Dictionary).has("mature"):
			var ms: Array = (sp_d["stages"] as Dictionary)["mature"]
			if not ms.is_empty() and kprotos.has(str(ms[0])):
				kpk = str(ms[0])
		elif sp_d.has("mature"):
			var ms2: Array = sp_d["mature"]
			if not ms2.is_empty() and kprotos.has(str(ms2[0])):
				kpk = str(ms2[0])
		if kpk == "":
			for tier: String in ["hero", "mid"]:
				var lst: Array = sp_d.get(tier, [])
				if kpk == "" and not lst.is_empty() and kprotos.has(str(lst[0])):
					kpk = str(lst[0])
		var r := {"key": key, "pname": pname, "lp": lp, "lH": ab.end.y, "lR": maxf(ab.size.x, ab.size.z) * 0.5, "kpk": kpk, "kH": 0.0, "kR": 3.0}
		if kpk != "":
			var kp_pr: Dictionary = kprotos[kpk]
			var kH := float(kp_pr.get("H", 0.0))
			var kR := float(kp_pr.get("crown_r", 0.0))
			if kH <= 0.0 or kR <= 0.0:
				var kab := AABB()
				var first := true
				for pt_v: Variant in (kp_pr.get("parts", []) as Array):
					var pm := (pt_v as Dictionary).get("mesh") as Mesh
					if pm != null:
						kab = pm.get_aabb() if first else kab.merge(pm.get_aabb())
						first = false
				if not first:
					if kH <= 0.0:
						kH = kab.end.y
					if kR <= 0.0:
						kR = maxf(kab.size.x, kab.size.z) * 0.5
			r["kH"] = kH if kH > 0.0 else 8.0
			r["kR"] = kR if kR > 0.0 else 3.0
		r["w"] = 2.0 * (float(r["kR"]) + float(r["lR"])) + 40.0
		total += float(r["w"])
		rows.append(r)
	if rows.is_empty():
		return
	var Y := _h(spot.x, spot.y) + 400.0
	var rad := dir
	var tan := Vector2(-dir.y, dir.x)
	var row_base := spot + rad * row_offset_rad
	var at := -total * 0.5
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.40, 0.24)
	gm.roughness = 1.0
	for r: Dictionary in rows:
		var mid := row_base + tan * (at + float(r["w"]) * 0.5)
		at += float(r["w"])
		var gap := float(r["kR"]) + float(r["lR"]) + 2.5
		# KLPLANT on the LEFT (-tan), old tree on the RIGHT (+tan)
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
		var hl := Node3D.new()
		hl.position = Vector3(ql.x, Y - 0.05, ql.y)
		tanchor.add_child(hl)
		var y_lift := 0.0
		var ex_m: ArrayMesh = null
		var ex_mat: Material = null
		if pfx_name == "ae" and str(r["key"]) == "bowl_nebkha_tamarisk" and r["kpk"] != "":
			var parts0: Array = (kprotos[r["kpk"]] as Dictionary).get("parts", [])
			if not parts0.is_empty():
				ex_m = (parts0[0] as Dictionary).get("mesh") as ArrayMesh
				ex_mat = (parts0[0] as Dictionary).get("material") as Material
				y_lift = 0.48
		elif pfx_name == "sr" and str(r["key"]) == "combtree_beehives" and r["kpk"] != "":
			var parts_sr: Array = (kprotos[r["kpk"]] as Dictionary).get("parts", [])
			if parts_sr.size() > 2:
				ex_m = (parts_sr[2] as Dictionary).get("mesh") as ArrayMesh
				ex_mat = (parts_sr[2] as Dictionary).get("material") as Material
		elif pfx_name == "hl" and str(r["key"]) in ["nwl_glow_willow", "nh_bog_krummholz_cottongrass"] and r["kpk"] != "":
			var parts_hl: Array = (kprotos[r["kpk"]] as Dictionary).get("parts", [])
			if parts_hl.size() > 2:
				ex_m = (parts_hl[2] as Dictionary).get("mesh") as ArrayMesh
				ex_mat = (parts_hl[2] as Dictionary).get("material") as Material
		_attach_lplant_node(hl, str(r["pname"]), r["lp"] as Dictionary, 1.0, y_lift, ex_m, ex_mat)
		if r["kpk"] != "":
			var hr := Node3D.new()
			hr.position = Vector3(qr.x, Y - 0.05, qr.y)
			tanchor.add_child(hr)
			for pt_v: Variant in ((kprotos[r["kpk"]] as Dictionary).get("parts", []) as Array):
				var pt: Dictionary = pt_v
				var mi := MeshInstance3D.new()
				mi.mesh = pt["mesh"]
				if pt.get("material") != null:
					mi.material_override = pt["material"]
				hr.add_child(mi)
		var tH := maxf(float(r["kH"]), float(r["lH"]))
		var span := gap + float(r["kR"]) + float(r["lR"])
		var dist := maxf(tH * 1.75, span * 1.15) + 4.0
		var e := mid - rad * dist
		shots.append(["lineup_%s_%s" % [pfx_name, str(r["key"])], Vector3(e.x, Y + 1.7 + tH * 0.14, e.y), Vector3(mid.x, Y + tH * 0.45, mid.y)])
		print("lplant lineup [%s]: %-26s KLPLANT(L) %.1f m r %.1f, %s tris, %d cards | old(R) %s %.1f m r %.1f" % [
			pfx_name, r["key"], r["lH"], r["lR"], str((r["lp"] as Dictionary)["tris"]), int((r["lp"] as Dictionary)["leaves"]),
			r["kpk"] if r["kpk"] != "" else "(none)", r["kH"], r["kR"]])
	print("lplant lineup [%s]: studio row of %.0f m at %.0f m (rad+%.0f)" % [pfx_name, total, Y, row_offset_rad])


## 5 growth stages left-to-right on a studio disc: seedling, sapling, juvenile, mature, veteran
func _stages_row(pfx_name: String, row_offset_rad: float = 0.0) -> void:
	var Lib: Script = load("res://krator/lplant/lplant_lib.gd")
	var SwS: Script = load("res://krator/lplant/lplant_swap.gd")
	var ns_map: Dictionary = SwS.get("NS_SCRIPTS")
	if not ns_map.has(pfx_name + "."):
		return
	var sp_script: Script = load(str(ns_map[pfx_name + "."]))
	var stg_names := ["seedling", "sapling", "juvenile", "mature", "veteran"]
	var keys: Array = []
	if not only_keys.is_empty():
		for k in only_keys:
			keys.append(k)
	else:
		keys = sp_script.call("keys")
	var tanchor: Node3D = scene.get("anchor")
	var Y := _h(spot.x, spot.y) + 400.0
	var rad := dir
	var tan := Vector2(-dir.y, dir.x)
	var row_base := spot + rad * row_offset_rad
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.40, 0.24)
	gm.roughness = 1.0
	var at := 0.0
	for key_v: Variant in keys:
		var key := str(key_v)
		var lps: Array = []
		var max_h := 2.0
		var max_r := 1.0
		for sn: String in stg_names:
			var pname := "%s.%s%s" % [pfx_name, key, "" if sn == "mature" else ("@" + sn)]
			var lp: Dictionary = (Lib.call("variants", pname, 7, 1, 1) as Array)[0]
			var ab: AABB = (lp["meshes"][0] as Mesh).get_aabb()
			max_h = maxf(max_h, ab.end.y)
			max_r = maxf(max_r, maxf(ab.size.x, ab.size.z) * 0.5)
			lps.append({"pname": pname, "lp": lp, "H": ab.end.y, "R": maxf(ab.size.x, ab.size.z) * 0.5})
		var step := maxf(max_r * 2.1, max_h * 0.55) + 1.2
		var row_w := step * 5.0 + 18.0
		var mid := row_base + tan * (at + row_w * 0.5)
		at += row_w + 24.0
		var disc := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = row_w * 0.5
		pm.bottom_radius = pm.top_radius
		pm.height = 0.4
		pm.radial_segments = 48
		pm.material = gm
		disc.mesh = pm
		disc.position = Vector3(mid.x, Y - 0.2, mid.y)
		tanchor.add_child(disc)
		for i in 5:
			var info: Dictionary = lps[i]
			var q := mid + tan * (float(i - 2) * step)
			var hnode := Node3D.new()
			hnode.position = Vector3(q.x, Y - 0.05, q.y)
			tanchor.add_child(hnode)
			_attach_lplant_node(hnode, str(info["pname"]), info["lp"] as Dictionary)
		var span := step * 4.0 + max_r * 2.0
		var dist := maxf(max_h * 1.45, span * 0.74) + 3.5
		var e := mid - rad * dist
		shots.append(["stages_%s_%s" % [pfx_name, key], Vector3(e.x, Y + 1.7 + max_h * 0.16, e.y), Vector3(mid.x, Y + max_h * 0.42, mid.y)])
		print("lplant stages [%s.%s]: H=[%.1f, %.1f, %.1f, %.1f, %.1f]" % [pfx_name, key, lps[0]["H"], lps[1]["H"], lps[2]["H"], lps[3]["H"], lps[4]["H"]])


## Jump to drawn-frame station anchors of Oidong, High Rift Mirror, and Opal Valley's 5 stations
func _sphere_biomes() -> void:
	var targets := [
		["oidong_valley", "res://data/xanadu-sphere/biomes/oidong_valley.json", "valley", 48.0, 5.0],
		["oidong_lotus_mirror", "res://data/xanadu-sphere/biomes/oidong_valley.json", "lotus-mirror", 52.0, 5.0],
		["highrift_mirror", "res://data/xanadu-sphere/biomes/high_rift.json", "mirror", 55.0, 6.0],
		["opal_glacier", "res://data/xanadu-sphere/biomes/opal_valley.json", "glacier", 42.0, 4.0],
		["opal_upperbed", "res://data/xanadu-sphere/biomes/opal_valley.json", "upperbed", 44.0, 4.5],
		["opal_middlebed", "res://data/xanadu-sphere/biomes/opal_valley.json", "middlebed", 46.0, 5.0],
		["opal_lowerbed", "res://data/xanadu-sphere/biomes/opal_valley.json", "lowerbed", 48.0, 5.0],
		["opal_riftmouth", "res://data/xanadu-sphere/biomes/opal_valley.json", "riftmouth", 48.0, 5.5],
	]
	for t: Array in targets:
		var lbl := str(t[0])
		if not only_keys.is_empty() and not only_keys.has(lbl):
			continue
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(str(t[1])))
		if not (doc is Dictionary):
			continue
		var st_d: Dictionary = (doc as Dictionary).get("stations", {})
		var skey := str(t[2])
		if not st_d.has(skey):
			continue
		var dr: Array = (st_d[skey] as Dictionary)["drawn"]
		shots.append(["sphere_" + lbl, Vector2(float(dr[0]), float(dr[1])), float(t[3]), float(t[4])])
	print("lplant sphere_biomes: queued %d station anchors" % shots.size())


func _count_live_flora_tris(fl: Object) -> Dictionary:
	var pools: Dictionary = fl.get("tile_pools")
	var protos: Dictionary = fl.get("protos")
	var SwapS: Script = load("res://krator/lplant/lplant_swap.gd")
	var tree_inst := 0
	var tree_tris := 0
	var fruit_trees_hero := 0
	var fruit_trees_mid := 0
	var fruit_count_hero := 0
	var fruit_count_mid := 0
	var fruit_tris_hero := 0
	var fruit_tris_mid := 0
	var eye_xz := spot
	for tk_v: Variant in pools.keys():
		var tk := str(tk_v)
		if tk.contains("@s") and (pools[tk_v] as Array).size() > 1:
			pass
		var pk := tk.get_slice("@", 0)
		if pk.begins_with("ug|"):
			continue
		var nodes: Array = pools[tk_v]
		if nodes.is_empty():
			continue
		var mmi0 := nodes[0] as MultiMeshInstance3D
		if mmi0 == null or not mmi0.visible or mmi0.multimesh == null:
			continue
		var mm := mmi0.multimesh
		var cnt := mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
		if cnt <= 0:
			continue
		tree_inst += cnt
		var pr: Dictionary = protos.get(pk, {})
		var parts: Array = pr.get("parts", [])
		var near_25 := 0
		var mid_95 := 0
		for ii in cnt:
			var d := Vector2(mm.get_instance_transform(ii).origin.x, mm.get_instance_transform(ii).origin.z).distance_to(eye_xz)
			if d < 25.0:
				near_25 += 1
			elif d < 95.0:
				mid_95 += 1
		for pt_v: Variant in parts:
			var pt: Dictionary = pt_v
			var m := pt.get("mesh") as Mesh
			if m == null:
				continue
			var tr := int(SwapS.call("_tri_count", m))
			if bool(pt.get("lplant_fruit", false)):
				var flod := int(pt.get("fruit_lod", 0))
				var fc := int(pt.get("fruit_count", 0))
				if flod == 0:
					fruit_trees_hero += near_25
					fruit_count_hero += near_25 * fc
					fruit_tris_hero += near_25 * tr
				else:
					fruit_trees_mid += mid_95
					fruit_count_mid += mid_95 * fc
					fruit_tris_mid += mid_95 * tr
			else:
				tree_tris += cnt * tr
	return {
		"tree_instances": tree_inst,
		"tree_tris": tree_tris,
		"fruit_trees_hero_25m": fruit_trees_hero,
		"fruit_trees_mid_95m": fruit_trees_mid,
		"fruit_items_hero": fruit_count_hero,
		"fruit_items_mid": fruit_count_mid,
		"fruit_items_total": fruit_count_hero + fruit_count_mid,
		"fruit_tris_hero": fruit_tris_hero,
		"fruit_tris_mid": fruit_tris_mid,
		"fruit_tris_total": fruit_tris_hero + fruit_tris_mid,
	}