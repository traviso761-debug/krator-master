extends RefCounted
## Esper's ground (settlements/esper/PLAN.md stage E1): the baked site heights (godot/data/esper/ground.json, near.bin, mid.bin,
## made once by settlements/esper/tools/bake_ground.py and read by core/city in node too), drawn in chunks, three rings:
##   near  4 m cells, +-1,200 m  (the town, the leat's last reach)       collision: HeightMapShape3D
##   mid  32 m cells, +-6,400 m  (the valley, the weir, the tracks out)  collision: HeightMapShape3D
##   far   2 km cells, +-80 km   (the region's own height.png)            no collision
## Each ring skips the cells the finer ring covers and hangs an 8 m skirt round its own edge, so the seams never open.
## The river (the Bruk cedra) and the leat lie in beds of their own: finer cells in place of the rings' own along them
## (channels.json, channels.bin: settlements/esper/tools/bake_water.py; THE BEDS OF RUNNING WATER below). They are ribbons on res://shaders/water_flow.gdshader with the current in CUSTOM0.
## The frame: metres east (x) and south (z) of the pin (px 1037,1085), y metres above sea level. Godot's -Z is north.

const DATA := "res://data/esper/"
const REGION := "res://data/catch-bowl/"
const GROUND_SHADER := preload("res://esper/es_ground.gdshader")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const LAYERS := "res://data/ground_layers/catch-bowl/"
const CHUNK := 60                     # cells a chunk side (near and mid)
const FAR_HALF_KM := 80.0

var meta: Dictionary = {}
var near := PackedFloat32Array()
var mid := PackedFloat32Array()
var near_wet := PackedByteArray()
var mid_wet := PackedByteArray()
var n_near := 0
var n_mid := 0
var c_near := 4.0
var c_mid := 32.0
var h_near := 1200.0
var h_mid := 6400.0
var far_img: Image = null
var far_box := [913, 1042]
var far_lo := 0.0
var far_hi := 1.0
var leat: Array = []
var river: Array = []
## the site's data folder (Solta's ground runs on this module: settlements/solta/PLAN.md section 3); Esper's by default
var data_dir := DATA
## the far land's region and the ground's texture set: ground.json may name its own (`region`: a godot/data folder with
## height.png and meta.json; `layers`: {dir, slots: {layer name: shader slot}}), so a site off the catch-bowl's box (the
## eastern highlands' Guari) runs on this module unchanged; Esper, Solta and Mantis name none and keep these
var region_dir := REGION
var layers_dir := LAYERS
var layer_slots := {"reg_gravel": "tex_base", "sand_dune": "tex_sand", "slickrock": "tex_rock", "scree": "tex_scree"}
var site_px := Vector2(1037.0, 1085.0)   # the frame's origin on the scale model, read from ground.json's px
var near_crust := PackedByteArray()      # the salt crust (0..255), when the site has one (Solta's sabkha)
var mid_crust := PackedByteArray()
## OPT-IN, from ground.json (Guari's megabreccia: settlements/guari/tools/bake_ground.py; Esper, Solta and Mantis name none):
##   wide   a third baked ring past the mid one (`wide`: n, cell, half, file), so the relief the bake makes runs to the horizon
##   clim   three or five bytes a cell on each ring (`clim`): rain / 16 mm, (the mean temperature at the cell + 40) x 4, the
##          rock's lithology, and its bedding's gradient; drawn into the ground's UV (rain, temperature), UV2 (lithology),
##          CUSTOM0 (the rock's colour, from `litho_palette`) and CUSTOM1 (the bedding) for the shader's climate pass
##   lakes  still water at a level over a box (`lakes`: level, box), the lagunas in the ground's own closed hollows
##   far    the region's float heights (height.f32, row-major over meta.json's size) in place of its 8-bit-loaded png
var wide := PackedFloat32Array()
var n_wide := 0
var c_wide := 160.0
var h_wide := 0.0
var near_clim := PackedByteArray()
var mid_clim := PackedByteArray()
var wide_clim := PackedByteArray()
var far_f32 := PackedFloat32Array()
var far_w := 0
var far_h := 0
## OPT-IN (the Oidong Valley: openworld/oidong-highrift/tools/bake_valley.py): a region whose float heights are finer than the
## scale model's 2 km (meta.json `m_per_sample`: the valley's eroded land at 500 m), and the far ring's own cell and reach
## (ground.json `far_ring`: {cell, half}); 2 km cells to 80 km otherwise, as every other site
var far_step := 1.0          # the region's samples a scale-model pixel
var far_cell := 2000.0
var far_half := FAR_HALF_KM * 1000.0
var lakes: Array = []
## the rock's colour by its lithology byte (ground.json `litho_palette`: [[u_max, r, g, b, name], ...], linear albedo): each
## vertex takes its colour here and hands it to the shader in CUSTOM0, so neighbouring rocks blend across a triangle and never
## band (a palette looked up in the shader on an interpolated value draws stripes on a cliff)
var litho_palette: Array = []
var lake_colour := Vector3(0.035, 0.085, 0.11)
var mat_ground: ShaderMaterial = null
var skirts := true
var stats := {"ground_chunks": 0, "ground_tris": 0, "water_ribbons": 0}
var water_steps := not OS.get_cmdline_user_args().has("--no-water-steps")   # _ribbon's rows over its bed's steps
var water_thin := not OS.get_cmdline_user_args().has("--no-water-thin")     # a ribbon narrower than a pixel goes (water_flow.gdshader use_thin)
## a ribbon row's slope (its speed and its slope foam) over this many metres of its river, centred on it; 0: from its two
## neighbouring rows (a stepped bed then reads as steep rows between flat ones: bands of white water)
var water_slope_run := 0.0
## the ribbons' flow-foam uniforms (lib/water_kinds.gdshaderinc wk_flow_r, wk_flow_f) where a region sets them; empty: the
## shader's own
var water_foam := {}
## the flow bake's white water round what breaks the surface, at its strongest (KWaterBake.flow_texture pillow)
var water_pillow := 0.7
## THE BEDS OF RUNNING WATER (2026-12-22; a site with a channels.json, Esper's alone so far): a river narrower than a ring's
## cell has no bed in that ring, so its water hung in the air or lay in the ground. Along such water the ring's cells are left out,
## and finer ones with the bed cut into them drawn, stood on and answered by height_at in their place.
##   beds_mid    mid cell (j * n_mid + i) -> its first vertex: 9 x 9 of them, 4 m apart
##   beds_fine   4 m cell (j * BED_N + i, from the mid grid's corner) -> Vector2i(its cells a side, its first vertex)
const BED_N := 4096
const MID_DROP := -0.3        # the mid ring is drawn this much under the near one (_build_ring), and what lies on it with it
var beds: Dictionary = {}     # channels.json
var beds_mid := {}
var beds_fine := {}
var bed_h := PackedFloat32Array()
var bed_gx := PackedFloat32Array()
var bed_gz := PackedFloat32Array()
var bed_wet := PackedByteArray()
## the ribbons wear KWaterBake's clear look (the bed seen through them, caustics) where a region sets it
var water_clear := false
## a town's word on a triangle of the near ring it has cut out of the mesh (its middle -> true: Battered Port's sea vault)
var cut_out := Callable()
## the streams as they are laid, for whoever sets this to [] before they are: [[vertices, indices], ...] (a sim that keeps its
## people out of them: krator/sim/town/ktown_footing.gd)
var laid_down: Variant = null


func load_data() -> bool:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(data_dir + "ground.json"))
	if not (doc is Dictionary):
		push_error("esper: ground.json will not load")
		return false
	meta = doc as Dictionary
	var nm: Dictionary = meta["near"]
	var mm: Dictionary = meta["mid"]
	n_near = int(nm["n"])
	c_near = float(nm["cell"])
	h_near = float(nm["half"])
	n_mid = int(mm["n"])
	c_mid = float(mm["cell"])
	h_mid = float(mm["half"])
	near = FileAccess.get_file_as_bytes(data_dir + str(nm["file"])).to_float32_array()
	mid = FileAccess.get_file_as_bytes(data_dir + str(mm["file"])).to_float32_array()
	if nm.has("wet"):
		near_wet = FileAccess.get_file_as_bytes(data_dir + str(nm["wet"]))
	if mm.has("wet"):
		mid_wet = FileAccess.get_file_as_bytes(data_dir + str(mm["wet"]))
	if nm.has("crust"):
		near_crust = FileAccess.get_file_as_bytes(data_dir + str(nm["crust"]))
	if mm.has("crust"):
		mid_crust = FileAccess.get_file_as_bytes(data_dir + str(mm["crust"]))
	if nm.has("clim"):
		near_clim = FileAccess.get_file_as_bytes(data_dir + str(nm["clim"]))
	if mm.has("clim"):
		mid_clim = FileAccess.get_file_as_bytes(data_dir + str(mm["clim"]))
	if meta.get("wide") is Dictionary:
		var wm: Dictionary = meta["wide"]
		n_wide = int(wm["n"])
		c_wide = float(wm["cell"])
		h_wide = float(wm["half"])
		wide = FileAccess.get_file_as_bytes(data_dir + str(wm["file"])).to_float32_array()
		if wm.has("clim"):
			wide_clim = FileAccess.get_file_as_bytes(data_dir + str(wm["clim"]))
		if wide.size() != n_wide * n_wide:
			wide = PackedFloat32Array()
			h_wide = 0.0
	lakes = meta.get("lakes", []) as Array
	litho_palette = meta.get("litho_palette", []) as Array
	if meta.get("px") is Array:
		site_px = Vector2(float((meta["px"] as Array)[0]), float((meta["px"] as Array)[1]))
	leat = (meta["leat"] as Dictionary)["pts"] as Array if meta.has("leat") else []
	river = (meta["river"] as Dictionary)["pts"] as Array if meta.has("river") else []
	_load_beds()
	if meta.get("region") is String:
		region_dir = str(meta["region"])
	if meta.get("layers") is Dictionary:
		var ly: Dictionary = meta["layers"]
		layers_dir = str(ly.get("dir", LAYERS))
		if ly.get("slots") is Dictionary:
			layer_slots = (ly["slots"] as Dictionary).duplicate()
	var rmeta: Variant = JSON.parse_string(FileAccess.get_file_as_string(region_dir + "meta.json"))
	if rmeta is Dictionary:
		var bp: Array = (rmeta as Dictionary)["box_px"]
		far_box = [int(bp[0]), int(bp[1])]
		far_lo = float(((rmeta as Dictionary)["height"] as Dictionary)["lo"])
		far_hi = float(((rmeta as Dictionary)["height"] as Dictionary)["hi"])
		far_img = Image.new()
		# a region may ship its float heights alone (the valley's eroded land has no 8-bit png)
		if not FileAccess.file_exists(region_dir + "height.png") or far_img.load(region_dir + "height.png") != OK:
			far_img = null
		far_step = 2000.0 / float((rmeta as Dictionary).get("m_per_sample", 2000.0))
		if meta.get("far_ring") is Dictionary:
			far_cell = float((meta["far_ring"] as Dictionary).get("cell", far_cell))
			far_half = float((meta["far_ring"] as Dictionary).get("half", far_half))
		var fd: Variant = (rmeta as Dictionary).get("f32")
		if fd is Dictionary and FileAccess.file_exists(region_dir + str((fd as Dictionary)["file"])):
			var sz: Array = (rmeta as Dictionary)["size"]
			far_w = int(sz[0])
			far_h = int(sz[1])
			far_f32 = FileAccess.get_file_as_bytes(region_dir + str((fd as Dictionary)["file"])).to_float32_array()
			if far_f32.size() != far_w * far_h:
				far_f32 = PackedFloat32Array()
	return near.size() == n_near * n_near and mid.size() == n_mid * n_mid


