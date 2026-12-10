extends SceneTree
## Phēr's town ground cut out from the Xanadu sphere's live drawn world (xanadu_open.tscn --drawn):
## samples region.height_at (with lakes, rivers, and carves active) in Phēr's shore-aligned frame
## (origin at the -520.0 m waterline crossing along open-water bearing 202 deg from drawn point spher0north1;
## +x east-south-east along the shore, +z south-south-west out into Lake Erehwon, -z north-north-east inland up the benches,
## y in metres above the lake's -520.0 m level).
##   & <godot> --headless --path godot --script res://tools/pher_town_ground.gd '--' --drawn --no-flora --no-grass --no-life
## Writes res://data/pher/town-ground.json and res://data/pher/town-ground.bin (int16 decimetres over lake level -520.0 m).

const TABLE_ID := "spher0north1"
const LAKE_Y := -520.0
const OPEN_BRG_DEG := 202.0
const X0 := -1200.0
const X1 := 1200.0
const Z0 := -1400.0
const Z1 := 400.0
const STEP := 4.0
const OUT_DIR := "res://data/pher"
const OUT := "res://data/pher/town-ground"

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
		push_error("pher_town_ground: drawn ground not active (run with '--' --drawn)")
		quit(1)
		return true
	var pin_sp: Vector2 = region.call("drawn_point", TABLE_ID)
	if not is_finite(pin_sp.x):
		push_error("pher_town_ground: no drawn_point for %s" % TABLE_ID)
		quit(1)
		return true
	var pin_sc: Vector2 = region.call("sphere_to_scene", pin_sp.x, pin_sp.y)
	var b := deg_to_rad(OPEN_BRG_DEG)
	# +z toward open water (202 deg clockwise from north -z => dx = sin(b), dz = -cos(b)); +x = Y x Z = (ez.y, -ez.x) ESE along shore (right-handed!)
	var ez := Vector2(sin(b), -cos(b))
	var ex := Vector2(ez.y, -ez.x)
	# March from pin_sc along ez to find exact -520.0 m shoreline landing origin
	var t_shore := 0.0
	var prev_h := float(region.call("height_at", pin_sc.x, pin_sc.y)) - LAKE_Y
	if prev_h > 0.0:
		for q in range(1, 1600):
			var s := float(q) * 0.5
			var cur_h := float(region.call("height_at", pin_sc.x + ez.x * s, pin_sc.y + ez.y * s)) - LAKE_Y
			if cur_h <= 0.0:
				t_shore = s - 0.5 + 0.5 * prev_h / maxf(1e-4, prev_h - cur_h)
				break
			prev_h = cur_h
	var landing_sc := pin_sc + ez * t_shore
	var landing_sp: Vector2 = region.call("scene_to_sphere", landing_sc.x, landing_sc.y)

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var nx := int(round((X1 - X0) / STEP)) + 1
	var nz := int(round((Z1 - Z0) / STEP)) + 1
	var buf := PackedByteArray()
	buf.resize(nx * nz * 2)
	var lo := INF
	var hi := -INF
	var dry_cells := 0
	var i := 0
	for iz in range(nz):
		var z := Z0 + float(iz) * STEP
		for ix in range(nx):
			var x := X0 + float(ix) * STEP
			var sc := landing_sc + ex * x + ez * z
			var h := float(region.call("height_at", sc.x, sc.y))
			var y := h - LAKE_Y
			var q := -32768
			if is_finite(y):
				q = clampi(int(round(y * 10.0)), -32767, 32767)
				lo = minf(lo, y)
				hi = maxf(hi, y)
				if y > 0.5:
					dry_cells += 1
			buf.encode_s16(i * 2, q)
			i += 1
	var rot_rad := atan2(ez.x, ez.y)
	var meta := {
		"format": "krator-pher-town-ground",
		"version": 1,
		"from": "godot/tools/pher_town_ground.gd",
		"id": TABLE_ID,
		"name": "Phēr",
		"frame": "shore-aligned at landing: +x along shore (ESE), +z lakeward (SSW, 202 deg), -z inland (NNE), y metres over lake (-520 m)",
		"lake_level_m": LAKE_Y,
		"open_bearing_deg": OPEN_BRG_DEG,
		"rot_rad": snappedf(rot_rad, 0.0001),
		"drawn_pin_sphere": [snappedf(pin_sp.x, 0.1), snappedf(pin_sp.y, 0.1)],
		"landing_sphere": [snappedf(landing_sp.x, 0.1), snappedf(landing_sp.y, 0.1)],
		"landing_scene": [snappedf(landing_sc.x, 0.1), snappedf(landing_sc.y, 0.1)],
		"pin_inland_m": snappedf(t_shore, 0.1),
		"x0": X0, "x1": X1, "z0": Z0, "z1": Z1, "step": STEP, "nx": nx, "nz": nz,
		"unit": "int16 decimetres over lake_level_m (-520.0 m), row-major z then x",
		"lo": snappedf(lo, 0.1),
		"hi": snappedf(hi, 0.1),
		"dry_share": snappedf(float(dry_cells) / float(nx * nz), 0.001)
	}
	var f := FileAccess.open(OUT + ".bin", FileAccess.WRITE)
	f.store_buffer(buf)
	f.close()
	var fj := FileAccess.open(OUT + ".json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(meta, "  ") + "\n")
	fj.close()
	print("pher_town_ground: %d x %d at %.0f m, y %.1f..%.1f over lake, landing %.1f m from pin (dry %.1f%%)" % [
		nx, nz, STEP, lo, hi, t_shore, 100.0 * float(dry_cells) / float(nx * nz)])
	quit(0)
	return true
