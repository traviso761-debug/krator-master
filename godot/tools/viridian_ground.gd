extends SceneTree
## Misṭ-Gārḍan's ground (settlements/viridian/world/lay_estate.js reads it; settlements/theodiga/PLAN-PROVINCE.md P6): the Xanadu
## sphere's drawn ground round the estate's pin (towns.json `sviridian001`, sphere x 4000, z 44000), sampled in the ESTATE'S
## FRAME: the page's (settlements/viridian/targets/estate), x east up the hollow, z south, metres from the pin, y the region's
## own height_at, so the estate stands on the ground Godot draws.
##   & <godot> --headless --path godot --script res://tools/viridian_ground.gd '--' --drawn --no-flora --no-grass --no-life
## (--drawn, as the gallery's sphere 01 opens: the estate at the pin's drawn point, the record's scene seat sx, sz)
## Writes res://data/viridian/estate-ground.json (the grid's frame, the pin's seat) and estate-ground.bin (int16 decimetres
## over the datum, z rows of x; -32768 where the region has no ground).
## `--features` writes, beside them and leaving the ground's bin as it is, what the estate's villages need to keep off water
## (settlements/viridian/world/lay_villages.js): estate-ground-lakes.bin (a uint8 grid on the bake's, its lake ids and levels over
## the datum in estate-ground-features.json `lakes`), and the region's streams (`rivers`) and the drawn world's trails and named
## rivers (`idx_trails`, `idx_rivers`: [x, z, y over the datum]) within the window and a kilometre round it.