func _grid(a: PackedFloat32Array, n: int, cell: float, half: float, x: float, z: float) -> float:
	var fx: float = (x + half) / cell
	var fz: float = (z + half) / cell
	var i: int = clampi(int(floor(fx)), 0, n - 2)
	var j: int = clampi(int(floor(fz)), 0, n - 2)
	var tx: float = clampf(fx - i, 0.0, 1.0)
	var tz: float = clampf(fz - j, 0.0, 1.0)
	var a0: float = a[j * n + i]
	var b0: float = a[j * n + i + 1]
	var c0: float = a[(j + 1) * n + i]
	var d0: float = a[(j + 1) * n + i + 1]
	return (a0 + (b0 - a0) * tx) * (1.0 - tz) + (c0 + (d0 - c0) * tx) * tz


## LEVEL PADS (2026-12-17, the owner: "level ground under lots"). A town sets a building on its footprint's lowest ground
## and lets the uphill side dig in: walls hide that, an open pavilion (Erewhon's teahouses) shows half its floor under the
## street. A pad levels the near grid under such a lot before the ground is built, so its mesh, its collision and
## height_at all agree: every grid node whose 4 m cell reaches the footprint (the box grown by a cell's diagonal) is set to the
## pad's level (cut on the uphill side, filled on the downhill: a filled node alone would leave the bilinear ground under
## the footprint sagging below the pad, and the town's lowest-ground seat with it), and past it the ground is only cut,
## falling to the pad on a bank of `bank` metres a metre (1: one in one) out to where the bank meets the ground.
##   pads: [{x, z, ry, w, d, y, bank?}] (y the level; w and d the footprint, along the lot's local x and z)
## A pad with "cut" only lowers what stands over it and fills nothing (a landing on a shore, whose front is over the water),
## and may say how far past the footprint it is level ("rim", a cell's diagonal if not) and where it starts to fall, to
## the lot's front ("fall": [v, metres a metre]: a stair's slope under the stair).
## Returns the number of grid nodes moved (stats["pad_nodes"]).
func level_pads(pads: Array) -> int:
	var moved := 0
	for P_v: Variant in pads:
		var P: Dictionary = P_v
		var px := float(P["x"])
		var pz := float(P["z"])
		var c := cos(float(P.get("ry", 0.0)))
		var sn := sin(float(P.get("ry", 0.0)))
		# grown by a cell's diagonal: a turned lot's corner cell has nodes up to that far off its box in its own frame
		var rim := float(P.get("rim", c_near * 1.415))
		var hw := float(P["w"]) * 0.5 + rim
		var hd := float(P["d"]) * 0.5 + rim
		var cut := bool(P.get("cut", false))
		var fall: Array = P.get("fall", [0.0, 0.0])
		var y := float(P["y"])
		var bank := float(P.get("bank", 1.0))
		# the bank reaches as far as the ground needs, 24 m at most
		var r0 := maxf(hw, hd)
		var i0 := clampi(int(floor((px - r0 - 24.0 + h_near) / c_near)), 0, n_near - 1)
		var i1 := clampi(int(ceil((px + r0 + 24.0 + h_near) / c_near)), 0, n_near - 1)
		var j0 := clampi(int(floor((pz - r0 - 24.0 + h_near) / c_near)), 0, n_near - 1)
		var j1 := clampi(int(ceil((pz + r0 + 24.0 + h_near) / c_near)), 0, n_near - 1)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				var gx := -h_near + i * c_near - px
				var gz := -h_near + j * c_near - pz
				# the node in the lot's frame (the inverse of the town's u, v to world: x + u cos + v sin, z - u sin + v cos)
				var u := gx * c - gz * sn
				var v := gx * sn + gz * c
				var out := maxf(maxf(absf(u) - hw, absf(v) - hd), 0.0)
				var k := j * n_near + i
				if out <= 0.0 and not cut:
					if absf(near[k] - y) > 0.001:
						near[k] = y
						moved += 1
					continue
				var cap := y + out * bank - maxf(v - float(fall[0]), 0.0) * float(fall[1])
				if near[k] > cap + 0.001:
					near[k] = cap
					moved += 1
	stats["pad_nodes"] = int(stats.get("pad_nodes", 0)) + moved
	return moved


func far_at(x: float, z: float) -> float:
	if not far_f32.is_empty():
		var fpx: float = (site_px.x + x / 2000.0 - float(far_box[0])) * far_step
		var fpy: float = (site_px.y + z / 2000.0 - float(far_box[1])) * far_step
		var fi: int = clampi(int(floor(fpx)), 0, far_w - 2)
		var fj: int = clampi(int(floor(fpy)), 0, far_h - 2)
		var ftx: float = clampf(fpx - fi, 0.0, 1.0)
		var ftz: float = clampf(fpy - fj, 0.0, 1.0)
		var fa: float = far_f32[fj * far_w + fi]
		var fb: float = far_f32[fj * far_w + fi + 1]
		var fc: float = far_f32[(fj + 1) * far_w + fi]
		var fdd: float = far_f32[(fj + 1) * far_w + fi + 1]
		return (fa + (fb - fa) * ftx) * (1.0 - ftz) + (fc + (fdd - fc) * ftx) * ftz
	if far_img == null:
		return float(meta.get("datum_m", 763.0))
	var px: float = site_px.x + x / 2000.0 - float(far_box[0])
	var py: float = site_px.y + z / 2000.0 - float(far_box[1])
	var w: int = far_img.get_width()
	var hh: int = far_img.get_height()
	var i: int = clampi(int(floor(px)), 0, w - 2)
	var j: int = clampi(int(floor(py)), 0, hh - 2)
	var tx: float = clampf(px - i, 0.0, 1.0)
	var tz: float = clampf(py - j, 0.0, 1.0)
	var f := func(ii: int, jj: int) -> float: return far_lo + far_img.get_pixel(ii, jj).r * (far_hi - far_lo)
	var a0: float = f.call(i, j)
	var b0: float = f.call(i + 1, j)
	var c0: float = f.call(i, j + 1)
	var d0: float = f.call(i + 1, j + 1)
	return (a0 + (b0 - a0) * tx) * (1.0 - tz) + (c0 + (d0 - c0) * tx) * tz


## how wet the ground is (0..1), from the bake's grids (within 70 m of the river or 9 m of the leat), nearest cell
func wet_at(x: float, z: float) -> float:
	if not beds_fine.is_empty():
		var F: Variant = beds_fine.get(int(floor((z + h_mid) * 0.25)) * BED_N + int(floor((x + h_mid) * 0.25)))
		if F != null:
			var f: Vector2i = F
			var u := roundi(fposmod((x + h_mid) * 0.25, 1.0) * f.x)
			var v := roundi(fposmod((z + h_mid) * 0.25, 1.0) * f.x)
			return bed_wet[f.y + v * (f.x + 1) + u] / 255.0
	if not near_wet.is_empty() and absf(x) < h_near and absf(z) < h_near:
		return near_wet[clampi(int(round((z + h_near) / c_near)), 0, n_near - 1) * n_near + clampi(int(round((x + h_near) / c_near)), 0, n_near - 1)] / 255.0
	if not mid_wet.is_empty() and absf(x) < h_mid and absf(z) < h_mid:
		return mid_wet[clampi(int(round((z + h_mid) / c_mid)), 0, n_mid - 1) * n_mid + clampi(int(round((x + h_mid) / c_mid)), 0, n_mid - 1)] / 255.0
	return 0.0


## the salt crust (0..1) from the bake's grids, nearest cell; 0 where the site has none (Esper)
func crust_at(x: float, z: float) -> float:
	if not near_crust.is_empty() and absf(x) < h_near and absf(z) < h_near:
		return near_crust[clampi(int(round((z + h_near) / c_near)), 0, n_near - 1) * n_near + clampi(int(round((x + h_near) / c_near)), 0, n_near - 1)] / 255.0
	if not mid_crust.is_empty() and absf(x) < h_mid and absf(z) < h_mid:
		return mid_crust[clampi(int(round((z + h_mid) / c_mid)), 0, n_mid - 1) * n_mid + clampi(int(round((x + h_mid) / c_mid)), 0, n_mid - 1)] / 255.0
	return 0.0


## the ground's height anywhere: near, then mid, then the wide ring where the site has one, then the region's far land
func height_at(x: float, z: float) -> float:
	if not beds_fine.is_empty():
		var bh := _bed_at(x, z)
		if bh > -INF:
			return bh
	if absf(x) < h_near - c_near and absf(z) < h_near - c_near:
		return _grid(near, n_near, c_near, h_near, x, z)
	if absf(x) < h_mid - c_mid and absf(z) < h_mid - c_mid:
		return _grid(mid, n_mid, c_mid, h_mid, x, z)
	return _wide_at(x, z)


func terrain_h(x: float, z: float) -> float:
	return height_at(x, z)


# ------------------------------------------------------------------------------------------- the beds of running water
func _load_beds() -> void:
	if not FileAccess.file_exists(data_dir + "channels.json"):
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(data_dir + "channels.json"))
	if not (doc is Dictionary):
		push_error("es_ground: channels.json will not load")
		return
	var d: Dictionary = doc
	var b := FileAccess.get_file_as_bytes(data_dir + str(d["file"]))
	var nm := int(d["mid"])
	var nf := int(d["fine"])
	var nv := int(d["verts"])
	var o_f := nm * 8
	var o_v := o_f + nf * 12
	if b.size() != o_v + nv * 13 or not is_equal_approx(c_near, 4.0) or not is_equal_approx(c_mid, 32.0):
		push_error("es_ground: channels.bin does not match channels.json, or the site's grids")
		return
	beds = d
	var ij := b.slice(0, o_f).to_int32_array()
	var ijs := b.slice(o_f, o_v).to_int32_array()
	var at := 0
	for k in range(nm):
		beds_mid[ij[k * 2 + 1] * n_mid + ij[k * 2]] = at
		at += 81
	for k in range(nf):
		var s := ijs[k * 3 + 2]
		beds_fine[ijs[k * 3 + 1] * BED_N + ijs[k * 3]] = Vector2i(s, at)
		at += (s + 1) * (s + 1)
	bed_h = b.slice(o_v, o_v + nv * 4).to_float32_array()
	bed_gx = b.slice(o_v + nv * 4, o_v + nv * 8).to_float32_array()
	bed_gz = b.slice(o_v + nv * 8, o_v + nv * 12).to_float32_array()
	bed_wet = b.slice(o_v + nv * 12)
	# the water's own lines, on the ground as it is drawn there (meta keeps the first ones: the town was laid out by them)
	for nmv: String in ["river", "leat"]:
		if d.has(nmv):
			set(nmv, (d[nmv] as Dictionary)["pts"] as Array)


