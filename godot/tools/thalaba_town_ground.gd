extends SceneTree
## Thalaba's town ground cut out from the Xanadu sphere's live drawn world (xanadu_open.tscn --drawn):
## samples region.height_at (with lakes, rivers, and carves active) in Thalaba's north-aligned upland frame
## centered on drawn point shvo49k0y2 (+x east across the Bench, -x west down the Pher/Qol road,
## -z north up the riser toward Godshearth's spillway gorge & Gadz-Phol, +z south toward the Pher mule path;
## y in metres relative to datum_m = round(pin_y)).
##   & <godot> --headless --path godot --script res://tools/thalaba_town_ground.gd '--' --drawn --no-flora --no-grass --no-life
## Writes res://data/thalaba/town-ground.json and res://data/thalaba/town-ground.bin (int16 decimetres relative to datum_m).

const TABLE_ID := "shvo49k0y2"
const X0 := -1200.0
const X1 := 1200.0
const Z0 := -1400.0
const Z1 := 1000.0
const STEP := 4.0
const OUT_DIR := "res://data/thalaba"
const OUT := "res://data/thalaba/town-ground"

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
	if region == null or not bool(region.get("drawn")):
		push_error("thalaba_town_ground: drawn ground not active (run with '--' --drawn)")
		quit(1)
		return true
	var pin_sp: Vector2 = region.call("drawn_point", TABLE_ID)
	if not is_finite(pin_sp.x):
		push_error("thalaba_town_ground: no drawn_point for %s" % TABLE_ID)
		quit(1)
		return true
	var pin_sc: Vector2 = region.call("sphere_to_scene", pin_sp.x, pin_sp.y)
	var pin_h := float(region.call("height_at", pin_sc.x, pin_sc.y))
	var datum_m := roundf(pin_h)

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var nx := int(round((X1 - X0) / STEP)) + 1
	var nz := int(round((Z1 - Z0) / STEP)) + 1
	var buf := PackedByteArray()
	buf.resize(nx * nz * 2)
	var lo := INF
	var hi := -INF
	var i := 0
	for iz in range(nz):
		var z := Z0 + float(iz) * STEP
		for ix in range(nx):
			var x := X0 + float(ix) * STEP
			var h := float(region.call("height_at", pin_sc.x + x, pin_sc.y + z))
			var y := h - datum_m
			var q := -32768
			if is_finite(y):
				q = clampi(int(round(y * 10.0)), -32767, 32767)
				lo = minf(lo, y)
				hi = maxf(hi, y)
			buf.encode_s16(i * 2, q)
			i += 1
	var meta := {
		"format": "krator-thalaba-town-ground",
		"version": 1,
		"from": "godot/tools/thalaba_town_ground.gd",
		"id": TABLE_ID,
		"name": "Thalaba",
		"frame": "north-aligned at drawn pin: +x east, -x west, -z north (up riser toward Godshearth), +z south, y metres relative to datum_m",
		"datum_m": datum_m,
		"pin_height_m": snappedf(pin_h, 0.01),
		"rot_rad": 0.0,
		"drawn_pin_sphere": [snappedf(pin_sp.x, 0.1), snappedf(pin_sp.y, 0.1)],
		"origin_sphere": [snappedf(pin_sp.x, 0.1), snappedf(pin_sp.y, 0.1)],
		"origin_scene": [snappedf(pin_sc.x, 0.1), snappedf(pin_sc.y, 0.1)],
		"x0": X0, "x1": X1, "z0": Z0, "z1": Z1, "step": STEP, "nx": nx, "nz": nz,
		"unit": "int16 decimetres relative to datum_m, row-major z then x",
		"lo": snappedf(lo, 0.1),
		"hi": snappedf(hi, 0.1),
	}
	var f := FileAccess.open(OUT + ".bin", FileAccess.WRITE)
	f.store_buffer(buf)
	f.close()
	var fj := FileAccess.open(OUT + ".json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(meta, "  ") + "\n")
	fj.close()
	print("thalaba_town_ground: %d x %d at %.0f m, datum %.1f m (pin %.2f m), rel y %.1f..%.1f m" % [
		nx, nz, STEP, datum_m, pin_h, lo, hi])
	quit(0)
	return true