const TABLE_ID := "sviridian001"
const X0 := -3000.0
const X1 := 5000.0
const Z0 := -3000.0
const Z1 := 3000.0
const STEP := 8.0
const OUT := "res://data/viridian/estate-ground"

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 12:
		return false
	var region: RefCounted = scene.get("region")
	var anchor: Node3D = scene.get("anchor")
	var rec: Dictionary = scene.call("town_record", TABLE_ID)
	if region == null or anchor == null or rec.is_empty():
		push_error("viridian_ground: no region, anchor or town record %s" % TABLE_ID)
		quit(1)
		return true
	var groot: Node3D = region.get("root")
	var sc := Vector2(float(rec["sx"]), float(rec["sz"]))   # the record's seat in the scene frame (the drawn point under --drawn)
	var F := Transform3D(Basis.IDENTITY, Vector3(sc.x, 0.0, sc.y))
	var to_region := groot.global_transform.affine_inverse() * anchor.global_transform * F
	var p0 := to_region * Vector3.ZERO
	var datum := float(region.call("height_at", p0.x, p0.z))
	if OS.get_cmdline_user_args().has("--features"):
		_features(region, anchor, groot, F, to_region, datum)
		OS.kill(OS.get_process_id())
		return true
	var nx := int(round((X1 - X0) / STEP)) + 1
	var nz := int(round((Z1 - Z0) / STEP)) + 1
	var buf := PackedByteArray()
	buf.resize(nx * nz * 2)
	var lo := INF
	var hi := -INF
	var i := 0
	for iz in range(nz):
		var z := Z0 + iz * STEP
		for ix in range(nx):
			var x := X0 + ix * STEP
			var g0 := to_region * Vector3(x, 0.0, z)
			var y := float(region.call("height_at", g0.x, g0.z)) - g0.y - datum
			var q := -32768
			if is_finite(y):
				q = clampi(int(round(y * 10.0)), -32767, 32767)
				lo = minf(lo, y)
				hi = maxf(hi, y)
			buf.encode_s16(i * 2, q)
			i += 1
	var meta := {"format": "krator-viridian-estate-ground", "version": 1, "from": "godot/tools/viridian_ground.gd",
		"frame": "the estate's (the page's): x east up the hollow, z south, metres from the pin; y over the datum (the pin's ground)",
		"table_id": TABLE_ID, "origin_sphere": [float(rec["x"]), float(rec["z"])], "origin_scene": [sc.x, sc.y],
		"drawn": OS.get_cmdline_user_args().has("--drawn"), "rot_rad": 0.0, "datum_m": datum,
		"x0": X0, "z0": Z0, "step": STEP, "nx": nx, "nz": nz, "unit": "int16 decimetres over the datum, z rows of x",
		"lo": lo, "hi": hi, "seat_m": float(rec.get("seat_m", 0.0))}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT.get_base_dir()))
	var f := FileAccess.open(OUT + ".bin", FileAccess.WRITE)
	f.store_buffer(buf)
	f.close()
	var fj := FileAccess.open(OUT + ".json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(meta, "  "))
	fj.close()
	print("viridian_ground: %d x %d at %.0f m, y %.1f..%.1f over the datum %.1f" % [nx, nz, STEP, lo, hi, datum])
	quit(0)
	return true


## the lakes, streams and trails over the bake's window (`--features`); the ground's bin is left as it is
func _features(region: RefCounted, anchor: Node3D, groot: Node3D, F: Transform3D, to_region: Transform3D, datum: float) -> void:
	var nx := int(round((X1 - X0) / STEP)) + 1
	var nz := int(round((Z1 - Z0) / STEP)) + 1
	var lk := PackedByteArray()
	lk.resize(nx * nz)
	var lake_ids: Array = []
	# a lake is drawn past lake_at's answer: a small lake as one sheet flooded from its rows' boxes over any ground under its level
	# up to SHEET_REACH out (xa_region_ground.gd _lake_sheet); the lakes whose boxes, so grown, touch the window, each such cell
	# taken as the lake's (wider than the flood, which keeps to ground joined to the rows: the safe side for a building)
	var reach := 40.0
	var near_lakes: Array = []
	var c0 := to_region * Vector3(X0, 0.0, Z0)
	var c1 := to_region * Vector3(X1, 0.0, Z1)
	var wb := Rect2(Vector2(minf(c0.x, c1.x), minf(c0.z, c1.z)), Vector2(absf(c1.x - c0.x), absf(c1.z - c0.z))).grow(reach + 100.0)
	for L_v: Variant in (region.get("region_lakes") as Array):
		var Lr: Dictionary = L_v
		var b: Array = Lr.get("box", [])
		if b.size() == 4 and wb.intersects(Rect2(Vector2(float(b[0]), float(b[1])), Vector2(float(b[2]) - float(b[0]), float(b[3]) - float(b[1])))):
			near_lakes.append(Lr)
	var i := 0
	for iz in range(nz):
		var z := Z0 + iz * STEP
		for ix in range(nx):
			var x := X0 + ix * STEP
			var g0 := to_region * Vector3(x, 0.0, z)
			var L: Dictionary = region.call("lake_at", g0.x, g0.z)
			if L.is_empty():
				var gh := float(region.call("height_at", g0.x, g0.z))
				for Lr_v: Variant in near_lakes:
					var Lr: Dictionary = Lr_v
					var b: Array = Lr["box"]
					if gh < float(Lr["level"]) and g0.x >= float(b[0]) - reach and g0.x <= float(b[2]) + reach and g0.z >= float(b[1]) - reach and g0.z <= float(b[3]) + reach:
						L = Lr
						break
			if not L.is_empty():
				var key := "%s@%.1f" % [str(L.get("id", "?")), float(L.get("level", 0.0)) - g0.y - datum]
				var li := lake_ids.find(key)
				if li < 0 and lake_ids.size() < 254:
					lake_ids.append(key)
					li = lake_ids.size() - 1
				lk[i] = li + 1
			i += 1
	var to_est := to_region.affine_inverse()
	var wx0 := X0 - 1000.0
	var wz0 := Z0 - 1000.0
	var wx1 := X1 + 1000.0
	var wz1 := Z1 + 1000.0
	var inside := func(x: float, z: float) -> bool: return x >= wx0 and x <= wx1 and z >= wz0 and z <= wz1
	var rivers: Array = []
	for S_v: Variant in (region.get("region_streams") as Array):
		var S: Dictionary = S_v
		var P: Array = []
		for p_v: Variant in (S["pts"] as Array):
			var q3 := to_est * Vector3(float(p_v[0]), 0.0, float(p_v[1]))
			if inside.call(q3.x, q3.z):
				P.append([snappedf(q3.x, 0.1), snappedf(q3.z, 0.1)])
		if P.size() > 1:
			rivers.append({"id": str(S["id"]), "name": str(S.get("name", "")), "pts": P})
	var meta := {"format": "krator-viridian-estate-features", "version": 1, "from": "godot/tools/viridian_ground.gd --features",
		"ground": "estate-ground.json", "x0": X0, "z0": Z0, "step": STEP, "nx": nx, "nz": nz, "lakes": lake_ids, "rivers": rivers}
	# the drawn world's trails and named rivers: the sphere's frame through the scene's (the pin's seat F) into the estate's
	var to_est_s := F.affine_inverse()
	for kind: String in ["trails", "rivers"]:
		var L2: Array = []
		for t_v: Variant in ((region.get("idx") as Dictionary).get(kind, []) as Array):
			var T: Dictionary = t_v
			var P2: Array = []
			for p_v: Variant in (T["pts"] as Array):
				var p: Array = p_v
				var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
				var q3 := to_est_s * Vector3(sc.x, 0.0, sc.y)
				if inside.call(q3.x, q3.z):
					var g := to_region * Vector3(q3.x, 0.0, q3.z)
					P2.append([snappedf(q3.x, 0.1), snappedf(q3.z, 0.1), snappedf(float(region.call("height_at", g.x, g.z)) - g.y - datum, 0.1)])
			if P2.size() < 2:
				continue
			var rec := {"pts": P2}
			for k: String in ["id", "name", "from", "to", "w"]:
				if T.has(k):
					rec[k] = T[k]
			L2.append(rec)
		meta["idx_" + kind] = L2
	var fl := FileAccess.open(OUT + "-lakes.bin", FileAccess.WRITE)
	fl.store_buffer(lk)
	fl.close()
	var fj := FileAccess.open(OUT + "-features.json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(meta, "  "))
	fj.close()
	print("viridian_ground --features: %d lakes, %d streams, %d trails, %d named rivers" % [lake_ids.size(), rivers.size(),
		(meta["idx_trails"] as Array).size(), (meta["idx_rivers"] as Array).size()])