## the ground where a bed's cells stand in for the rings' own, -INF elsewhere
func _bed_at(x: float, z: float) -> float:
	var fx := (x + h_mid) * 0.25
	var fz := (z + h_mid) * 0.25
	var i := int(floor(fx))
	var j := int(floor(fz))
	var F: Variant = beds_fine.get(j * BED_N + i)
	if F != null:
		var f: Vector2i = F
		return _bed_bil(f.y, f.x + 1, (fx - i) * f.x, (fz - j) * f.x)
	if absf(x) < h_near and absf(z) < h_near:
		return -INF
	var mi := i >> 3
	var mj := j >> 3
	if mi < 0 or mi >= n_mid:
		return -INF
	var M: Variant = beds_mid.get(mj * n_mid + mi)
	if M == null:
		return -INF
	return _bed_bil(int(M), 9, fx - mi * 8, fz - mj * 8)


func _bed_bil(o: int, w: int, u: float, v: float) -> float:
	var i := clampi(int(u), 0, w - 2)
	var j := clampi(int(v), 0, w - 2)
	var k := o + j * w + i
	return lerpf(lerpf(bed_h[k], bed_h[k + 1], u - i), lerpf(bed_h[k + w], bed_h[k + w + 1], u - i), v - j)


## whether a ring (near, else mid) leaves its cell (i, j) to a bed's cells
func _bed_cell(near_ring: bool, i: int, j: int) -> bool:
	if near_ring:
		var o := int((h_mid - h_near) * 0.25)
		return beds_fine.has((j + o) * BED_N + i + o)
	return beds_mid.has(j * n_mid + i)


## the beds' cells drawn, a mesh every 512 m, and stood on (their own mesh as the collision); the ring's other cells that touch
## the grid points sunk under them (_bed_sunk) are stood on too
func _build_beds(parent: Node3D, col: Node3D) -> void:
	var groups := {}
	var near_n := int(beds["near"])
	var c0 := int((h_near + h_mid) * 0.25)      # the near ring's square on the 4 m lattice: from n0 up to c0
	var n0 := int((h_mid - h_near) * 0.25)
	var seen := 0
	for key: int in beds_fine:
		var f: Vector2i = beds_fine[key]
		var i := key % BED_N
		var j := key / BED_N
		_bed_group(groups, seen < near_n, i, j).append(Vector4i(i, j, f.x, f.y))
		seen += 1
	for key: int in beds_mid:
		var i0 := (key % n_mid) * 8
		var j0 := (key / n_mid) * 8
		var o: int = beds_mid[key]
		for b in range(8):
			for a in range(8):
				var i := i0 + a
				var j := j0 + b
				if beds_fine.has(j * BED_N + i) or (i >= n0 and i < c0 and j >= n0 and j < c0):
					continue
				# (a plain 4 m cell of the mid cell's own 9 x 9: marked by a negative side)
				_bed_group(groups, false, i, j).append(Vector4i(i, j, -1, o + b * 9 + a))
	for gk: Vector3i in groups:
		var is_near := gk.z == 1
		var mesh := _bed_mesh(groups[gk], is_near, n0, c0)
		var mi := MeshInstance3D.new()
		mi.name = "Bed%s_%d_%d" % ["Near" if is_near else "Mid", gk.x, gk.y]
		mi.mesh = mesh
		mi.material_override = mat_ground
		mi.position.y = 0.0 if is_near else MID_DROP
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
		stats["ground_chunks"] += 1
		_bed_body(col, String(mi.name), mesh.create_trimesh_shape(), 0.0 if is_near else -0.35)
	_bed_body(col, "BedRimNear", _bed_rim(true), 0.0)
	_bed_body(col, "BedRimMid", _bed_rim(false), -0.35)


func _bed_group(groups: Dictionary, is_near: bool, i: int, j: int) -> Array:
	var k := Vector3i(i >> 7, j >> 7, 1 if is_near else 0)
	if not groups.has(k):
		groups[k] = []
	return groups[k]


func _bed_body(col: Node3D, nm: String, shape: Shape3D, y: float) -> void:
	if shape == null:
		return
	var body := StaticBody3D.new()
	body.name = nm
	body.position.y = y
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	col.add_child(body)


func _bed_mesh(cells: Array, is_near: bool, n0: int, c0: int) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	var ring_k := 0.0 if is_near else 0.5
	for c: Vector4i in cells:
		var s := maxi(c.z, 1)
		var w := s + 1 if c.z > 0 else 9          # the vertices a row in bed_h
		var step := 4.0 / s
		var x0 := -h_mid + c.x * 4.0
		var z0 := -h_mid + c.y * 4.0
		var v0 := V.size()
		for b in range(s + 1):
			for a in range(s + 1):
				var k := c.w + b * w + a
				var nrm := Vector3(-bed_gx[k], 1.0, -bed_gz[k]).normalized()
				V.append(Vector3(x0 + a * step, bed_h[k], z0 + b * step))
				N.append(nrm)
				C.append(Color(bed_wet[k] / 255.0, clampf((nrm.y - 0.95) / 0.045, 0.0, 1.0), ring_k, 1.0))
		for b in range(s):
			for a in range(s):
				var p := v0 + b * (s + 1) + a
				# split along the flatter diagonal, so a bank running across the cells is no saw
				if absf(V[p + 1].y - V[p + s + 1].y) > absf(V[p].y - V[p + s + 2].y):
					I.append_array([p, p + 1, p + s + 2, p, p + s + 2, p + s + 1])
				else:
					I.append_array([p, p + 1, p + s + 1, p + 1, p + s + 2, p + s + 1])
		if is_near:
			# at the near ring's own edge the mid ring lies a hand lower: a skirt down to it
			for e: Array in [[c.x == n0, 0, s + 1], [c.x == c0 - 1, s, s + 1], [c.y == n0, 0, 1], [c.y == c0 - 1, s * (s + 1), 1]]:
				if not e[0]:
					continue
				for q in range(s):
					var p0: int = v0 + int(e[1]) + q * int(e[2])
					var p1: int = p0 + int(e[2])
					var d := V.size()
					for p2: int in [p0, p1]:
						V.append(V[p2] - Vector3(0.0, 1.0, 0.0))
						N.append(N[p2])
						C.append(C[p2])
					I.append_array([p0, d, p1, p1, d, d + 1, p0, p1, d, p1, d + 1, d])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	stats["ground_tris"] += I.size() / 3
	return m


## a ring's heights for its collision with every grid point of a bed's cells sunk 90 m: the bed's own collision stands there
func _bed_sunk(a: PackedFloat32Array, near_ring: bool) -> PackedFloat32Array:
	if beds_mid.is_empty() and beds_fine.is_empty():
		return a
	var out := a.duplicate()
	var n := n_near if near_ring else n_mid
	for k: int in _bed_ring_cells(near_ring):
		for g: int in [k, k + 1, k + n, k + n + 1]:
			out[g] = a[g] - 90.0
	return out


## a ring's cells (j * n + i) that a bed's cells replace
func _bed_ring_cells(near_ring: bool) -> Array:
	if not near_ring:
		return beds_mid.keys()
	var out: Array = []
	var o := int((h_mid - h_near) * 0.25)
	var seen := 0
	for key: int in beds_fine:
		if seen >= int(beds["near"]):
			break                               # (the near ring's come first in the file)
		seen += 1
		out.append((key / BED_N - o) * n_near + key % BED_N - o)
	return out


## the ring's own cells beside a bed's, which the sunk points would have pulled down
func _bed_rim(near_ring: bool) -> ConcavePolygonShape3D:
	var a := near if near_ring else mid
	var n := n_near if near_ring else n_mid
	var c := c_near if near_ring else c_mid
	var h := h_near if near_ring else h_mid
	var own := {}
	for k: int in _bed_ring_cells(near_ring):
		own[k] = true
	var rim := {}
	for k: int in own:
		for dj in range(-1, 2):
			for di in range(-1, 2):
				var i := k % n + di
				var j := k / n + dj
				if i >= 0 and j >= 0 and i < n - 1 and j < n - 1 and not own.has(j * n + i):
					rim[j * n + i] = true
	var F := PackedVector3Array()
	for k: int in rim:
		var x := -h + (k % n) * c
		var z := -h + (k / n) * c
		if not near_ring and absf(x + c * 0.5) < h_near and absf(z + c * 0.5) < h_near:
			continue
		var p00 := Vector3(x, a[k], z)
		var p10 := Vector3(x + c, a[k + 1], z)
		var p01 := Vector3(x, a[k + n], z + c)
		var p11 := Vector3(x + c, a[k + n + 1], z + c)
		F.append_array([p00, p10, p01, p10, p11, p01])
	if F.is_empty():
		return null
	var sh := ConcavePolygonShape3D.new()
	sh.set_faces(F)
	return sh


## a line of running water [x, z, level] with its level on the ground as drawn: the mid ring's drop outside the near one,
## taken up over 50 m either side of its edge (half of it at the edge: the bed is deep enough inside, the bank high enough outside)
func _as_drawn(line: Array) -> Array:
	var out: Array = []
	for p_v: Variant in line:
		var p: Array = p_v
		var far := maxf(absf(float(p[0])), absf(float(p[1]))) - h_near
		out.append([float(p[0]), float(p[1]), float(p[2]) + MID_DROP * clampf(0.5 + far / 100.0, 0.0, 1.0)])
	return out
## the height of the ground as it is DRAWN: on the triangle its ring's mesh has at the point (_chunk_mesh), where height_at is
## the bilinear surface between the same nodes, up to 0.8 m off it on a cliff's cell. NAN where a town cut the triangle away
func drawn_at(x: float, z: float) -> float:
	if not beds.is_empty():
		var b := _bed_at(x, z)
		if b > -INF:
			return b
	if absf(x) <= h_near and absf(z) <= h_near:
		return _triangle(near, n_near, c_near, h_near, x, z, cut_out)
	if absf(x) <= h_mid and absf(z) <= h_mid:
		return _triangle(mid, n_mid, c_mid, h_mid, x, z, Callable()) - 0.3     # (_build_ring: a coarser ring lies a little lower)
	return _wide_at(x, z)


## whether a quad is split along its flatter diagonal (ground.json mesh.diagonal "adaptive": _chunk_mesh)
func _adaptive() -> bool:
	return str((meta.get("mesh", {}) as Dictionary).get("diagonal", "")) == "adaptive"


func _triangle(a: PackedFloat32Array, n: int, cell: float, half: float, x: float, z: float, cut: Callable) -> float:
	var i: int = clampi(floori((x + half) / cell), 0, n - 2)
	var j: int = clampi(floori((z + half) / cell), 0, n - 2)
	var tx: float = (x + half) / cell - i
	var tz: float = (z + half) / cell - j
	var a0: float = a[j * n + i]
	var b0: float = a[j * n + i + 1]
	var c0: float = a[(j + 1) * n + i]
	var d0: float = a[(j + 1) * n + i + 1]
	var y: float
	var mid3: Vector3                   # the triangle's middle: across and down the cell in thirds, and its height
	if _adaptive() and absf(b0 - c0) > absf(a0 - d0):
		if tx >= tz:
			y = a0 + (b0 - a0) * tx + (d0 - b0) * tz
			mid3 = Vector3(2.0, (a0 + b0 + d0) / 3.0, 1.0)
		else:
			y = a0 + (d0 - c0) * tx + (c0 - a0) * tz
			mid3 = Vector3(1.0, (a0 + c0 + d0) / 3.0, 2.0)
	elif tx + tz <= 1.0:
		y = a0 + (b0 - a0) * tx + (c0 - a0) * tz
		mid3 = Vector3(1.0, (a0 + b0 + c0) / 3.0, 1.0)
	else:
		y = d0 + (c0 - d0) * (1.0 - tx) + (b0 - d0) * (1.0 - tz)
		mid3 = Vector3(2.0, (b0 + c0 + d0) / 3.0, 2.0)
	if cut.is_valid() and bool(cut.call(Vector3(-half + (i + mid3.x / 3.0) * cell, mid3.y, -half + (j + mid3.z / 3.0) * cell))):
		return NAN
	return y


