extends RefCounted
## Misṭ-Gārḍan (`sviridian001`, the Order of Viridian Thought's head house and tea estate) mounted in the Xanadu Sphere open world
## (settlements/theodiga/PLAN-PROVINCE.md P6), as Thalaba's is (xa_thalaba_mount.gd):
##   - its frame `xf` the pin's (towns.json's sphere x, z to the scene; y the bake's datum, the pin's ground), so the estate's
##     records (estate-laid.json, the estate's frame) stand on the ground the bake sampled (godot/tools/viridian_ground.gd);
##   - the region's ground cut to the pads (`cut_record`s, the lake towns' cut: krator/xa_region_ground.gd set_town_cuts,
##     xsphere/xs_lake_mount.gd cut_h), weighted in within CUT_NEAR of a pad, so the open world's ground and the estate's agree;
##   - the wild plants kept off its lots, pads, courts and ways (keep_plants: flora.trail_bins);
##   - built on a worker within mount_r of its centre, dropped past drop_r.
const KWorkers := preload("res://krator/kworkers.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XaEstate := preload("res://xanadu/xa_viridian_estate.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")

const LAID_PATH := "res://data/viridian/estate-laid.json"
## the estate's villages (settlements/viridian/world/lay_villages.js): the valley village and the tea-road village in the pin's
## frame, drawn by Theodiga's village drawer on the estate's bake; the dry garden's grange (the estate's own pack) in the placed
## frame, drawn by the estate's drawer
const XaTown := preload("res://xanadu/xa_theodiga_town.gd")
const XaFields := preload("res://xanadu/xa_fields.gd")
const XaBridges := preload("res://xanadu/xa_bridges.gd")
const VILLAGES := "res://data/viridian/villages-laid.json"
const GRANGE := "res://data/viridian/grange-laid.json"
const TABLE_ID := "sviridian001"
const CUT_KEY := "viridian_pads"
const CUT_NEAR := 16.0     # past a pad's skirt, the cut's weight eases out over one 20 m cell
const CUT_CELL := 4.0      # the cut's own grid (the bake's ground is 8 m)
const CLUSTER := 260.0     # pads within this of each other share a cut grid

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var xf := Transform3D.IDENTITY
var xf_pin := Transform3D.IDENTITY   # the pin's frame (the villages'): xf before the placement
var villages: RefCounted = null
var grange: RefCounted = null
var centre := Vector3.ZERO
var mount_r := 4000.0
var drop_r := 7111.0
var cut_records: Array = []
var town: RefCounted = null
var node: Node3D = null
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0, "cuts": 0}
var _task := -1
var _job: Dictionary = {}
var _failed := false


func setup(p_region: RefCounted, p_holder: Node3D, table: Array) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	if not (doc is Dictionary) or bool(((doc as Dictionary).get("frame", {}) as Dictionary).get("stand_in", false)):
		return false
	laid = doc as Dictionary
	var fr: Dictionary = laid["frame"]
	# the pin's seat: the town record's (sx, sz: its drawn point under --drawn, as the bake took it), else the bake's own
	var os_sc: Array = fr.get("origin_scene", [])
	var sc := Vector2(float(os_sc[0]), float(os_sc[1])) if os_sc.size() == 2 else Vector2.ZERO
	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = float(r.get("mount_r", mount_r))
			drop_r = float(r.get("drop_r", drop_r))
			if r.has("sx"):
				sc = Vector2(float(r["sx"]), float(r["sz"]))
			break
	xf = Transform3D(Basis(Vector3.UP, float(fr.get("rot_rad", 0.0))), Vector3(sc.x, float(fr["datum_m"]), sc.y))
	xf_pin = xf
	# the placement (lay_estate.js PLACE): the estate's core set down off the scarp's face, a centre and a turn in the pin's frame
	var pl: Dictionary = fr.get("place", {})
	if not pl.is_empty():
		xf = xf * Transform3D(Basis(Vector3.UP, float(pl.get("rot", 0.0))), Vector3(float(pl.get("cx", 0.0)), 0.0, float(pl.get("cz", 0.0))))
	# the centre: the head house's bench (the lots' mean, the far places left out)
	var c := Vector3.ZERO
	var n := 0
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if absf(float(L["x"])) < 1000.0:
			c += Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
			n += 1
	centre = c / maxf(1.0, float(n))
	_make_cuts()
	return true


