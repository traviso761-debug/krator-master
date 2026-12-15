extends SceneTree
## Misṭ-Gārḍan's ground (settlements/viridian/world/lay_estate.js reads it; settlements/theodiga/PLAN-PROVINCE.md P6): the Xanadu
## sphere's drawn ground round the estate's pin (towns.json `sviridian001`, sphere x 4000, z 44000), sampled in the ESTATE'S
## FRAME: the page's (settlements/viridian/targets/estate), x east up the hollow, z south, metres from the pin, y the region's
## own height_at, so the estate stands on the ground Godot draws.
##   & <godot> --headless --path godot --script res://tools/viridian_ground.gd '--' --drawn --no-flora --no-grass --no-life
## (--drawn, as the gallery's sphere 01 opens: the estate at the pin's drawn point, the record's scene seat sx, sz)
## Writes res://data/viridian/estate-ground.json (the grid's frame, the pin's seat) and estate-ground.bin (int16 decimetres
## over the datum, z rows of x; -32768 where the region has no ground).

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