## the triangles the near ring is drawn with about a box of the plan, three corners each, but those a town cut away: for what is to
## lie on the ground just as that is drawn (battered_port/bp_town.gd `_trodden`)
func drawn_triangles(box: Rect2) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	var lo := ((box.position + Vector2(h_near, h_near)) / c_near).floor().clampf(0.0, n_near - 2.0)
	var hi := ((box.end + Vector2(h_near, h_near)) / c_near).floor().clampf(0.0, n_near - 2.0)
	var corner := func(i: int, j: int) -> Vector3: return Vector3(-h_near + i * c_near, near[j * n_near + i], -h_near + j * c_near)
	for j in range(int(lo.y), int(hi.y) + 1):
		for i in range(int(lo.x), int(hi.x) + 1):
			var a: Vector3 = corner.call(i, j)
			var b: Vector3 = corner.call(i + 1, j)
			var c: Vector3 = corner.call(i, j + 1)
			var d: Vector3 = corner.call(i + 1, j + 1)
			var along := _adaptive() and absf(b.y - c.y) > absf(a.y - d.y)          # (split from a to d)
			for t: PackedVector3Array in [PackedVector3Array([a, b, d if along else c]), PackedVector3Array([d, c, a if along else b])]:
				if not cut_out.is_valid() or not bool(cut_out.call((t[0] + t[1] + t[2]) / 3.0)):
					out.append(t)
	return out


func _wide_at(x: float, z: float) -> float:
	if not wide.is_empty() and absf(x) < h_wide - c_wide and absf(z) < h_wide - c_wide:
		return _grid(wide, n_wide, c_wide, h_wide, x, z)
	return far_at(x, z)


func _clim_k(a: PackedByteArray, n: int, cell: float, half: float, x: float, z: float) -> int:
	var stride: int = int(a.size() / (n * n))
	return (clampi(int(round((z + half) / cell)), 0, n - 1) * n + clampi(int(round((x + half) / cell)), 0, n - 1)) * stride


func _clim3(a: PackedByteArray, n: int, cell: float, half: float, x: float, z: float) -> Vector3:
	var k: int = _clim_k(a, n, cell, half, x, z)
	return Vector3(a[k] * 16.0, a[k + 1] / 4.0 - 40.0, a[k + 2] / 255.0)


## the finest ring's climate cell at a point: [bytes, offset, stride], or [] past the baked rings
func _clim_cell(x: float, z: float) -> Array:
	if not near_clim.is_empty() and absf(x) < h_near and absf(z) < h_near:
		return [near_clim, _clim_k(near_clim, n_near, c_near, h_near, x, z), int(near_clim.size() / (n_near * n_near))]
	if not mid_clim.is_empty() and absf(x) < h_mid and absf(z) < h_mid:
		return [mid_clim, _clim_k(mid_clim, n_mid, c_mid, h_mid, x, z), int(mid_clim.size() / (n_mid * n_mid))]
	if not wide_clim.is_empty() and absf(x) < h_wide and absf(z) < h_wide:
		return [wide_clim, _clim_k(wide_clim, n_wide, c_wide, h_wide, x, z), int(wide_clim.size() / (n_wide * n_wide))]
	return []


## the rock's bedding at a point: the gradient (gx, gz) of its beds (a bed is y + gx x + gz z = const), from the clim bytes 4
## and 5 where the site bakes them (five bytes a cell); Vector2.ZERO otherwise
func bed_at(x: float, z: float) -> Vector2:
	for g: Array in [[near_clim, n_near, c_near, h_near], [mid_clim, n_mid, c_mid, h_mid], [wide_clim, n_wide, c_wide, h_wide]]:
		var a: PackedByteArray = g[0]
		var n: int = g[1]
		var hf: float = g[3]
		if a.is_empty() or absf(x) >= hf or absf(z) >= hf or int(a.size() / (n * n)) < 5:
			continue
		var k: int = _clim_k(a, n, g[2], hf, x, z)
		if int(a.size() / (n * n)) >= 10:
			return Vector2(a.decode_s16(k + 3) / 16000.0, a.decode_s16(k + 5) / 16000.0)
		return Vector2((a[k + 3] - 128.0) / 72.0, (a[k + 4] - 128.0) / 72.0)
	return Vector2.ZERO


## the climate and the rock at a point (rain mm, mean temperature C at the ground's height, lithology 0..1), nearest cell of
## the finest ring that has it; Vector3(-1, ...) where the site bakes none
func clim_at(x: float, z: float) -> Vector3:
	if not near_clim.is_empty() and absf(x) < h_near and absf(z) < h_near:
		return _clim3(near_clim, n_near, c_near, h_near, x, z)
	if not mid_clim.is_empty() and absf(x) < h_mid and absf(z) < h_mid:
		return _clim3(mid_clim, n_mid, c_mid, h_mid, x, z)
	if not wide_clim.is_empty() and absf(x) < h_wide and absf(z) < h_wide:
		return _clim3(wide_clim, n_wide, c_wide, h_wide, x, z)
	return Vector3(-1.0, 0.0, 0.0)


## the laguna whose water covers a point, or {} (its level over the ground there)
func lake_at(x: float, z: float) -> Dictionary:
	for L_v: Variant in lakes:
		var L: Dictionary = L_v
		var b: Array = L["box"]
		if x >= float(b[0]) and x <= float(b[2]) and z >= float(b[1]) and z <= float(b[3]) and height_at(x, z) < float(L["level"]):
			return L
	return {}


func _nearest_on(line: Array, x: float, z: float) -> Vector2:
	## (distance, value) of the nearest point on a polyline of [x, z, v]
	var best := 1e18
	var val := 0.0
	for i in range(line.size() - 1):
		var a: Array = line[i]
		var b: Array = line[i + 1]
		var dx: float = float(b[0]) - float(a[0])
		var dz: float = float(b[1]) - float(a[1])
		var l2: float = maxf(dx * dx + dz * dz, 1e-9)
		var t: float = clampf(((x - float(a[0])) * dx + (z - float(a[1])) * dz) / l2, 0.0, 1.0)
		var d: float = Vector2(x - float(a[0]) - t * dx, z - float(a[1]) - t * dz).length()
		if d < best:
			best = d
			val = float(a[2]) + (float(b[2]) - float(a[2])) * t
	return Vector2(best, val)


## the ground's baked cells (godot/tools/bake_ground_cells.py): the stacked Image split into the shader's Texture2DArray, made
## once for every ground; null if the bake is missing (the far detail then gives its means)
static var _cells_tex: Texture2DArray = null
static var _cells_tried := false
static func cells_texture() -> Texture2DArray:
	if _cells_tried:
		return _cells_tex
	_cells_tried = true
	var path := "res://esper/cells/ground_cells.res"
	if not ResourceLoader.exists(path):
		push_warning("es_ground: no baked cells at %s (python godot/tools/bake_ground_cells.py)" % path)
		return null
	var img: Image = load(path)
	var n := img.get_width()
	var layers: Array[Image] = []
	for k in img.get_height() / n:
		layers.append(img.get_region(Rect2i(0, k * n, n, n)))
	_cells_tex = Texture2DArray.new()
	_cells_tex.create_from_images(layers)
	return _cells_tex


func _layers_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = GROUND_SHADER
	var cells := cells_texture()
	if cells != null:
		m.set_shader_parameter("ground_cells", cells)
		m.set_shader_parameter("ground_cells_n", cells)
		m.set_shader_parameter("cells_on", 1.0)
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(layers_dir + "layers.json"))
	var want := layer_slots.duplicate()
	if not near_crust.is_empty():
		want["salt_crust"] = "tex_salt"   # only a site with a crust loads it (Esper's material is unchanged)
	if doc is Dictionary:
		for L_v: Variant in ((doc as Dictionary)["layers"] as Array):
			var L: Dictionary = L_v
			var slot: String = str(want.get(str(L["name"]), ""))
			if slot == "":
				continue
			var alb := _webp(layers_dir + str(L["albedo"]))
			var nr := _webp(layers_dir + str(L["normal_rough"]))
			if alb != null:
				m.set_shader_parameter(slot + "_albedo", alb)
			if nr != null:
				m.set_shader_parameter(slot + "_nr", nr)
			m.set_shader_parameter(slot + "_tile", float(L["tile_m"]))
	return m


## the salt crust cracked into slabs (krator/fx/ground_crack.gd overlay; KFxSwitch "playa_cracks"): a next pass on the
## ground where the bake's crust is (the ground's vertex colour, 1 - alpha, the same mask its own shader paints the crust
## by), in the height band the crust lies in and on the flat only, so streets and slopes stay clear. A site with no crust (Esper) gets none
func _crust_cracks() -> void:
	if near_crust.is_empty() or near.is_empty() or not KFxSwitch.on("playa_cracks"):
		return
	var lo := INF
	var hi := -INF
	var n := mini(near_crust.size(), near.size())
	for i in range(0, n, 3):
		if near_crust[i] > 128:
			lo = minf(lo, near[i])
			hi = maxf(hi, near[i])
	if lo > hi:
		return
	KGroundCrack.overlay(mat_ground, {"height_min": lo - 0.3, "height_max": hi + 0.2, "height_fade": 0.4, "flat_min": 0.95, "mask_vertex_crust": 1.0,
		"cell_m": 1.3, "patch_amount": 0.35, "crust_color": Color(0.92, 0.89, 0.8), "crust_amount": 0.25})
	stats["crust_cracks"] = [lo, hi]