## the pads' cut, one grid a cluster of pads (the bench and its court, the works and the lines; the spring; the shelter; the
## hermitages): its value the estate's ground (EstateGround: the bake's with the pads blended in), its weight 1 within the pad's
## skirt and CUT_NEAR, 0 elsewhere
func _make_cuts() -> void:
	var vr_ck := ""
	if KBuildCache.enabled():
		vr_ck = KBuildCache.key(["xa_viridian_cuts_v1", xf, xf_pin, OS.get_cmdline_user_args().has("--no-viridian-villages"), KBuildCache.dir_stat("res://data/viridian"), KBuildCache.file_hash("res://xanadu/xa_viridian_mount.gd")], ["res://krator/kbuild_cache.gd"])
		var cr := KBuildCache.load_entry("xa_viridian_cuts", vr_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			var cd: Dictionary = cr.get_meta("d")
			cut_records = cd.get("cuts", [])
			if cd.has("field_cuts"):
				stats["field_cuts"] = int(cd["field_cuts"])
			stats["cuts"] = cut_records.size()
			return
	var E := XaEstate.new()
	if not E.load_data():
		return
	cut_records.clear()
	_cuts_of(E.ground, laid.get("pads", []) as Array)
	# the grange's pad (2026-12-16: never cut before, so its lodge stood in the uncut slope, the ground over its floor), from
	# the grange's own ground (its pad blended in), in the same placed frame
	if FileAccess.file_exists(GRANGE) and not OS.get_cmdline_user_args().has("--no-viridian-villages"):
		var Gr := XaEstate.new()
		Gr.laid_file = "grange-laid.json"
		if Gr.load_data():
			_cuts_of(Gr.ground, (Gr.get("laid") as Dictionary).get("pads", []) as Array)
		# the villages' farmland (xanadu/xa_fields.gd cut_records): the open world's ground under the fields and paddies held to
		# the estate's bake they are laid on (the pin's frame)
		_cut_fields()
	stats["cuts"] = cut_records.size()
	if vr_ck != "" and not cut_records.is_empty():
		var sr := Resource.new()
		sr.set_meta("d", {"cuts": cut_records, "field_cuts": int(stats.get("field_cuts", 0))})
		KBuildCache.save_entry("xa_viridian_cuts", vr_ck, sr)


func _cut_fields() -> void:
	if not FileAccess.file_exists(VILLAGES):
		return
	var D: Variant = JSON.parse_string(FileAccess.get_file_as_string(VILLAGES))
	if not (D is Dictionary) or (((D as Dictionary).get("fields", []) as Array).is_empty() and ((D as Dictionary).get("ways", []) as Array).is_empty()):
		return
	var G := XaTown.TownGround.new()
	if not G.load_from("res://data/viridian/estate-ground"):
		return
	var groot: Node3D = region.get("root")
	var to_region := xf_pin
	if groot != null and groot.is_inside_tree() and holder.is_inside_tree():
		to_region = groot.global_transform.affine_inverse() * holder.global_transform * xf_pin
	var recs := XaFields.cut_records((D as Dictionary).get("fields", []) as Array, G, to_region, CUT_KEY + ":fields", CUT_CELL, 4.0, 24.0,
		(D as Dictionary).get("ways", []) as Array)    # (the villages' lanes, roads and tracks held to the bake too)
	cut_records.append_array(recs)
	stats["field_cuts"] = recs.size()


func _cuts_of(G: RefCounted, pads: Array) -> void:
	var groot: Node3D = region.get("root")
	var to_region := xf
	if groot != null and groot.is_inside_tree() and holder.is_inside_tree():
		to_region = groot.global_transform.affine_inverse() * holder.global_transform * xf
	var groups: Array = []
	for p_v: Variant in pads:
		var p: Dictionary = p_v
		var r := Rect2(float(p["x0"]), float(p["z0"]), float(p["x1"]) - float(p["x0"]), float(p["z1"]) - float(p["z0"])).grow(float(p["skirt"]) + CUT_NEAR)
		var hit := -1
		for gi in range(groups.size()):
			var gr: Rect2 = groups[gi]
			if gr.grow(CLUSTER).intersects(r):
				hit = gi
				break
		if hit < 0:
			groups.append(r)
		else:
			var gh: Rect2 = groups[hit]
			groups[hit] = gh.merge(r)
	# a merge may join two groups: merge until none overlap
	var changed := true
	while changed:
		changed = false
		for i in range(groups.size()):
			for j in range(i + 1, groups.size()):
				var ga: Rect2 = groups[i]
				var gb: Rect2 = groups[j]
				if ga.grow(CLUSTER).intersects(gb):
					groups[i] = ga.merge(gb)
					groups.remove_at(j)
					changed = true
					break
			if changed:
				break
	var cc := float(XsLakeMount.CUT_CELL)
	for gi in range(groups.size()):
		var R: Rect2 = groups[gi]
		var cen := R.get_center()
		var ghalf := ceilf(maxf(R.size.x, R.size.y) * 0.5 / cc) * cc + cc
		var gn := int(round(2.0 * ghalf / CUT_CELL)) + 1
		var grid := PackedFloat32Array()
		grid.resize(gn * gn)
		for j in range(gn):
			for i in range(gn):
				grid[j * gn + i] = float(G.call("height_at", cen.x - ghalf + i * CUT_CELL, cen.y - ghalf + j * CUT_CELL))
		var mn := int(round(2.0 * ghalf / cc)) + 1
		var mask := PackedFloat32Array()
		mask.resize(mn * mn)
		for p_v: Variant in pads:
			var p: Dictionary = p_v
			var reach := float(p["skirt"]) + CUT_NEAR
			for j in range(mn):
				var z := cen.y - ghalf + j * cc
				var dz := maxf(maxf(float(p["z0"]) - z, 0.0), z - float(p["z1"]))
				if dz > reach:
					continue
				for i in range(mn):
					var x := cen.x - ghalf + i * cc
					var dx := maxf(maxf(float(p["x0"]) - x, 0.0), x - float(p["x1"]))
					if sqrt(dx * dx + dz * dz) <= reach:
						mask[j * mn + i] = 1.0
		var bx := Rect2(Vector2(to_region.origin.x, to_region.origin.z), Vector2.ZERO)
		for sx: float in [-ghalf, ghalf]:
			for sz: float in [-ghalf, ghalf]:
				var p3 := to_region * Vector3(cen.x + sx, 0.0, cen.y + sz)
				bx = bx.expand(Vector2(p3.x, p3.z))
		cut_records.append({"key": CUT_KEY + ":" + str(cut_records.size()), "pin": Vector2(to_region.origin.x, to_region.origin.z),
			"rot": to_region.basis.get_euler().y + PI, "c0": cen.x, "c1": cen.y, "level": to_region.origin.y, "grid": grid, "gn": gn,
			"gcell": CUT_CELL, "ghalf": ghalf, "mn": mn, "mask": mask, "box": bx})


## the wild trees and bushes kept off the estate (into the flora's trail_bins, its 4 m cells in the scene frame): its lots, its
## pads and paved courts, its ways
func keep_plants(flora: Object) -> void:
	if flora == null or laid.is_empty():
		return
	_keep_plants_of(flora, laid, xf)
	# the villages (the pin's frame) and the grange (the placed frame): their lots, greens and ways
	for pair: Array in [[VILLAGES, xf_pin], [GRANGE, xf]]:
		if FileAccess.file_exists(pair[0]) and not OS.get_cmdline_user_args().has("--no-viridian-villages"):
			var D: Variant = JSON.parse_string(FileAccess.get_file_as_string(pair[0]))
			if D is Dictionary:
				_keep_plants_of(flora, D as Dictionary, pair[1])


## THE SWARD KEPT OUT (2026-12-16; xanadu_open's _register_town_grass_paving, as Theodiga's mount `paving`): the estate's, the
## villages' and the grange's lots and ways as [{xf, lots, ways}] (ways' points [x, z]), so no grass grows on a floor. Before
## it the meadow sward stood waist-high in the grange lodge's hall and poked through the works' floors
func paving_sets() -> Array:
	var out: Array = []
	if laid.is_empty():
		return out
	var docs: Array = [[laid, xf]]
	if not OS.get_cmdline_user_args().has("--no-viridian-villages"):
		for pair: Array in [[VILLAGES, xf_pin], [GRANGE, xf]]:
			if FileAccess.file_exists(pair[0]):
				var D: Variant = JSON.parse_string(FileAccess.get_file_as_string(pair[0]))
				if D is Dictionary:
					docs.append([D, pair[1]])
	for dp: Array in docs:
		var doc: Dictionary = dp[0]
		var ways: Array = []
		for w_v: Variant in (doc.get("ways", []) as Array):
			var w: Dictionary = (w_v as Dictionary).duplicate()
			var p2: Array = []
			for p_v: Variant in (w.get("pts", []) as Array):
				var p: Array = p_v
				p2.append([float(p[0]), float(p[2])] if p.size() >= 3 else [float(p[0]), float(p[1])])
			w["pts"] = p2
			ways.append(w)
		# the villages' fields (xanadu/xa_fields.gd box_of): no sward in a crop
		var lots: Array = (doc.get("lots", []) as Array).duplicate()
		lots.append_array(XaFields.boxes(doc.get("fields", []) as Array))
		out.append({"xf": dp[1], "lots": lots, "ways": ways})
	return out


func _keep_plants_of(flora: Object, doc: Dictionary, X: Transform3D) -> void:
	var tb: Dictionary = flora.get("trail_bins")
	var cell := 4.0
	var stamp := func(x: float, z: float) -> void:
		var q := X * Vector3(x, 0.0, z)
		tb[Vector2i(floori(q.x / cell), floori(q.z / cell))] = true
	var rect := func(x0: float, z0: float, x1: float, z1: float) -> void:
		var x := x0
		while x <= x1 + 0.01:
			var z := z0
			while z <= z1 + 0.01:
				stamp.call(x, z)
				z += 2.0
			x += 2.0
	var plots: Array = (doc.get("lots", []) as Array).duplicate()
	plots.append_array(XaFields.boxes(doc.get("fields", []) as Array))
	for L_v: Variant in plots:
		var L: Dictionary = L_v
		var ry := float(L.get("ry", 0.0))
		var w := float(L.get("w", 8.0)) + 4.0
		var d := float(L.get("d", 8.0)) + 4.0
		var u := -w * 0.5
		while u <= w * 0.5 + 0.01:
			var v := -d * 0.5
			while v <= d * 0.5 + 0.01:
				stamp.call(float(L["x"]) + u * cos(ry) + v * sin(ry), float(L["z"]) - u * sin(ry) + v * cos(ry))
				v += 2.0
			u += 2.0
	# the tea's rows: each hedge's cell, so the wild plants stay out of the gardens
	for row_v: Variant in (doc.get("hedges", []) as Array):
		for h_v: Variant in (row_v as Array):
			var hq: Array = h_v
			stamp.call(float(hq[0]), float(hq[1]))
	for p_v: Variant in (doc.get("pads", []) as Array):
		var p: Dictionary = p_v
		rect.call(float(p["x0"]), float(p["z0"]), float(p["x1"]), float(p["z1"]))
	for b_v: Variant in (doc.get("paved", []) as Array):
		var b: Array = b_v
		rect.call(float(b[0]), float(b[1]), float(b[2]), float(b[3]))
	# a village's green (lay_villages.js `villages[].green`: centre, w, d, ry)
	for v_v: Variant in (doc.get("villages", []) as Array):
		var gr: Variant = (v_v as Dictionary).get("green", null)
		if not (gr is Dictionary):
			continue
		var G: Dictionary = gr
		var gry := float(G.get("ry", 0.0))
		var gu := -float(G["w"]) * 0.5
		while gu <= float(G["w"]) * 0.5 + 0.01:
			var gv := -float(G["d"]) * 0.5
			while gv <= float(G["d"]) * 0.5 + 0.01:
				stamp.call(float(G["x"]) + gu * cos(gry) + gv * sin(gry), float(G["z"]) - gu * sin(gry) + gv * cos(gry))
				gv += 2.0
			gu += 2.0
	for w_v: Variant in (doc.get("ways", []) as Array):
		var wd: Dictionary = w_v
		var half := float(wd.get("w", 4.0)) * 0.5 + 1.2
		var pts: Array = wd["pts"]
		for i in range(1, pts.size()):
			var a := Vector2(float(pts[i - 1][0]), float(pts[i - 1][2]))
			var c := Vector2(float(pts[i][0]), float(pts[i][2]))
			if a.distance_to(c) < 0.05:
				continue
			var nrm := (c - a).normalized().orthogonal()
			var m := maxi(1, int(ceil(a.distance_to(c) / 2.0)))
			for q in range(m + 1):
				var e := a.lerp(c, float(q) / float(m))
				var s := -half
				while s <= half + 0.01:
					stamp.call(e.x + nrm.x * s, e.y + nrm.y * s)
					s += 2.0
	stats["keep_bins"] = tb.size()


func distance_to(cam_global: Vector3) -> float:
	return (holder.global_transform * xf * centre).distance_to(cam_global) if holder != null and holder.is_inside_tree() else INF


## each frame: a finished build added, a new one started within mount_r, the estate dropped past drop_r
func update(cam_global: Vector3) -> void:
	if holder == null:
		return
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
	var d := distance_to(cam_global)
	if node == null and d < mount_r and not _failed:
		_start()
		_task = KWorkers.track(WorkerThreadPool.add_task(_build.bind(_job), false, "viridian estate"), "viridian estate")
	elif node != null and d > drop_r:
		node.queue_free()
		node = null
		town = null
		villages = null
		grange = null
		stats["dropped"] += 1


## at once on the main thread (a shot's jump, a test)
func mount_now() -> void:
	if node != null or holder == null:
		return
	_start()
	_build(_job)
	_finish()


## the open world's heights by the streams under the villages' ways (XaBridges.bank_heights): 0.7 s, so the build's worker reads
## them (2026-12-24; height_at is the plants' workers' too). The frames are taken here, on the main thread, as the build starts
func _bank_frame() -> Dictionary:
	if region == null or holder == null or not holder.is_inside_tree() or not FileAccess.file_exists(VILLAGES) \
			or OS.get_cmdline_user_args().has("--no-viridian-villages"):
		return {}
	var groot: Node3D = region.get("root")
	if groot == null or not groot.is_inside_tree():
		return {}
	return {"to": groot.global_transform.affine_inverse() * holder.global_transform * xf_pin}


func _bank_over(F: Dictionary) -> Dictionary:
	if F.is_empty():
		return {}
	var V: Variant = JSON.parse_string(FileAccess.get_file_as_string(VILLAGES))
	var FEj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/viridian/estate-ground-features.json"))
	if not (V is Dictionary) or not (FEj is Dictionary):
		return {}
	return XaBridges.bank_heights((V as Dictionary).get("ways", []), (FEj as Dictionary).get("rivers", []), region, F["to"])


func _start() -> void:
	var nd := Node3D.new()
	nd.name = "ViridianEstate"
	nd.transform = xf
	_job = {"node": nd, "t0": Time.get_ticks_msec(), "bank": _bank_frame()}


func _build(J: Dictionary) -> void:
	var T := XaEstate.new()
	if not T.load_data():
		return
	T.build(J["node"])
	J["town"] = T
	# --no-viridian-villages: the estate alone
	if OS.get_cmdline_user_args().has("--no-viridian-villages"):
		return
	if FileAccess.file_exists(GRANGE):
		var Gr := XaEstate.new()
		Gr.laid_file = GRANGE.get_file()
		if Gr.load_data():
			var gn := Node3D.new()
			gn.name = "ViridianGrange"
			(J["node"] as Node3D).add_child(gn)
			Gr.build(gn)
			J["grange"] = Gr
	if FileAccess.file_exists(VILLAGES):
		var Vt := XaTown.new()
		Vt.data_dir = "res://data/viridian/"
		Vt.laid_file = VILLAGES.get_file()
		Vt.ground_base = "res://data/viridian/estate-ground"
		J["over"] = _bank_over(J["bank"])
		Vt.ground_over = J["over"]
		if Vt.load_data():
			var vn := Node3D.new()
			vn.name = "ViridianVillages"
			# in the pin's frame: under the estate's node, the placement undone
			vn.transform = xf.affine_inverse() * xf_pin
			(J["node"] as Node3D).add_child(vn)
			Vt.build(vn)
			J["villages"] = Vt


func _finish() -> void:
	if _job.is_empty() or _job.get("town") == null:
		if not _job.is_empty():
			_failed = true
			stats["failed"] += 1
			push_warning("xa_viridian_mount: the estate did not build (res://data/viridian/estate-laid.json, estate-ground.bin)")
		_job = {}
		return
	node = _job["node"]
	town = _job["town"]
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["estate"] = (town.get("stats") as Dictionary).duplicate()
	stats["bank_nodes"] = (_job.get("over", {}) as Dictionary).size()
	villages = _job.get("villages", null)
	grange = _job.get("grange", null)
	if villages != null:
		stats["villages"] = (villages.get("stats") as Dictionary).duplicate()
	if grange != null:
		stats["grange"] = (grange.get("stats") as Dictionary).duplicate()
	_job = {}