func _webp(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	if KratorCook.enabled():
		var ct: Texture2D = KratorCook.texture_file(ProjectSettings.globalize_path(path), "data" if path.contains(".nr.") else "albedo")
		if ct != null:
			return ct
	var img := Image.new()
	if img.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## one ring's chunks: cells of size `cell` over +-half, skipping the cells wholly inside `hole` (the finer ring), each chunk
## with a skirt where it meets the hole or its own outer edge. COLOR: r = wet (near the river or the leat), g = sand (gentle
## dry ground), b = the ring (0 near, .5 mid, 1 far: the shader fades detail with it)
func _build_ring(parent: Node3D, name: String, sampler: Callable, cell: float, half: float, hole: float, ring_k: float) -> void:
	var cells: int = int(round(2.0 * half / cell))
	var nch: int = int(ceil(float(cells) / CHUNK))
	for cj in range(nch):
		for ci in range(nch):
			var i0: int = ci * CHUNK
			var j0: int = cj * CHUNK
			var i1: int = mini(i0 + CHUNK, cells)
			var j1: int = mini(j0 + CHUNK, cells)
			var x0: float = -half + i0 * cell
			var z0: float = -half + j0 * cell
			var x1: float = -half + i1 * cell
			var z1: float = -half + j1 * cell
			if hole > 0.0 and x0 >= -hole and x1 <= hole and z0 >= -hole and z1 <= hole:
				continue
			var mesh := _chunk_mesh(sampler, i0, j0, i1, j1, cell, half, hole, ring_k)
			if mesh == null:
				continue
			var mi := MeshInstance3D.new()
			mi.name = "%s_%d_%d" % [name, ci, cj]
			mi.mesh = mesh
			mi.material_override = mat_ground
			# a coarser ring sits a little under a finer one where their edges overlap, so the finer is the one seen
			# (a site's wide ring, ring_k 0.7, sits a little under its mid ring: their 160 m seam band never fights)
			mi.position.y = 0.0 if ring_k < 0.25 else (-0.3 if ring_k < 0.6 else (-1.2 if ring_k < 0.75 else -6.0))
			# only the near ring's chunks within 300 m of the town cast (the river banks and the valley walls by it): the sun's
			# cascades reach 220 m (esper.gd), and a far chunk in them costs a draw for a shadow nobody sees (perf gate, E5)
			var cc := Vector2((i0 + i1) * 0.5 * cell - half, (j0 + j1) * 0.5 * cell - half)
			var casts: bool = ring_k < 0.25 and cc.length() < 300.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(mi)
			stats["ground_chunks"] += 1


func _chunk_mesh(sampler: Callable, i0: int, j0: int, i1: int, j1: int, cell: float, half: float, hole: float, ring_k: float) -> ArrayMesh:
	var nx: int = i1 - i0 + 1
	var nz: int = j1 - j0 + 1
	var nv: int = nx * nz
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	# the climate pass's channels, when the site bakes them: UV (rain / 4080 mm, (temperature + 40) / 63.75), UV2 (lithology);
	# (-1, -1) past the baked rings (the shader reads the far land's climate off its height)
	var has_clim: bool = not near_clim.is_empty() or not mid_clim.is_empty() or not wide_clim.is_empty()
	var adaptive: bool = _adaptive()
	var UV := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var LC := PackedByteArray()
	var BD := PackedFloat32Array()   # the bedding as floats (an 8-bit gradient steps a bed by tens of metres)
	var has_lith: bool = has_clim and not litho_palette.is_empty()
	V.resize(nv)
	N.resize(nv)
	C.resize(nv)
	if has_clim:
		UV.resize(nv)
		UV2.resize(nv)
	if has_lith:
		LC.resize(nv * 4)
		BD.resize(nv * 4)

	# Resolve direct backing array for near/mid/wide rings so interior cells avoid Callable overhead
	var ring_h := PackedFloat32Array()
	var ring_n := 0
	if ring_k < 0.25 and absf(cell - c_near) < 1e-4 and absf(half - h_near) < 1e-2 and near.size() == n_near * n_near:
		ring_h = near
		ring_n = n_near
	elif ring_k >= 0.25 and ring_k < 0.60 and absf(cell - c_mid) < 1e-4 and absf(half - h_mid) < 1e-2 and mid.size() == n_mid * n_mid:
		ring_h = mid
		ring_n = n_mid
	elif ring_k >= 0.60 and ring_k < 0.85 and absf(cell - c_wide) < 1e-4 and absf(half - h_wide) < 1e-2 and wide.size() == n_wide * n_wide:
		ring_h = wide
		ring_n = n_wide

	var nx2 := nx + 2
	var H := PackedFloat32Array()
	H.resize(nx2 * (nz + 2))
	if ring_n > 0:
		for jj in range(-1, nz + 1):
			var gj := j0 + jj
			var row_off := (jj + 1) * nx2 + 1
			var in_z := gj >= 0 and gj < ring_n
			var z: float = -half + float(gj) * cell
			if in_z:
				var ring_row := gj * ring_n
				for ii in range(-1, nx + 1):
					var gi := i0 + ii
					if gi >= 0 and gi < ring_n:
						H[row_off + ii] = ring_h[ring_row + gi]
					else:
						H[row_off + ii] = float(sampler.call(-half + float(gi) * cell, z))
			else:
				for ii in range(-1, nx + 1):
					H[row_off + ii] = float(sampler.call(-half + float(i0 + ii) * cell, z))
	else:
		for jj in range(-1, nz + 1):
			var z: float = -half + float(j0 + jj) * cell
			var row_off := (jj + 1) * nx2 + 1
			for ii in range(-1, nx + 1):
				H[row_off + ii] = float(sampler.call(-half + float(i0 + ii) * cell, z))

	var has_wet := (not near_wet.is_empty() or not mid_wet.is_empty()) and ring_k < 0.9
	var has_crust := (not near_crust.is_empty() or not mid_crust.is_empty()) and ring_k < 0.9
	var n_near_sq := n_near * n_near
	var n_mid_sq := n_mid * n_mid
	var n_wide_sq := n_wide * n_wide
	var s_near_c: int = int(near_clim.size() / n_near_sq) if (n_near_sq > 0 and not near_clim.is_empty()) else 0
	var s_mid_c: int = int(mid_clim.size() / n_mid_sq) if (n_mid_sq > 0 and not mid_clim.is_empty()) else 0
	var s_wide_c: int = int(wide_clim.size() / n_wide_sq) if (n_wide_sq > 0 and not wide_clim.is_empty()) else 0
	var two_cell := 2.0 * cell
	# the cells a bed's own stand in for (_build_beds): not drawn, and no skirt hung across the bed
	var near_ring := ring_k < 0.25
	var bedded := not beds_mid.is_empty() and ring_k < 0.6

	for jj in range(nz):
		var z: float = -half + float(j0 + jj) * cell
		var az := absf(z)
		var h_row := (jj + 1) * nx2 + 1
		var k_row := jj * nx
		for ii in range(nx):
			var x: float = -half + float(i0 + ii) * cell
			var ax := absf(x)
			var h: float = H[h_row + ii]
			var hl: float = H[h_row + ii - 1]
			var hr: float = H[h_row + ii + 1]
			var hu: float = H[h_row - nx2 + ii]
			var hd: float = H[h_row + nx2 + ii]
			var nrm := Vector3(hl - hr, two_cell, hu - hd).normalized()
			var k: int = k_row + ii
			V[k] = Vector3(x, h, z)
			N[k] = nrm
			var wet := 0.0
			if has_wet:
				if not near_wet.is_empty() and ax < h_near and az < h_near:
					wet = float(near_wet[clampi(int(round((z + h_near) / c_near)), 0, n_near - 1) * n_near + clampi(int(round((x + h_near) / c_near)), 0, n_near - 1)]) / 255.0
				elif not mid_wet.is_empty() and ax < h_mid and az < h_mid:
					wet = float(mid_wet[clampi(int(round((z + h_mid) / c_mid)), 0, n_mid - 1) * n_mid + clampi(int(round((x + h_mid) / c_mid)), 0, n_mid - 1)]) / 255.0
			var sand: float = clampf((nrm.y - 0.95) / 0.045, 0.0, 1.0)
			var crust := 0.0
			if has_crust:
				if not near_crust.is_empty() and ax < h_near and az < h_near:
					crust = float(near_crust[clampi(int(round((z + h_near) / c_near)), 0, n_near - 1) * n_near + clampi(int(round((x + h_near) / c_near)), 0, n_near - 1)]) / 255.0
				elif not mid_crust.is_empty() and ax < h_mid and az < h_mid:
					crust = float(mid_crust[clampi(int(round((z + h_mid) / c_mid)), 0, n_mid - 1) * n_mid + clampi(int(round((x + h_mid) / c_mid)), 0, n_mid - 1)]) / 255.0
			C[k] = Color(wet, sand, ring_k, 1.0 - crust)

			if has_clim:
				var ca: PackedByteArray
				var ck := -1
				var stride := 0
				if s_near_c > 0 and ax < h_near and az < h_near:
					ca = near_clim
					stride = s_near_c
					ck = (clampi(int(round((z + h_near) / c_near)), 0, n_near - 1) * n_near + clampi(int(round((x + h_near) / c_near)), 0, n_near - 1)) * stride
				elif s_mid_c > 0 and ax < h_mid and az < h_mid:
					ca = mid_clim
					stride = s_mid_c
					ck = (clampi(int(round((z + h_mid) / c_mid)), 0, n_mid - 1) * n_mid + clampi(int(round((x + h_mid) / c_mid)), 0, n_mid - 1)) * stride
				elif s_wide_c > 0 and ax < h_wide and az < h_wide:
					ca = wide_clim
					stride = s_wide_c
					ck = (clampi(int(round((z + h_wide) / c_wide)), 0, n_wide - 1) * n_wide + clampi(int(round((x + h_wide) / c_wide)), 0, n_wide - 1)) * stride
				if ck < 0:
					UV[k] = Vector2(-1.0, -1.0)
					UV2[k] = Vector2(0.0, 0.0)
					if has_lith:
						BD[k * 4 + 3] = 1.0
					continue
				var lit: float = float(ca[ck + 2]) / 255.0
				UV[k] = Vector2(float(ca[ck]) * (16.0 / 4080.0), float(ca[ck + 1]) / (4.0 * 63.75))
				UV2[k] = Vector2(lit, 0.0)
				if has_lith:
					var k4 := k * 4
					if stride >= 8:
						var o: int = 7 if stride >= 10 else 5
						LC[k4] = ca[ck + o]
						LC[k4 + 1] = ca[ck + o + 1]
						LC[k4 + 2] = ca[ck + o + 2]
					else:
						var lc: Color = _litho_colour(lit)
						LC[k4] = int(clampf(lc.r, 0.0, 1.0) * 255.0)
						LC[k4 + 1] = int(clampf(lc.g, 0.0, 1.0) * 255.0)
						LC[k4 + 2] = int(clampf(lc.b, 0.0, 1.0) * 255.0)
					LC[k4 + 3] = 255
					if stride >= 10:
						BD[k4] = float(ca.decode_s16(ck + 3)) / 16000.0
						BD[k4 + 1] = float(ca.decode_s16(ck + 5)) / 16000.0
					elif stride >= 5:
						BD[k4] = (float(ca[ck + 3]) - 128.0) / 72.0
						BD[k4 + 1] = (float(ca[ck + 4]) - 128.0) / 72.0
					BD[k4 + 3] = 1.0

	var max_quad_tris := (nx - 1) * (nz - 1) * 6
	I.resize(max_quad_tris)
	var iw := 0
	for jj in range(nz - 1):
		var za: float = -half + float(j0 + jj) * cell
		var z_in_hole := hole > 0.0 and za >= -hole and za + cell <= hole
		var row_a := jj * nx
		for ii in range(nx - 1):
			if z_in_hole:
				var xa: float = -half + float(i0 + ii) * cell
				if xa >= -hole and xa + cell <= hole:
					continue
			if bedded and _bed_cell(near_ring, i0 + ii, j0 + jj):
				continue
			var a: int = row_a + ii
			var b: int = a + 1
			var c: int = a + nx
			var d: int = c + 1
			# an ADAPTIVE diagonal (ground.json mesh.diagonal "adaptive"): the quad split along its flatter diagonal, which on a
			# cliff is the one along the contour, so the face is not a sawtooth of triangles and a bed cut across it runs straight
			if adaptive and absf(V[b].y - V[c].y) > absf(V[a].y - V[d].y):
				I[iw] = a; I[iw + 1] = b; I[iw + 2] = d
				I[iw + 3] = a; I[iw + 4] = d; I[iw + 5] = c
			else:
				I[iw] = a; I[iw + 1] = b; I[iw + 2] = c
				I[iw + 3] = b; I[iw + 4] = d; I[iw + 5] = c
			iw += 6
	if iw == 0:
		return null
	if iw < max_quad_tris:
		I.resize(iw)

	# the skirt: every edge vertex of the chunk duplicated 8 m down (closes the seam with a coarser or finer ring)
	if not skirts:
		var arr0 := []
		arr0.resize(Mesh.ARRAY_MAX)
		arr0[Mesh.ARRAY_VERTEX] = V
		arr0[Mesh.ARRAY_NORMAL] = N
		arr0[Mesh.ARRAY_COLOR] = C
		if has_clim:
			arr0[Mesh.ARRAY_TEX_UV] = UV
			arr0[Mesh.ARRAY_TEX_UV2] = UV2
		if has_lith:
			arr0[Mesh.ARRAY_CUSTOM0] = LC
			arr0[Mesh.ARRAY_CUSTOM1] = BD
		arr0[Mesh.ARRAY_INDEX] = I
		var m0 := ArrayMesh.new()
		m0.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr0, [], {}, _custom_flags(has_lith))
		stats["ground_tris"] += iw / 3
		return m0

	var ne := nx * 2 + (nz - 2) * 2
	var edge := PackedInt32Array()
	edge.resize(ne)
	var ep := 0
	for ii in range(nx):
		edge[ep] = ii; ep += 1
	for jj in range(1, nz):
		edge[ep] = jj * nx + nx - 1; ep += 1
	for ii in range(nx - 2, -1, -1):
		edge[ep] = (nz - 1) * nx + ii; ep += 1
	for jj in range(nz - 2, 0, -1):
		edge[ep] = jj * nx; ep += 1

	V.resize(nv + ne)
	N.resize(nv + ne)
	C.resize(nv + ne)
	if has_clim:
		UV.resize(nv + ne)
		UV2.resize(nv + ne)
	if has_lith:
		LC.resize((nv + ne) * 4)
		BD.resize((nv + ne) * 4)
	for ek in range(ne):
		var e: int = edge[ek]
		var dst: int = nv + ek
		V[dst] = V[e] - Vector3(0.0, 8.0, 0.0)
		N[dst] = N[e]
		C[dst] = C[e]
		if has_clim:
			UV[dst] = UV[e]
			UV2[dst] = UV2[e]
		if has_lith:
			var e4 := e * 4
			var d4 := dst * 4
			LC[d4] = LC[e4]; LC[d4 + 1] = LC[e4 + 1]; LC[d4 + 2] = LC[e4 + 2]; LC[d4 + 3] = LC[e4 + 3]
			BD[d4] = BD[e4]; BD[d4 + 1] = BD[e4 + 1]; BD[d4 + 2] = BD[e4 + 2]; BD[d4 + 3] = BD[e4 + 3]

	var total_i := iw + ne * 12
	I.resize(total_i)
	var si := iw
	for k in range(ne):
		var kn := (k + 1) % ne
		var t0: int = edge[k]
		var t1: int = edge[kn]
		var s0: int = nv + k
		var s1: int = nv + kn
		if bedded:
			var ea := mini(t0 % nx, t1 % nx)
			var eb := mini(t0 / nx, t1 / nx)
			if _bed_cell(near_ring, i0 + mini(ea, nx - 2), j0 + mini(eb, nz - 2)):
				continue
		I[si] = t0; I[si + 1] = s0; I[si + 2] = t1
		I[si + 3] = t1; I[si + 4] = s0; I[si + 5] = s1
		I[si + 6] = t0; I[si + 7] = t1; I[si + 8] = s0
		I[si + 9] = t1; I[si + 10] = s1; I[si + 11] = s0
		si += 12
	if si < total_i:
		I.resize(si)
		total_i = si

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	if has_clim:
		arr[Mesh.ARRAY_TEX_UV] = UV
		arr[Mesh.ARRAY_TEX_UV2] = UV2
	if has_lith:
		arr[Mesh.ARRAY_CUSTOM0] = LC
		arr[Mesh.ARRAY_CUSTOM1] = BD
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, _custom_flags(has_lith))
	stats["ground_tris"] += total_i / 3
	return m


## the rock's colour at a point: the bake's own (clim bytes 6-8, blurred over the blocks' contacts) where it has eight bytes a
## cell, else the palette's for the lithology byte; alpha 0 past the baked rings
func rock_colour_at(x: float, z: float, cl: Vector3) -> Color:
	if cl.x < 0.0:
		return Color(0, 0, 0, 0)
	for g: Array in [[near_clim, n_near, c_near, h_near], [mid_clim, n_mid, c_mid, h_mid], [wide_clim, n_wide, c_wide, h_wide]]:
		var a: PackedByteArray = g[0]
		var n: int = g[1]
		var hf: float = g[3]
		if a.is_empty() or absf(x) >= hf or absf(z) >= hf:
			continue
		var stride: int = int(a.size() / (n * n))
		if stride < 8:
			break
		var k: int = _clim_k(a, n, g[2], hf, x, z)
		var o: int = 7 if stride >= 10 else 5
		return Color(a[k + o] / 255.0, a[k + o + 1] / 255.0, a[k + o + 2] / 255.0, 1.0)
	return _litho_colour(cl.z)


## CUSTOM0 (the rock's colour, RGBA8) and CUSTOM1 (its bedding, RGBA float), when the site has them
func _custom_flags(on: bool) -> int:
	if not on:
		return 0
	return (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)


## a lithology byte's colour from the site's palette (the first entry whose u_max it is under); u < 0: none (alpha 0)
func _litho_colour(u: float) -> Color:
	if u < 0.0 or litho_palette.is_empty():
		return Color(0, 0, 0, 0)
	for e_v: Variant in litho_palette:
		var e: Array = e_v
		if u < float(e[0]):
			return Color(float(e[1]), float(e[2]), float(e[3]), 1.0)
	var l: Array = litho_palette[litho_palette.size() - 1]
	return Color(float(l[1]), float(l[2]), float(l[3]), 1.0)


## a laguna: still water (shaders/water_still.gdshader, core/water's still kind) at its level over its box; the ground above
## the level hides the rest, so the shore is the ground's own contour
## Its OPEN EDGES (2026-12-14): where the box's side stands over ground under the level (a box across a gorge) the edge's vertices
## go clear (COLOR.a 0; water_still edge_fade), so the water thins out over one cell there, not a straight cut sheet in the air
func _lake(parent: Node3D, L: Dictionary) -> void:
	var b: Array = L["box"]
	var w: float = float(b[2]) - float(b[0])
	var d: float = float(b[3]) - float(b[1])
	var sw := int(clampf(w / 24.0, 1.0, 64.0))
	var sd := int(clampf(d / 24.0, 1.0, 64.0))
	var lv := float(L["level"])
	var cxm := (float(b[0]) + float(b[2])) * 0.5
	var czm := (float(b[1]) + float(b[3])) * 0.5
	var pm := ArrayMesh.new()
	var GV := PackedVector3Array()
	var GN := PackedVector3Array()
	var GU := PackedVector2Array()
	var GC := PackedColorArray()
	var GI := PackedInt32Array()
	var open_n := 0
	for j in range(sd + 1):
		for i in range(sw + 1):
			var lx := -w * 0.5 + w * float(i) / float(sw)
			var lz := -d * 0.5 + d * float(j) / float(sd)
			GV.append(Vector3(lx, 0.0, lz))
			GN.append(Vector3.UP)
			GU.append(Vector2(float(i) / float(sw), float(j) / float(sd)))
			var a := 1.0
			if (i == 0 or j == 0 or i == sw or j == sd) and height_at(cxm + lx, czm + lz) < lv - 0.25:
				# open unless water at this level goes on past it (a big lake's next row, a neighbour: a seam, not an edge)
				var ox := -3.0 if i == 0 else (3.0 if i == sw else 0.0)
				var oz := -3.0 if j == 0 else (3.0 if j == sd else 0.0)
				if not (_water_on(cxm + lx + ox, czm + lz, lv) or _water_on(cxm + lx, czm + lz + oz, lv) or _water_on(cxm + lx + ox, czm + lz + oz, lv)):
					a = 0.0
					open_n += 1
			GC.append(Color(1.0, 1.0, 1.0, a))
	for j2 in range(sd):
		for i2 in range(sw):
			var v0 := j2 * (sw + 1) + i2
			# clockwise seen from above (Godot's front faces): these face up
			GI.append_array([v0, v0 + 1, v0 + sw + 2, v0, v0 + sw + 2, v0 + sw + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = GV
	arr[Mesh.ARRAY_NORMAL] = GN
	arr[Mesh.ARRAY_TEX_UV] = GU
	arr[Mesh.ARRAY_COLOR] = GC
	arr[Mesh.ARRAY_INDEX] = GI
	pm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new()
	mat.shader = STILL_SHADER
	KWaterBake.shore_material(mat)   # the shore (krator/water_bake.gd; --no-water-shore off)
	if water_clear:
		KWaterBake.clear_material(mat, 2.0)
	mat.set_shader_parameter("edge_fade", open_n > 0)
	mat.set_shader_parameter("colour", L.get("colour", lake_colour))
	mat.set_shader_parameter("roughness", 0.05)
	var mi := MeshInstance3D.new()
	mi.name = str(L.get("id", "Laguna"))
	mi.mesh = pm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3((float(b[0]) + float(b[2])) * 0.5, float(L["level"]), (float(b[1]) + float(b[3])) * 0.5)
	parent.add_child(mi)
	stats["lakes"] = int(stats.get("lakes", 0)) + 1


## whether a lake's water lies at (x, z) or within 30 m of it (8 ways, at 12 and 30 m)
func _near_lake(x: float, z: float) -> bool:
	if not lake_at(x, z).is_empty():
		return true
	for r: float in [12.0, 30.0]:
		for k in range(8):
			var a := TAU * float(k) / 8.0
			if not lake_at(x + cos(a) * r, z + sin(a) * r).is_empty():
				return true
	return false


## whether a lake at `level` (within 0.5 m) holds water at (x, z): past a sheet's rim, the water goes on there
func _water_on(x: float, z: float, level: float) -> bool:
	var L := lake_at(x, z)
	return not L.is_empty() and absf(float(L["level"]) - level) < 0.5


## a ring's heights for its collision, its samples more than two of its cells inside the finer ring's square (inner_half) sunk 90 m
func _sunk(a: PackedFloat32Array, n: int, cell: float, half: float, inner_half: float) -> PackedFloat32Array:
	var out := a.duplicate()
	var lim := inner_half - 2.0 * cell
	if lim <= 0.0:
		return out
	for j in range(n):
		var z := -half + j * cell
		if absf(z) >= lim:
			continue
		for i in range(n):
			var x := -half + i * cell
			if absf(x) < lim:
				out[j * n + i] = a[j * n + i] - 90.0
	return out


func _heightmap_body(parent: Node3D, name: String, a: PackedFloat32Array, n: int, cell: float) -> void:
	var body := StaticBody3D.new()
	body.name = name
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = n
	hm.map_depth = n
	# a heightmap's samples are 1 unit apart, so it must be scaled to the cell; physics takes only a UNIFORM scale on a shape
	# (a (cell, 1, cell) scale snags a walker on the triangle edges), so the heights go in divided by the cell and scale back up
	var scaled := PackedFloat32Array()
	scaled.resize(a.size())
	for i in range(a.size()):
		scaled[i] = a[i] / cell
	hm.map_data = scaled
	cs.shape = hm
	cs.scale = Vector3(cell, cell, cell)
	body.add_child(cs)
	parent.add_child(body)


func _heightmap_sub(parent: Node3D, sub_name: String, a: PackedFloat32Array, n: int, cell: float, half: float, i0: int, i1: int, j0: int, j1: int) -> void:
	var w := i1 - i0 + 1
	var d := j1 - j0 + 1
	if w < 2 or d < 2:
		return
	var scaled := PackedFloat32Array()
	scaled.resize(w * d)
	for dj in range(d):
		var src_row := (j0 + dj) * n + i0
		var dst_row := dj * w
		for di in range(w):
			scaled[dst_row + di] = a[src_row + di] / cell
	var body := StaticBody3D.new()
	body.name = sub_name
	body.position = Vector3(-half + float(i0 + i1) * 0.5 * cell, 0.0, -half + float(j0 + j1) * 0.5 * cell)
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = w
	hm.map_depth = d
	hm.map_data = scaled
	cs.shape = hm
	cs.scale = Vector3(cell, cell, cell)
	body.add_child(cs)
	parent.add_child(body)


func _near_collision(near_body: Node3D) -> void:
	var holes: Array = meta.get("holes", []) as Array
	if holes.is_empty():
		_heightmap_body(near_body, "NearHeightMap", _bed_sunk(near, true), n_near, c_near)
		return
	var H: Dictionary = holes[0]
	var hx := float(H.get("x", 0.0))
	var hz := float(H.get("z", 0.0))
	var hr := float(H.get("r", 8.0))
	var pad := hr + c_near
	var i0 := clampi(int(floor((hx - pad + h_near) / c_near)), 1, n_near - 2)
	var i1 := clampi(int(ceil((hx + pad + h_near) / c_near)), 1, n_near - 2)
	var j0 := clampi(int(floor((hz - pad + h_near) / c_near)), 1, n_near - 2)
	var j1 := clampi(int(ceil((hz + pad + h_near) / c_near)), 1, n_near - 2)
	_heightmap_sub(near_body, "NearHeightMap_N", near, n_near, c_near, h_near, 0, n_near - 1, 0, j0)
	_heightmap_sub(near_body, "NearHeightMap_S", near, n_near, c_near, h_near, 0, n_near - 1, j1, n_near - 1)
	_heightmap_sub(near_body, "NearHeightMap_W", near, n_near, c_near, h_near, 0, i0, j0, j1)
	_heightmap_sub(near_body, "NearHeightMap_E", near, n_near, c_near, h_near, i1, n_near - 1, j0, j1)


## a flowing ribbon along a polyline of [x, z, level]: `width` across, its surface `lift` over the line's level, CUSTOM0 the
## current (vx, vz, slope, bank) water_flow.gdshader reads. Subdivides coarse polylines (e.g. 256 m region streams) into
## smooth <= 8 m Catmull-Rom steps and multi-strip feathered cross-sections clamped above ground so rivers never break up!
## A RIVER'S CURRENT AND WHITE WATER, BAKED (the owner, 2026-12-14, after Waterways, godotengine.org asset 805: its flow and foam
## maps baked from the river's curve and what stands in the water). `S` (a region stream: its "flow", 1 when absent) sets the
## current: 1.2 m/s times flow, faster down a slope (x 1 + 3 slope), fastest mid-channel (x 1 - 0.55 u^2 across), turned aside
## round ground that stands over the channel's floor (down its fall line). Each vertex carries its foam (CUSTOM1.y,
## water_flow.gdshader use_bake): bars and rocks standing over the floor, and fast water; a flat (carved) bed runs clear
func _ribbon(parent: Node3D, name: String, line: Array, width: float, lift: float, shallow: Color, deep: Color, S: Dictionary = {}) -> void:
	if line.size() < 2:
		return
	var flow_k := float(S.get("flow", 1.0))
	# IN ITS OWN BED ("bed": channels.json's lines): the line's level is the water's, and its banks cut it off: nothing is lifted
	# over the ground. "ends": the metres over which its first and its last end thin out to nothing
	var in_bed := bool(S.get("bed", false))
	var clamp_ground := lift >= 0.0 and not in_bed
	# "calm": a ditch narrower than the foam's own scale, which would whiten it from bank to bank: no shoals, no wakes, a thin edge
	var calm := bool(S.get("calm", false))
	var min_clear := maxf(lift, 0.24) if clamp_ground else lift
	var pts_sub: Array[Vector3] = []
	# a line point's 4th figure is the river's width there (krator/xa_region_ground.gd river_widths): the rows take it,
	# lerped, and `width` is then the widest (the columns across are set by it)
	var w_rows := PackedFloat32Array()
	var has_w := (line[0] as Array).size() > 3
	var n_in := line.size()
	for i in range(n_in - 1):
		var a: Array = line[i]
		var b: Array = line[i + 1]
		var pm1: Array = line[maxi(i - 1, 0)]
		var p2: Array = line[mini(i + 2, n_in - 1)]
		var p0_2 := Vector2(float(a[0]), float(a[1]))
		var p1_2 := Vector2(float(b[0]), float(b[1]))
		var seg_len := p0_2.distance_to(p1_2)
		if seg_len < 0.05 and i < n_in - 2:
			continue
		var n_sub := clampi(int(ceil(seg_len / 8.0)), 1, 48)
		var use_spline := seg_len > 20.0 and n_in >= 3
		var pm1_2 := Vector2(float(pm1[0]), float(pm1[1]))
		var p2_2 := Vector2(float(p2[0]), float(p2[1]))
		var s_end := n_sub if (i == n_in - 2) else (n_sub - 1)
		for s_i in range(s_end + 1):
			var t := float(s_i) / float(n_sub)
			var xz: Vector2
			if use_spline:
				var t2 := t * t
				var t3 := t2 * t
				xz = 0.5 * ((2.0 * p0_2) + (-pm1_2 + p1_2) * t + (2.0 * pm1_2 - 5.0 * p0_2 + 4.0 * p1_2 - p2_2) * t2 + (-pm1_2 + 3.0 * p0_2 - 3.0 * p1_2 + p2_2) * t3)
			else:
				xz = p0_2.lerp(p1_2, t)
			var y_line := lerpf(float(a[2]), float(b[2]), t)
			if clamp_ground:
				y_line = maxf(y_line, height_at(xz.x, xz.y))
			pts_sub.append(Vector3(xz.x, y_line, xz.y))
			if has_w:
				w_rows.append(lerpf(float(a[3]) if a.size() > 3 else width, float(b[3]) if b.size() > 3 else width, t))
	if pts_sub.size() < 2:
		return
	# THE WATER OVER ITS BED'S STEPS (2026-12-15). A carved bed falls in steps (a flat run at the lowest ground yet, then a drop
	# where the ground dips), and the rows, 8 m apart, ran straight from above a step's lip to below its foot: over the run's end
	# the water lay under the bed and the ground stood through it (the Girin's headwater in patches, the Sitār's lower reach white
	# round the "rocks" the bake read there). A row is added where the ground between two rows stands over the straight water
	# between them (at the worst of five points, again on each half, to four deep), so the water holds over a run to its lip
	# and falls from there: the step's own cascade
	if clamp_ground and water_steps:
		var R2: Array[Vector3] = [pts_sub[0]]
		var W2: Array = []                 # (an Array: a packed one is passed by value, and _ribbon_fill appends to it)
		if has_w:
			W2.append(w_rows[0])
		for i2 in range(1, pts_sub.size()):
			_ribbon_fill(R2, W2, pts_sub[i2 - 1], pts_sub[i2], w_rows[i2 - 1] if has_w else 0.0, w_rows[i2] if has_w else 0.0, min_clear, has_w, 0)
		stats["water_rows_added"] = int(stats.get("water_rows_added", 0)) + R2.size() - pts_sub.size()
		pts_sub = R2
		w_rows = PackedFloat32Array(W2)
	if has_w:
		width = 0.0
		for wr in w_rows:
			width = maxf(width, wr)

	var mg := clampf(width * 0.14, 0.30, 1.50)
	var hw := width * 0.5 + mg
	var na := clampi(int(ceil((hw * 2.0) / 6.0)), 3, 10)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var CU := PackedFloat32Array()
	var CB := PackedFloat32Array()        # CUSTOM1: keep (1), baked foam, speed (m/s), 0
	var UW := PackedVector2Array()        # UV: the row's width (m), 0
	var I := PackedInt32Array()
	var speed: float = KWaterBake.BASE_SPEED * flow_k
	var baking := KWaterBake.on()           # --no-water-bake: the even current of before, no white water
	# what stands in the water, for the bake: the ground, and what a region sets in its channels (its rapids' rocks)
	var ground_fn := _water_ground()
	var n_rows := pts_sub.size()
	# ENDS IN A LAKE (2026-12-14): a ribbon whose source or mouth lies in a lake's water fades in (out) over END_FADE m from it
	# (CUSTOM1.x, water_flow use_keep) instead of a square end lying on the lake: the lake's water takes it over
	var END_FADE := 40.0
	var along := PackedFloat32Array()
	along.resize(n_rows)
	for r0 in range(1, n_rows):
		along[r0] = along[r0 - 1] + Vector2(pts_sub[r0].x - pts_sub[r0 - 1].x, pts_sub[r0].z - pts_sub[r0 - 1].z).length()
	var total := along[n_rows - 1] if n_rows > 0 else 0.0
	# (within END_NEAR m: a source trimmed out of its lake starts on the bank just over the water)
	var fade_a := n_rows > 1 and _near_lake(pts_sub[0].x, pts_sub[0].z)
	var fade_b := n_rows > 1 and _near_lake(pts_sub[n_rows - 1].x, pts_sub[n_rows - 1].z)
	var ends: Vector2 = S.get("ends", Vector2.ZERO)
	for r in range(n_rows):
		var p := pts_sub[r]
		# the row's own width (a river widening downstream), its columns spread over it
		var rw := w_rows[r] if has_w else width
		var rhw := rw * 0.5 + mg               # (one margin for all rows: the shader's edge fade reads it)
		var keep := 1.0
		if fade_a:
			keep *= smoothstep(0.0, END_FADE, along[r])
		if fade_b:
			keep *= smoothstep(0.0, END_FADE, total - along[r])
		if ends.x > 0.0:
			keep *= smoothstep(0.0, ends.x, along[r])
		if ends.y > 0.0:
			keep *= smoothstep(0.0, ends.y, total - along[r])
		var q := pts_sub[mini(r + 1, n_rows - 1)]
		var o := pts_sub[maxi(r - 1, 0)]
		if water_slope_run > 0.0:
			var rq := r
			while rq < n_rows - 1 and along[rq] - along[r] < water_slope_run * 0.5:
				rq += 1
			var ro := r
			while ro > 0 and along[r] - along[ro] < water_slope_run * 0.5:
				ro -= 1
			q = pts_sub[maxi(rq, mini(r + 1, n_rows - 1))]
			o = pts_sub[mini(ro, maxi(r - 1, 0))]
		var dir := Vector2(q.x - o.x, q.z - o.z)
		if dir.length() < 1e-6:
			dir = Vector2(1.0, 0.0)
		dir = dir.normalized()
		var nrm := Vector2(-dir.y, dir.x)
		var run: float = maxf(Vector2(q.x - o.x, q.z - o.z).length(), 1.0)
		var slope: float = clampf((o.y - q.y) / run, 0.0, 0.35)
		var row_y := p.y + (min_clear if clamp_ground else lift)
		if clamp_ground:
			for frac: float in [-0.55, 0.0, 0.55]:
				var bx := p.x + nrm.x * (rw * 0.5 * frac)
				var bz := p.z + nrm.y * (rw * 0.5 * frac)
				row_y = maxf(row_y, height_at(bx, bz) + min_clear)
		var row_speed := KWaterBake.row_speed(speed, slope)
		# the row's channel floor: the lowest ground under its water. What stands over it (a bar, a rock, a step) breaks the
		# surface; a flat bed (a carved one) runs clear. (Not the water's depth: a ribbon rides a hand's breadth over its bed
		# everywhere, so depth alone would whiten every river.)
		var hgs := PackedFloat32Array()
		var floor_y := INF
		for k0 in range(na + 1):
			var u0 := (float(k0) / float(na)) * 2.0 - 1.0
			var h0 := height_at(p.x + nrm.x * u0 * rhw, p.z + nrm.y * u0 * rhw)
			hgs.append(h0)
			if rw * 0.5 - absf(u0 * rhw) > 0.0:
				floor_y = minf(floor_y, h0)
		if calm:
			floor_y = INF
		for k in range(na + 1):
			var u_s := (float(k) / float(na)) * 2.0 - 1.0
			var off_m := u_s * rhw
			var vx := p.x + nrm.x * off_m
			var vz := p.z + nrm.y * off_m
			var vy := row_y
			var hg := hgs[k]
			if clamp_ground:
				var edge_clear := min_clear if absf(u_s) <= 0.80 else 0.06
				vy = maxf(vy, hg + edge_clear)
			var bank_d := rw * 0.5 - absf(off_m)
			V.append(Vector3(vx, vy, vz))
			N.append(Vector3.UP)
			UW.append(Vector2(rw, 0.0))
			# the current: fastest mid-channel, turned off ground that stands up over the channel's floor (down its fall line);
			# the white water where that ground breaks the surface and where the water runs fast (krator/water_bake.gd, shared)
			if baking:
				var b := KWaterBake.vertex(dir, row_speed, u_s, bank_d, vy, hg, floor_y, ground_fn, vx, vz)
				CU.append_array([b.x, b.y, slope, bank_d])
				CB.append_array([keep, b.z * keep, b.w, 0.0])
			else:
				CU.append_array([dir.x * speed, dir.y * speed, slope, bank_d])
				CB.append_array([keep, 0.0, speed, 0.0])
	var stride := na + 1
	for r2 in range(n_rows - 1):
		for k2 in range(na):
			var a0: int = r2 * stride + k2
			var b0: int = a0 + stride
			I.append_array([a0, b0, a0 + 1, a0 + 1, b0, b0 + 1])
	if laid_down != null:
		(laid_down as Array).append([V, I])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_CUSTOM0] = CU
	arr[Mesh.ARRAY_CUSTOM1] = CB
	arr[Mesh.ARRAY_TEX_UV] = UW
	arr[Mesh.ARRAY_INDEX] = I
	# the flow texture (krator/water_bake.gd: Waterways' bake, round what breaks the surface and wakes behind it; --no-water-flowtex off)
	var ftex: Dictionary = KWaterBake.flow_texture(V, CU, CB, stride, ground_fn, _water_salt(S), water_pillow) if baking and not calm and KWaterBake.tex_on() else {}
	if ftex.has("uv2"):
		arr[Mesh.ARRAY_TEX_UV2] = ftex["uv2"]
		stats["water_tex_ms"] = float(stats.get("water_tex_ms", 0.0)) + float(ftex["stats"]["ms"])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	var mat := ShaderMaterial.new()
	mat.shader = FLOW_SHADER
	mat.set_shader_parameter("use_bake", baking)
	mat.set_shader_parameter("use_keep", fade_a or fade_b or ends != Vector2.ZERO)
	mat.set_shader_parameter("use_thin", water_thin)
	mat.set_shader_parameter("shallow", Vector3(shallow.r, shallow.g, shallow.b))
	mat.set_shader_parameter("deep", Vector3(deep.r, deep.g, deep.b))
	mat.set_shader_parameter("margin", mg)
	if ftex.has("tex"):
		KWaterBake.flow_tex_material(mat, ftex["tex"])
	if calm:
		mat.set_shader_parameter("wk_flow_f", Vector2(0.2, 0.12))
	for key: String in water_foam:
		mat.set_shader_parameter(key, water_foam[key])
	if water_clear:
		KWaterBake.clear_material(mat)
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	stats["water_ribbons"] += 1


## a row from a to b (THE WATER OVER ITS BED'S STEPS, _ribbon): b alone where the ground between them lies under the straight
## water, else a row at the worst point first (the ground's height there and `clear`), each half filled the same way
func _ribbon_fill(out: Array[Vector3], wout: Array, a: Vector3, b: Vector3, wa: float, wb: float, clear: float,
		has_w: bool, depth: int) -> void:
	var worst := 0.05
	var tw := -1.0
	var gy := 0.0
	if depth < 4 and Vector2(b.x - a.x, b.z - a.z).length() > 1.0:
		for j in range(1, 6):
			var t := float(j) / 6.0
			var g := height_at(lerpf(a.x, b.x, t), lerpf(a.z, b.z, t)) + clear
			var over := g - lerpf(a.y, b.y, t)
			if over > worst:
				worst = over
				tw = t
				gy = g
	if tw < 0.0:
		out.append(b)
		if has_w:
			wout.append(wb)
		return
	var m := Vector3(lerpf(a.x, b.x, tw), gy, lerpf(a.z, b.z, tw))
	var wm := lerpf(wa, wb, tw)
	_ribbon_fill(out, wout, a, m, wa, wm, clear, has_w, depth + 1)
	_ribbon_fill(out, wout, m, b, wm, wb, clear, has_w, depth + 1)


## the ground a ribbon's flow bake reads as what stands in its water (a region adds its channels' rocks: xa_region_ground)
func _water_ground() -> Callable:
	return Callable(self, "height_at")


## a ribbon's flow-texture cache salt (what its bake reads that its arrays and ground samples do not: a region's rocks)
func _water_salt(_S: Dictionary) -> String:
	return ""


func build(terrain_root: Node3D, water_root: Node3D) -> void:
	mat_ground = _layers_material()
	_crust_cracks()
	_build_ring(terrain_root, "Near", Callable(self, "_near_at"), c_near, h_near, 0.0, 0.0)
	_build_ring(terrain_root, "Mid", Callable(self, "_mid_at"), c_mid, h_mid, h_near - c_mid, 0.5)
	if not wide.is_empty():
		_build_ring(terrain_root, "Wide", Callable(self, "_wide_at"), c_wide, h_wide, h_mid - c_wide, 0.7)
	_build_ring(terrain_root, "Far", Callable(self, "far_at"), far_cell, far_half, (h_wide if not wide.is_empty() else h_mid) - far_cell, 1.0)
	# collision: the near and the mid rings (the far land is out of reach)
	var near_body := Node3D.new()
	near_body.name = "GroundCollision"
	terrain_root.add_child(near_body)
	_near_collision(near_body)
	if not beds_mid.is_empty():
		_build_beds(terrain_root, near_body)
	# a coarser map under a finer one: its coarse cells span the finer ground's hummocks, so lowered by only a hand it still stands
	# over the ground where the ground dips (a ceiling the walker cannot leave: Guari's hamlets 6 km out, G6c). So its samples
	# well inside the finer map's square sink 60 m; its band at the finer map's edge stays (a hand under, as before), so the two
	# meet where the finer one ends
	_heightmap_body(near_body, "MidHeightMap", _sunk(_bed_sunk(mid, false), n_mid, c_mid, h_mid, h_near), n_mid, c_mid)
	(near_body.get_node("MidHeightMap") as Node3D).position.y = -0.35
	if not wide.is_empty():
		_heightmap_body(near_body, "WideHeightMap", _sunk(wide, n_wide, c_wide, h_wide, h_mid), n_wide, c_wide)
		(near_body.get_node("WideHeightMap") as Node3D).position.y = -0.7
	for L_v: Variant in lakes:
		_lake(water_root, L_v as Dictionary)
	# a site's streams (ground.json streams_lines: [{id, w, pts: [[x, z, y]...]}]): water ribbons on the flow shader, a hand
	# over the ground's own height along each (the near ring's where it reaches, else the mid's)
	for S_v: Variant in (meta.get("streams_lines", []) as Array):
		var S: Dictionary = S_v
		var line: Array = []
		for p_v: Variant in (S["pts"] as Array):
			var p: Array = p_v
			# a line that carries its own bed (`bed_y`: the valley's rivers, whose bake makes the bed fall all the way and holds
			# it level to a fall's rim) is drawn on it; any other on the ground under each point
			line.append([float(p[0]), float(p[1]), float(p[2]) if bool(S.get("bed_y", false)) else height_at(float(p[0]), float(p[1]))])
		# a stream's own lift (a river in a channel cut for it: the valley's, bake_valley.py); a hand's breadth otherwise. "calm":
		# a narrow one on a laid floor (Erehwon's rill), which the ground under that floor must not whiten
		_ribbon(water_root, str(S.get("id", "Stream")), line, float(S.get("w", 2.0)), float(S.get("lift", 0.14)), Color(0.10, 0.20, 0.20), Color(0.02, 0.06, 0.07), {"calm": bool(S.get("calm", false))})
	# the water in its own bed (channels.json): at its level, cut off by its banks; the river thins out where the mid ring ends, the
	# leat comes out of the river's water and thins out at the tanks
	if not beds.is_empty():
		for W: Array in [["BrukCedra", "river", Vector2(60.0, 60.0), Color(0.13, 0.27, 0.22), Color(0.012, 0.05, 0.052)],
				["Leat", "leat", Vector2(4.0, 12.0), Color(0.16, 0.30, 0.26), Color(0.03, 0.08, 0.07)]]:
			if beds.has(W[1]):
				_ribbon(water_root, W[0], _as_drawn(get(W[1])), float((beds[W[1]] as Dictionary)["w"]), 0.0, W[3], W[4], {"bed": true, "ends": W[2], "calm": W[1] == "leat"})
		return
	# the water: the Bruk cedra (its bed + 1.9 m, 16 m across) and the leat (its level, 2.6 m across), where the site has them
	if not river.is_empty():
		var riv_line: Array = []
		for p_v: Variant in river:
			var p: Array = p_v
			riv_line.append([float(p[0]), float(p[1]), float(p[2]) + 1.9])
		_ribbon(water_root, "BrukCedra", riv_line, 16.0, 0.0, Color(0.13, 0.27, 0.22), Color(0.012, 0.05, 0.052))
	if not leat.is_empty():
		_ribbon(water_root, "Leat", leat, 2.6, -0.12, Color(0.16, 0.30, 0.26), Color(0.03, 0.08, 0.07))


func _near_at(x: float, z: float) -> float:
	return _grid(near, n_near, c_near, h_near, x, z)


func _mid_at(x: float, z: float) -> float:
	if absf(x) <= h_mid and absf(z) <= h_mid:
		return _grid(mid, n_mid, c_mid, h_mid, x, z)
	return _wide_at(x, z)
