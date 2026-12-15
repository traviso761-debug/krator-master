# Catch & Bowl Core Coastline, Biome-Polygon & Float-Raster Builder (`godot/krator/catch_bowl_coast.gd`)
# Faithful GDScript twin of `core/coast/30-core-coast.js` (`KCOAST`):
#   1. Separates small alpine cirque tarns (<= 10 cells, e.g. East Godsgate Cirque Tarn) from regional basins
#      (Bowl Great Salt Lake, Lake Vapora, Gate Tarn) via connected components so tarns keep crisp unshrunk basins
#      while 2 km stair-stepped lake & river-arm masks are Gaussian-smoothed into C2 continuous contours.
#   2. Classifies shores (`sand`, `shingle`, `rock`, `cliff`, `marsh`/salt-playa) from inland slope, geology, rain & temp,
#      evaluates 4-octave `KRand` C2 quintic domain warp + fine shoreline contour perturbation, and guards settlement pins.
#   3. Applies `KCOAST.shape()` (carried bare land + class beach/shelf/cliff profile + strict sign rule:
#      `c > 0 => h > wlevel`, `c < 0 => h < wlevel`) and builds a crack-free adaptively subdivided terrain mesh
#      (`250 m` coastal sub-quads stitched via watertight edge fans into the `2000 m` interior grid) + `250 m` water mesh.
#   4. Packs float32 `cb_height_tex` (`FORMAT_RF`), smooth half-float `cb_climate_tex` (`FORMAT_RGBAH`),
#      `1000 m` half-float `cb_coast_tex` (`FORMAT_RGBAH`), and smooth biome-polygon `cb_biome_tex` (`FORMAT_RGBAH`).
extends RefCounted

const KRand := preload("res://tests/rand/krand.gd")
const ReliefScript := preload("res://krator/catch_bowl_relief.gd")
const COAST_SEED := 918273
const SUB := 4                          # 2000 m / 4 = 500 m coastal terrain & water mesh (pixel shaders evaluate sub-meter contour)
const SUB_BAND_M := 6200.0              # 2 km cells within 6.2 km of raw water subdivide to 500 m

var nx := 0
var nz := 0
var step_m := 2000.0
var cnx := 0
var cnz := 0
var c_step_m := 1000.0

var raw_heights := PackedFloat32Array()
var f_raw_m := PackedFloat32Array()      # nx * nz signed distance in metres (<0 water, >0 land)
var wlev_grid := PackedFloat32Array()    # nx * nz propagated water surface height (m)
var tarn_mask := PackedFloat32Array()    # nx * nz 1.0 near small alpine cirque tarns, 0.0 on large lakes

# 2x (1000 m) coast grids (cnx * cnz)
var c0_grid := PackedFloat32Array()      # warped signed coastline contour in metres (<0 water, >0 land)
var cwlev_grid := PackedFloat32Array()   # smooth water level in metres
var crock_grid := PackedFloat32Array()   # 0 = shelving beach/playa, 0.5 = rocky shingle, 1.0 = cliff
var cmarsh_grid := PackedFloat32Array()  # 0..1 flat salt-playa / monsoon-marsh shelving factor
var clanh_grid := PackedFloat32Array()   # carried bare inland elevation across the shore zone (m)

# Biome polygon smooth weights on nx * nz (1=catch, 2=bowl, 3=se_wall, 4=stalker_range, 5=stalker_gate, 6=twins + white_gills)
var poly_raw := PackedByteArray()
var bio_twins := PackedFloat32Array()
var bio_gills := PackedFloat32Array()
var bio_sgate := PackedFloat32Array()
var bio_srange := PackedFloat32Array()

# The Twins' 500 m mountain relief (`catch_bowl_relief.gd`), an offset on `raw_heights`; null with `--relief=0`
var relief: RefCounted = null

var cb_height_tex: ImageTexture
var cb_climate_tex: ImageTexture
var cb_coast_tex: ImageTexture
var cb_biome_tex: ImageTexture


# Exact twin of `km_h` in `res://shaders/lib/breakup.gdshaderinc`
static func _km_h(qx: float, qy: float, qz: float) -> float:
	var px := fposmod(qx * 0.1031, 1.0)
	var py := fposmod(qy * 0.1031, 1.0)
	var pz := fposmod(qz * 0.1031, 1.0)
	var d := px * (pz + 31.32) + py * (py + 31.32) + pz * (px + 31.32)
	px += d
	py += d
	pz += d
	return fposmod((px + py) * pz, 1.0)


# Exact twin of rotated C2 quintic `km_q2` in `catch_bowl_ground.gdshader` / `catch_bowl_water.gdshader`
static func _km_q2(x: float, z: float, r00: float, r01: float, r10: float, r11: float, scale_m: float, seed: float) -> float:
	var inv_s := 1.0 / maxf(scale_m, 1e-3)
	var px := (r00 * x + r10 * z) * inv_s
	var pz := (r01 * x + r11 * z) * inv_s
	var ix := floorf(px)
	var iz := floorf(pz)
	var fx := px - ix
	var fz := pz - iz
	var ux := fx * fx * fx * (fx * (fx * 6.0 - 15.0) + 10.0)
	var uz := fz * fz * fz * (fz * (fz * 6.0 - 15.0) + 10.0)
	var iwx := fposmod(ix, 4096.0)
	var iwz := fposmod(iz, 4096.0)
	var iwx1 := fposmod(ix + 1.0, 4096.0)
	var iwz1 := fposmod(iz + 1.0, 4096.0)
	var a := _km_h(iwx, iwz, seed)
	var b := _km_h(iwx1, iwz, seed)
	var c := _km_h(iwx, iwz1, seed)
	var d := _km_h(iwx1, iwz1, seed)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


# Shared sub-kilometre shoreline perturbation (`380 m` & `115 m` octaves; finer `28 m` & `7.5 m` run in fragment shader)
static func fine_coast_m(wx: float, wz: float, rock_w: float, marsh_w: float) -> float:
	var amp := lerpf(72.0, 26.0, clampf(rock_w, 0.0, 1.0)) * (1.0 + 0.45 * clampf(marsh_w, 0.0, 1.0))
	var n1 := _km_q2(wx, wz, 0.80, -0.60, 0.60, 0.80, 380.0, 83.0) - 0.5
	var n2 := _km_q2(wx, wz, 0.5547002, 0.8320503, -0.8320503, 0.5547002, 115.0, 89.0) - 0.5
	return (n1 * 0.72 + n2 * 0.28) * 2.0 * amp


func build(
		heights: PackedFloat32Array,
		raw_w: PackedFloat32Array,
		wlevels_in: PackedFloat32Array,
		rain_mm: PackedFloat32Array,
		temp_c: PackedFloat32Array,
		geol_idx: PackedByteArray,
		poly_bytes: PackedByteArray,
		in_nx: int,
		in_nz: int,
		in_m: float,
		meta: Dictionary) -> void:
	nx = in_nx
	nz = in_nz
	step_m = in_m
	raw_heights = heights
	poly_raw = poly_bytes
	var n_tot := nx * nz

	# --- 1. Connected components on `raw_w` to distinguish small cirque tarns (<= 10 px) from big lakes ---
	var comp_id := PackedInt32Array()
	comp_id.resize(n_tot)
	comp_id.fill(-1)
	var comp_sizes: Array[int] = []
	var queue := PackedInt32Array()
	for i: int in n_tot:
		if raw_w[i] <= 0.5 or comp_id[i] >= 0:
			continue
		var cid := comp_sizes.size()
		queue.clear()
		queue.append(i)
		comp_id[i] = cid
		var q_head := 0
		while q_head < queue.size():
			var cur: int = queue[q_head]
			q_head += 1
			var cx: int = cur % nx
			var cz: int = int(cur / nx)
			for dz: int in range(-1, 2):
				var nz2: int = cz + dz
				if nz2 < 0 or nz2 >= nz:
					continue
				for dx: int in range(-1, 2):
					if dx == 0 and dz == 0:
						continue
					var nx2: int = cx + dx
					if nx2 < 0 or nx2 >= nx:
						continue
					var nb: int = nz2 * nx + nx2
					if raw_w[nb] > 0.5 and comp_id[nb] < 0:
						comp_id[nb] = cid
						queue.append(nb)
		comp_sizes.append(queue.size())

	# --- 2. 2-pass chamfer distance (in pixels) + nearest water source propagation ---
	var d_out := PackedFloat32Array(); d_out.resize(n_tot)
	var d_in := PackedFloat32Array(); d_in.resize(n_tot)
	var near_src := PackedInt32Array(); near_src.resize(n_tot)
	var BIG := 1.0e6
	for i: int in n_tot:
		if raw_w[i] > 0.5:
			d_out[i] = 0.0
			d_in[i] = BIG
			near_src[i] = i
		else:
			d_out[i] = BIG
			d_in[i] = 0.0
			near_src[i] = -1

	var fwd_offs: Array[Vector3i] = [
		Vector3i(-1, 0, 1000), Vector3i(0, -1, 1000),
		Vector3i(-1, -1, 1414), Vector3i(1, -1, 1414),
		Vector3i(-2, -1, 2236), Vector3i(-1, -2, 2236),
		Vector3i(1, -2, 2236), Vector3i(2, -1, 2236),
	]
	var bwd_offs: Array[Vector3i] = [
		Vector3i(1, 0, 1000), Vector3i(0, 1, 1000),
		Vector3i(1, 1, 1414), Vector3i(-1, 1, 1414),
		Vector3i(2, 1, 2236), Vector3i(1, 2, 2236),
		Vector3i(-1, 2, 2236), Vector3i(-2, 1, 2236),
	]
	for z: int in nz:
		for x: int in nx:
			var i: int = z * nx + x
			for off_n: Vector3i in fwd_offs:
				var xx: int = x + off_n.x
				var zz: int = z + off_n.y
				if xx < 0 or xx >= nx or zz < 0 or zz >= nz:
					continue
				var j: int = zz * nx + xx
				var w_s := float(off_n.z) * 0.001
				if d_out[j] + w_s < d_out[i]:
					d_out[i] = d_out[j] + w_s
					near_src[i] = near_src[j]
				if d_in[j] + w_s < d_in[i]:
					d_in[i] = d_in[j] + w_s

	for z_r: int in nz:
		var z: int = nz - 1 - z_r
		for x_r: int in nx:
			var x: int = nx - 1 - x_r
			var i: int = z * nx + x
			for off_n: Vector3i in bwd_offs:
				var xx: int = x + off_n.x
				var zz: int = z + off_n.y
				if xx < 0 or xx >= nx or zz < 0 or zz >= nz:
					continue
				var j: int = zz * nx + xx
				var w_s := float(off_n.z) * 0.001
				if d_out[j] + w_s < d_out[i]:
					d_out[i] = d_out[j] + w_s
					near_src[i] = near_src[j]
				if d_in[j] + w_s < d_in[i]:
					d_in[i] = d_in[j] + w_s

	f_raw_m.resize(n_tot)
	wlev_grid.resize(n_tot)
	tarn_mask.resize(n_tot)
	var land_carry := PackedFloat32Array()
	land_carry.resize(n_tot)
	var near_land := PackedInt32Array()
	near_land.resize(n_tot)

	for i: int in n_tot:
		# f_raw_m < 0 in water, > 0 on land (matches core/coast KCOAST convention!)
		var d_px := -(d_in[i] - 0.5) if raw_w[i] > 0.5 else (d_out[i] - 0.5)
		f_raw_m[i] = d_px * step_m
		var src: int = near_src[i]
		var wlv := wlevels_in[src] if src >= 0 else heights[i]
		wlev_grid[i] = wlv
		var is_small := false
		if src >= 0:
			var cid: int = comp_id[src]
			if cid >= 0 and cid < comp_sizes.size() and comp_sizes[cid] <= 10:
				is_small = true
		tarn_mask[i] = 1.0 if is_small else 0.0
		# Bare inland ground (> 1.2 px inland) for carrying land heights smoothly across warped shores
		if raw_w[i] <= 0.5 and heights[i] > wlv + 1.5:
			land_carry[i] = heights[i]
			near_land[i] = i
		else:
			land_carry[i] = wlv + 6.0
			near_land[i] = -1

	# Propagate nearest dry inland ground height across water cells (for KCOAST.shape carried land)
	var d_land := PackedFloat32Array(); d_land.resize(n_tot)
	for i: int in n_tot:
		d_land[i] = 0.0 if near_land[i] >= 0 else BIG
	for z: int in nz:
		for x: int in nx:
			var i: int = z * nx + x
			for off_n: Vector3i in fwd_offs:
				var xx: int = x + off_n.x
				var zz: int = z + off_n.y
				if xx < 0 or xx >= nx or zz < 0 or zz >= nz:
					continue
				var j: int = zz * nx + xx
				var ws := float(off_n.z) * 0.001
				if d_land[j] + ws < d_land[i]:
					d_land[i] = d_land[j] + ws
					near_land[i] = near_land[j]
	for z_r: int in nz:
		var z: int = nz - 1 - z_r
		for x_r: int in nx:
			var x: int = nx - 1 - x_r
			var i: int = z * nx + x
			for off_n: Vector3i in bwd_offs:
				var xx: int = x + off_n.x
				var zz: int = z + off_n.y
				if xx < 0 or xx >= nx or zz < 0 or zz >= nz:
					continue
				var j: int = zz * nx + xx
				var ws := float(off_n.z) * 0.001
				if d_land[j] + ws < d_land[i]:
					d_land[i] = d_land[j] + ws
					near_land[i] = near_land[j]
	for i: int in n_tot:
		if near_land[i] >= 0:
			land_carry[i] = heights[near_land[i]]

	# Smooth propagated water levels slightly (within same elevation band) so river arms grade seamlessly into lakes
	var wlev_sm := _blur_clamped_level(wlev_grid, nx, nz)
	wlev_grid = wlev_sm
	var land_sm := _blur_separable(land_carry, nx, nz, [0.15, 0.25, 0.20, 0.25, 0.15], 1)

	# --- 3. Smooth `f_raw_m`: wide arcs on large lakes, full-length curved channels on narrow 1..2 px arms, crisp basins on tarns ---
	var k_wide: Array[float] = [0.045, 0.125, 0.215, 0.230, 0.215, 0.125, 0.045]
	var f_big_in := PackedFloat32Array(); f_big_in.resize(n_tot)
	var f_arm_in := PackedFloat32Array(); f_arm_in.resize(n_tot)
	var arm_mask := PackedFloat32Array(); arm_mask.resize(n_tot)
	for z: int in nz:
		for x: int in nx:
			var i: int = z * nx + x
			f_big_in[i] = clampf(f_raw_m[i], -6000.0, 6000.0)
			f_arm_in[i] = -3480.0 if raw_w[i] > 0.5 else clampf(f_raw_m[i], -2600.0, 2200.0)
			if d_out[i] <= 3.2 and tarn_mask[i] < 0.5:
				var max_din := 0.0
				var any_wet := false
				for dz: int in range(-2, 3):
					var zz: int = clampi(z + dz, 0, nz - 1)
					var row_z: int = zz * nx
					for dx: int in range(-2, 3):
						var nb: int = row_z + clampi(x + dx, 0, nx - 1)
						if raw_w[nb] > 0.5:
							any_wet = true
							if d_in[nb] > max_din:
								max_din = d_in[nb]
				if any_wet and max_din <= 2.15:
					arm_mask[i] = 1.0 - smoothstep(1.45, 2.15, max_din)
				else:
					arm_mask[i] = 0.0
			else:
				arm_mask[i] = 0.0

	var f_big := _blur_separable(f_big_in, nx, nz, k_wide, 2)
	var f_arm := _blur_separable(f_arm_in, nx, nz, [0.0625, 0.25, 0.375, 0.25, 0.0625], 1)
	var arm_blur := _blur_separable(arm_mask, nx, nz, [0.20, 0.60, 0.20], 1)

	var f_tarn_in := PackedFloat32Array(); f_tarn_in.resize(n_tot)
	for i: int in n_tot:
		# Bias small tarns slightly negative at their core so 1-px alpine cirque tarns stay open (~1.7 km across)
		f_tarn_in[i] = f_raw_m[i] - (320.0 if (tarn_mask[i] > 0.5 and raw_w[i] > 0.5) else 0.0)
	var f_small := _blur_separable(f_tarn_in, nx, nz, [0.22, 0.56, 0.22], 1)
	var tarn_blur := _blur_separable(tarn_mask, nx, nz, [0.25, 0.50, 0.25], 1)

	var f_smooth := PackedFloat32Array(); f_smooth.resize(n_tot)
	for i: int in n_tot:
		var base_f := f_raw_m[i] if absf(f_raw_m[i]) > 6400.0 else lerpf(f_big[i], f_arm[i], clampf(arm_blur[i], 0.0, 1.0))
		if absf(f_raw_m[i]) > 5000.0 and absf(f_raw_m[i]) <= 6400.0:
			base_f = lerpf(base_f, f_raw_m[i], smoothstep(5000.0, 6400.0, absf(f_raw_m[i])))
		f_smooth[i] = lerpf(base_f, f_small[i], clampf(tarn_blur[i], 0.0, 1.0))

	# Collect dry-ground settlement pins so domain warp never floods Mantis, Solta, Jabal, or Ranger HQ
	var site_guards: Array[Vector3] = []
	var off: Array = meta.get("origin_offset_m", [0.0, 0.0])
	var ox := float(off[0])
	var oz := float(off[1])
	for s_any in meta.get("sites", []):
		if s_any is Dictionary:
			var sd: Dictionary = s_any
			var sx := float(sd.get("x", 0.0)) - ox
			var sz := float(sd.get("z", 0.0)) - oz
			var six := clampi(int(roundf(sx / step_m)), 0, nx - 1)
			var siz := clampi(int(roundf(sz / step_m)), 0, nz - 1)
			if raw_w[siz * nx + six] < 0.5:
				site_guards.append(Vector3(sx, sz, 2600.0))

	# --- 4. Build 2x (`1000 m`) coast grid with 4-octave KRand domain warp & shore classification ---
	cnx = (nx - 1) * 2 + 1
	cnz = (nz - 1) * 2 + 1
	c_step_m = step_m * 0.5
	var cn_tot := cnx * cnz
	c0_grid.resize(cn_tot)
	cwlev_grid.resize(cn_tot)
	crock_grid.resize(cn_tot)
	cmarsh_grid.resize(cn_tot)
	clanh_grid.resize(cn_tot)

	var coast_bytes := PackedByteArray()
	coast_bytes.resize(cn_tot * 8)   # FORMAT_RGBAH = 4 * 2 bytes

	for cz: int in cnz:
		var wz := float(cz) * c_step_m
		var gz := clampf(wz / step_m, 0.0, float(nz - 1))
		var iz0 := clampi(int(gz), 0, nz - 1)
		for cx: int in cnx:
			var wx := float(cx) * c_step_m
			var gx := clampf(wx / step_m, 0.0, float(nx - 1))
			var ix0 := clampi(int(gx), 0, nx - 1)
			var base_i := iz0 * nx + ix0
			var c_idx := cz * cnx + cx

			var f_near := f_raw_m[base_i]
			var wlv := _bilerp_grid(wlev_grid, gx, gz)
			var lnh := _bilerp_grid(land_sm, gx, gz)
			cwlev_grid[c_idx] = wlv
			clanh_grid[c_idx] = maxf(lnh, wlv + 2.5)

			if absf(f_near) > 15500.0:
				var f_far := clampf(f_smooth[base_i], -18000.0, 18000.0)
				c0_grid[c_idx] = f_far
				crock_grid[c_idx] = 0.0
				cmarsh_grid[c_idx] = 0.0
				var b8_far := c_idx * 8
				coast_bytes.encode_half(b8_far, f_far)
				coast_bytes.encode_half(b8_far + 2, wlv)
				coast_bytes.encode_half(b8_far + 4, 0.0)
				coast_bytes.encode_half(b8_far + 6, 0.0)
				continue

			# Evaluate inland slope, rain, temp & geology for KCOAST shore classification
			var h_r := _bilerp_grid(heights, minf(gx + 1.0, float(nx - 1)), gz)
			var h_l := _bilerp_grid(heights, maxf(gx - 1.0, 0.0), gz)
			var h_u := _bilerp_grid(heights, gx, minf(gz + 1.0, float(nz - 1)))
			var h_d := _bilerp_grid(heights, gx, maxf(gz - 1.0, 0.0))
			var slope := sqrt(((h_r - h_l) / (2.0 * step_m)) * ((h_r - h_l) / (2.0 * step_m))
				+ ((h_u - h_d) / (2.0 * step_m)) * ((h_u - h_d) / (2.0 * step_m)))
			var r_mm := _bilerp_grid(rain_mm, gx, gz)
			var g_id := int(geol_idx[base_i]) if base_i < geol_idx.size() else 0
			var is_hard := (g_id == 4 or g_id == 6 or g_id == 7)  # karst, breccia, tor
			var tarn_k := clampf(_bilerp_grid(tarn_blur, gx, gz), 0.0, 1.0)

			var cliff_w := smoothstep(0.075, 0.18, slope)
			var rock_w := clampf(maxf(cliff_w, smoothstep(0.038, 0.095, slope) * 0.65 + (0.38 if is_hard else 0.0)), 0.0, 1.0)
			var flat_w := 1.0 - smoothstep(0.012, 0.045, slope)
			var marsh_w := flat_w * (1.0 - tarn_k) * (1.0 if (wlv < -350.0 or r_mm >= 720.0) else 0.45)

			# 4-octave KRand/km_q2 domain warp (sweeping bays & spits on flat basins; sinuous meanders on narrow arms; coves on scarps)
			var arm_k := clampf(_bilerp_grid(arm_blur, gx, gz), 0.0, 1.0)
			var warp_scale := lerpf(1.0, 0.42, cliff_w) * lerpf(1.0, 0.18, tarn_k) * (1.0 + 0.28 * marsh_w)
			var macro_warp := warp_scale * lerpf(1.0, 0.28, arm_k)
			var meso_warp := warp_scale * lerpf(1.0, 0.68, arm_k)
			var wx1 := (_km_q2(wx, wz, 0.80, -0.60, 0.60, 0.80, 14800.0, 11.3) - 0.5) * 2.0
			var wz1 := (_km_q2(wx, wz, 0.5547002, 0.8320503, -0.8320503, 0.5547002, 14800.0, 17.9) - 0.5) * 2.0
			var wx2 := (_km_q2(wx, wz, -0.28, 0.96, -0.96, -0.28, 5600.0, 23.7) - 0.5) * 2.0
			var wz2 := (_km_q2(wx, wz, 0.80, -0.60, 0.60, 0.80, 5600.0, 29.1) - 0.5) * 2.0
			var wx3 := (_km_q2(wx, wz, 0.5547002, 0.8320503, -0.8320503, 0.5547002, 2150.0, 37.3) - 0.5) * 2.0
			var wz3 := (_km_q2(wx, wz, -0.28, 0.96, -0.96, -0.28, 2150.0, 41.9) - 0.5) * 2.0
			var wx4 := (_km_q2(wx, wz, 0.80, -0.60, 0.60, 0.80, 820.0, 53.1) - 0.5) * 2.0

			var dx_w := (wx1 * 1550.0 + wx2 * 780.0) * macro_warp + wx3 * 380.0 * meso_warp
			var dz_w := (wz1 * 1550.0 + wz2 * 780.0) * macro_warp + wz3 * 380.0 * meso_warp
			var c_val := _bspline_grid(f_smooth, (wx + dx_w) / step_m, (wz + dz_w) / step_m)
			c_val += wx4 * 145.0 * meso_warp

			# Guard settlement sites so warped bays never submerge coastal towns
			for sg: Vector3 in site_guards:
				var sd2 := (wx - sg.x) * (wx - sg.x) + (wz - sg.y) * (wz - sg.y)
				if sd2 < sg.z * sg.z:
					var guard_t := 1.0 - sqrt(sd2) / sg.z
					c_val = maxf(c_val, lerpf(c_val, 320.0, smoothstep(0.0, 0.65, guard_t)))

			c_val = clampf(c_val, -18000.0, 18000.0)
			c0_grid[c_idx] = c_val
			crock_grid[c_idx] = rock_w
			cmarsh_grid[c_idx] = marsh_w

			var b8 := c_idx * 8
			coast_bytes.encode_half(b8, c_val)
			coast_bytes.encode_half(b8 + 2, wlv)
			coast_bytes.encode_half(b8 + 4, rock_w)
			coast_bytes.encode_half(b8 + 6, marsh_w)

	var coast_im := Image.create_from_data(cnx, cnz, false, Image.FORMAT_RGBAH, coast_bytes)
	cb_coast_tex = ImageTexture.create_from_image(coast_im)

	# --- 5. Pack float32 `cb_height_tex` (`FORMAT_RF`), smooth half-float `cb_climate_tex` & `cb_biome_tex` ---
	var h_im := Image.create_from_data(nx, nz, false, Image.FORMAT_RF, heights.to_byte_array())
	cb_height_tex = ImageTexture.create_from_image(h_im)

	var rain_sm := _blur_separable(rain_mm, nx, nz, [0.20, 0.60, 0.20], 1)
	var temp_sm := _blur_separable(temp_c, nx, nz, [0.20, 0.60, 0.20], 1)
	var clim_bytes := PackedByteArray()
	clim_bytes.resize(n_tot * 8)
	for z: int in nz:
		for x: int in nx:
			var idx: int = z * nx + x
			var c_here := c0_grid[(z * 2) * cnx + (x * 2)]
			# wmask_smooth: 0.50 at exact warped shoreline, >0.5 in water, <0.5 on land (compatible with shimmer_fx.gd!)
			var wm := clampf(0.5 - c_here / 9000.0, 0.0, 1.0)
			var wdep := clampf((wlev_grid[idx] - heights[idx]) / 250.0, 0.0, 1.0) if c_here < 600.0 else 0.0
			var b8 := idx * 8
			clim_bytes.encode_half(b8, clampf(rain_sm[idx] / 2000.0, 0.0, 2.5))
			clim_bytes.encode_half(b8 + 2, clampf((temp_sm[idx] + 40.0) / 90.0, 0.0, 1.5))
			clim_bytes.encode_half(b8 + 4, wm)
			clim_bytes.encode_half(b8 + 6, wdep)
	var clim_im := Image.create_from_data(nx, nz, false, Image.FORMAT_RGBAH, clim_bytes)
	cb_climate_tex = ImageTexture.create_from_image(clim_im)

	_build_biome_maps(heights, meta)

	# The Twins' mountain relief (the owner, 2026-12-14: "rugged, mountainous ... currently reads as too flat")
	if not OS.get_cmdline_user_args().has("--relief=0"):
		relief = ReliefScript.new()
		relief.call("build", raw_heights, f_raw_m, bio_twins, nx, nz, step_m, meta)
		print("  relief: the Twins at 500 m, %s" % str(relief.get("stats")))


func _build_biome_maps(heights: PackedFloat32Array, meta: Dictionary) -> void:
	var n_tot := nx * nz
	var raw_twins := PackedFloat32Array(); raw_twins.resize(n_tot)
	var raw_gills := PackedFloat32Array(); raw_gills.resize(n_tot)
	var raw_sgate := PackedFloat32Array(); raw_sgate.resize(n_tot)
	var raw_srange := PackedFloat32Array(); raw_srange.resize(n_tot)

	var bpx: Array = meta.get("box_px", [913, 1042, 1555, 1571])
	var bx0 := float(bpx[0])
	var by0 := float(bpx[1])

	# White Gills (`biomes/gills/PLAN.md` §5): the Catch-facing NE flank of the Twin Stratovolcanoes around White Gills
	# Hermitage (`px 1015,1430`, +3,746 m) across `[998..1084, 1418..1508]` at `elev >= 2,950 m`!
	for z: int in nz:
		var py := by0 + float(z)
		for x: int in nx:
			var px := bx0 + float(x)
			var i: int = z * nx + x
			var pid: int = int(poly_raw[i]) if i < poly_raw.size() else 0
			var h := heights[i]
			if pid == 6:
				raw_twins[i] = 1.0
			elif pid == 5:
				raw_sgate[i] = 1.0
			elif pid == 4:
				raw_srange[i] = 1.0
			elif pid == 3:
				raw_srange[i] = 0.45   # SE Outer Wall shares high rim alpine cold-shatter family (0.45 vs 1.0 for Stalker Range)

			# White Gills envelope: centered on Hermitage (1015, 1430) & upper NE volcano flank toward Bitta/Lasso saddle
			var dg_herm := Vector2((px - 1018.0) / 22.0, (py - 1434.0) / 18.0).length()
			var dg_flank := Vector2((px - 1036.0) / 36.0, (py - 1456.0) / 32.0).length()
			var g_env := maxf(1.0 - smoothstep(0.55, 1.05, dg_herm), (1.0 - smoothstep(0.60, 1.05, dg_flank)) * 0.85)
			if g_env > 0.01 and h >= 2850.0:
				# Strongest on the Catch side & Hermitage bench (3,100..6,800 m)
				raw_gills[i] = g_env * smoothstep(2850.0, 3350.0, h)

	var k5: Array[float] = [0.12, 0.24, 0.28, 0.24, 0.12]
	bio_twins = _blur_separable(raw_twins, nx, nz, k5, 2)
	bio_gills = _blur_separable(raw_gills, nx, nz, k5, 2)
	bio_sgate = _blur_separable(raw_sgate, nx, nz, k5, 2)
	bio_srange = _blur_separable(raw_srange, nx, nz, k5, 2)

	var bio_bytes := PackedByteArray()
	bio_bytes.resize(n_tot * 8)
	for i: int in n_tot:
		var b8 := i * 8
		bio_bytes.encode_half(b8, clampf(bio_twins[i], 0.0, 1.0))
		bio_bytes.encode_half(b8 + 2, clampf(bio_gills[i], 0.0, 1.0))
		bio_bytes.encode_half(b8 + 4, clampf(bio_sgate[i], 0.0, 1.0))
		bio_bytes.encode_half(b8 + 6, clampf(bio_srange[i], 0.0, 1.0))
	var bio_im := Image.create_from_data(nx, nz, false, Image.FORMAT_RGBAH, bio_bytes)
	cb_biome_tex = ImageTexture.create_from_image(bio_im)


func biome_weights_at(wx: float, wz: float) -> Vector4:
	if nx < 2 or bio_twins.is_empty():
		return Vector4.ZERO
	var gx := clampf(wx / step_m, 0.0, float(nx - 1))
	var gz := clampf(wz / step_m, 0.0, float(nz - 1))
	return Vector4(
		_bilerp_grid(bio_twins, gx, gz),
		_bilerp_grid(bio_gills, gx, gz),
		_bilerp_grid(bio_sgate, gx, gz),
		_bilerp_grid(bio_srange, gx, gz)
	)


func polygon_id_at(wx: float, wz: float) -> int:
	if nx < 1 or poly_raw.is_empty():
		return 0
	var ix := clampi(int(roundf(wx / step_m)), 0, nx - 1)
	var iz := clampi(int(roundf(wz / step_m)), 0, nz - 1)
	return int(poly_raw[iz * nx + ix])


# Evaluates exact warped signed coast distance `c` (in metres: < 0 in water, > 0 on land)
func coast_c_at(wx: float, wz: float) -> float:
	if cnx < 2:
		return 18000.0
	var gx := clampf(wx / c_step_m, 0.0, float(cnx - 1))
	var gz := clampf(wz / c_step_m, 0.0, float(cnz - 1))
	var c0 := _bspline_cgrid(c0_grid, gx, gz)
	if absf(c0) > 2500.0:
		return c0
	var rw := _bilerp_cgrid(crock_grid, gx, gz)
	var mw := _bilerp_cgrid(cmarsh_grid, gx, gz)
	return c0 + fine_coast_m(wx, wz, rw, mw)


func water_level_at(wx: float, wz: float) -> float:
	if cnx < 2:
		return 0.0
	return _bilerp_cgrid(cwlev_grid, clampf(wx / c_step_m, 0.0, float(cnx - 1)), clampf(wz / c_step_m, 0.0, float(cnz - 1)))


# `KCOAST.shape()` twin: shapes coastal beaches, salt-playa shelves, coves & cliffs and enforces the strict sign law
# (`c > 0 => h > wlevel`, `c < 0 => h < wlevel`) while blending 100% smoothly back to raw terrain inland (`|f_raw| > 5.2 km`).
func shaped_height_at(wx: float, wz: float) -> float:
	var h_raw := _tri_height_raw(wx, wz)
	if relief != null:
		h_raw += float(relief.call("at", wx, wz))
	if cnx < 2:
		return h_raw
	var gx0 := clampf(wx / step_m, 0.0, float(nx - 1))
	var gz0 := clampf(wz / step_m, 0.0, float(nz - 1))
	var f_near := f_raw_m[clampi(int(gz0), 0, nz - 1) * nx + clampi(int(gx0), 0, nx - 1)]
	if absf(f_near) > 5800.0:
		return h_raw

	var cgx := clampf(wx / c_step_m, 0.0, float(cnx - 1))
	var cgz := clampf(wz / c_step_m, 0.0, float(cnz - 1))
	var c := _bspline_cgrid(c0_grid, cgx, cgz)
	var rw := _bilerp_cgrid(crock_grid, cgx, cgz)
	var mw := _bilerp_cgrid(cmarsh_grid, cgx, cgz)
	if absf(c) <= 2500.0:
		c += fine_coast_m(wx, wz, rw, mw)
	if absf(c) > 4600.0:
		return h_raw

	var lv := _bilerp_cgrid(cwlev_grid, cgx, cgz)
	var h_land := _bilerp_cgrid(clanh_grid, cgx, cgz)

	# Shore profile slope by class (`marsh/playa` gentle 1:95, `sand` 1:28, `rock/cliff` 1:3.5)
	var beach_slope := lerpf(lerpf(0.034, 0.011, mw), 0.26, rw)
	var shoal_slope := lerpf(lerpf(0.026, 0.014, mw), 0.16, rw)

	var h_prof := h_raw
	if c >= 0.0:
		# Landward of shoreline: preserve existing elevated dry ground (`h_raw >= lv + 1.5`, e.g. Mantis bluff)
		# outside the immediate 0..160 m foreshore, while raising warped spits (`h_raw < lv + 1.5`) cleanly above water!
		var rise := 0.38 + c * beach_slope
		if h_raw < lv + 1.5:
			var spit_t := smoothstep(80.0, lerpf(1100.0, 550.0, rw), c)
			h_prof = lerpf(lv + rise, maxf(h_land, lv + rise), spit_t)
		else:
			var shore_t := smoothstep(0.0, 160.0, c)
			h_prof = lerpf(lv + rise, h_raw, shore_t)
		h_prof = maxf(h_prof, lv + minf(0.38 + c * 0.018, 4.5))
	else:
		# Waterward of shoreline: shelving shoal grading smoothly into true deep basin bed
		var d_shore := -c
		var drop := 0.45 + d_shore * shoal_slope
		var deep_t := smoothstep(90.0, 1500.0, d_shore)
		var raw_bed := minf(h_raw, lv - 1.2)
		h_prof = lerpf(lv - drop, minf(raw_bed, lv - drop * 0.55), deep_t)
		h_prof = minf(h_prof, lv - minf(0.42 + d_shore * 0.020, 6.0))

	# Outer feather to zero modification before the 6,200 m subdivision boundary -> zero seam at 2 km interior cells!
	var edge_w := 1.0 - smoothstep(3200.0, 4500.0, absf(c))
	return lerpf(h_raw, h_prof, edge_w)


# Builds a single crack-free ArrayMesh with `250 m` (`8x8`) quads on all coastal cells and `2000 m` quads inland
func build_coastal_terrain_mesh(step: int, tint_fn: Callable, slope_fn: Callable) -> ArrayMesh:
	var gnx := int((nx - 1) / step) + 1
	var gnz := int((nz - 1) / step) + 1
	var cell_m := float(step) * step_m
	var cw := gnx - 1
	var ch := gnz - 1

	# Mark cells near water for 8x8 coastal subdivision (only when step == 1; coarse `--step` keeps fast grid)
	var is_sub := PackedByteArray()
	is_sub.resize(cw * ch)
	is_sub.fill(0)
	if step == 1:
		for cz: int in ch:
			for cx: int in cw:
				var i00 := cz * nx + cx
				var fmin := minf(
					minf(absf(f_raw_m[i00]), absf(f_raw_m[i00 + 1])),
					minf(absf(f_raw_m[i00 + nx]), absf(f_raw_m[i00 + nx + 1]))
				)
				if fmin < SUB_BAND_M or (relief != null and bool(relief.call("cell_has_relief", cx, cz))):
					is_sub[cz * cw + cx] = 1

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var indices := PackedInt32Array()

	var fine_stride := cw * SUB + 1
	var v_map := {}   # int fine_key -> vertex index in `verts`
	var inv_u := 1.0 / maxf(1.0, float(cw * SUB))
	var inv_v := 1.0 / maxf(1.0, float(ch * SUB))

	# Pre-populate coarse grid vertices first (fast direct path on inland vertices > 5.8 km from water)
	var coarse_vid := PackedInt32Array()
	coarse_vid.resize(gnx * gnz)
	for gz: int in gnz:
		var fz := gz * SUB
		var wz := float(gz) * cell_m
		var rz := mini(gz * step, nz - 1)
		var zm := maxi(rz - 1, 0)
		var zp := mini(rz + 1, nz - 1)
		var dz_m := maxf(float(zp - zm) * step_m, step_m)
		for gx: int in gnx:
			var fx := gx * SUB
			var wx := float(gx) * cell_m
			var rx := mini(gx * step, nx - 1)
			var r_idx := rz * nx + rx
			var vid := verts.size()
			if step == 1 and absf(f_raw_m[r_idx]) > 5800.0 and not (relief != null and bool(relief.call("vertex_has_relief", gx, gz))):
				var h_in := raw_heights[r_idx]
				var xm := maxi(rx - 1, 0)
				var xp := mini(rx + 1, nx - 1)
				var dx_m := maxf(float(xp - xm) * step_m, step_m)
				var ghx := (raw_heights[rz * nx + xp] - raw_heights[rz * nx + xm]) / dx_m
				var ghz := (raw_heights[zp * nx + rx] - raw_heights[zm * nx + rx]) / dz_m
				var sl_in := clampf(sqrt(ghx * ghx + ghz * ghz), 0.0, 1.0)
				verts.append(Vector3(wx, h_in, wz))
				norms.append(Vector3(-ghx, 1.0, -ghz).normalized())
				uvs.append(Vector2(float(fx) * inv_u, float(fz) * inv_v))
				cols.append(_fast_tint(h_in).darkened(clampf(sl_in * 1.4, 0.0, 0.48)))
			else:
				var h := shaped_height_at(wx, wz)
				verts.append(Vector3(wx, h, wz))
				norms.append(_normal_at_shaped(wx, wz, step_m * 0.5))
				uvs.append(Vector2(float(fx) * inv_u, float(fz) * inv_v))
				var sl: float = float(slope_fn.call(wx, wz))
				var tc: Color = tint_fn.call(h)
				cols.append(tc.darkened(clampf(sl * 1.4, 0.0, 0.48)))
			coarse_vid[gz * gnx + gx] = vid
			v_map[fz * fine_stride + fx] = vid

	var sub_step_m := cell_m / float(SUB)
	for cz: int in ch:
		for cx: int in cw:
			var ci := cz * cw + cx
			if is_sub[ci] == 1:
				# Emit 9x9 fine vertices for this coastal 2 km cell
				var local_v := PackedInt32Array()
				local_v.resize((SUB + 1) * (SUB + 1))
				for sz: int in (SUB + 1):
					var fz := cz * SUB + sz
					var wz := float(fz) * sub_step_m
					for sx: int in (SUB + 1):
						var fx := cx * SUB + sx
						var fkey := fz * fine_stride + fx
						var vid: int = -1
						if v_map.has(fkey):
							vid = int(v_map[fkey])
						else:
							var wx := float(fx) * sub_step_m
							var h := shaped_height_at(wx, wz)
							vid = verts.size()
							verts.append(Vector3(wx, h, wz))
							var nrm2 := _normal_at_shaped(wx, wz, sub_step_m)
							norms.append(nrm2)
							uvs.append(Vector2(float(fx) * inv_u, float(fz) * inv_v))
							var sl2 := clampf(sqrt(maxf(1.0 / maxf(nrm2.y * nrm2.y, 1e-4) - 1.0, 0.0)), 0.0, 1.0)
							var tc2: Color = tint_fn.call(h)
							cols.append(tc2.darkened(clampf(sl2 * 1.4, 0.0, 0.48)))
							v_map[fkey] = vid
						local_v[sz * (SUB + 1) + sx] = vid
				for sz: int in SUB:
					for sx: int in SUB:
						var a := local_v[sz * (SUB + 1) + sx]
						var b := local_v[sz * (SUB + 1) + sx + 1]
						var c := local_v[(sz + 1) * (SUB + 1) + sx]
						var d := local_v[(sz + 1) * (SUB + 1) + sx + 1]
						indices.append(a); indices.append(b); indices.append(c)
						indices.append(b); indices.append(d); indices.append(c)

	# Second pass: emit interior 2 km cells, using watertight center-fan stitching whenever a neighbor is `is_sub`!
	for cz: int in ch:
		for cx: int in cw:
			var ci := cz * cw + cx
			if is_sub[ci] == 1:
				continue
			var n_top := (cz > 0 and is_sub[(cz - 1) * cw + cx] == 1)
			var n_bot := (cz < ch - 1 and is_sub[(cz + 1) * cw + cx] == 1)
			var n_lft := (cx > 0 and is_sub[cz * cw + cx - 1] == 1)
			var n_rgt := (cx < cw - 1 and is_sub[cz * cw + cx + 1] == 1)

			var v00 := coarse_vid[cz * gnx + cx]
			var v10 := coarse_vid[cz * gnx + cx + 1]
			var v01 := coarse_vid[(cz + 1) * gnx + cx]
			var v11 := coarse_vid[(cz + 1) * gnx + cx + 1]

			if not (n_top or n_bot or n_lft or n_rgt):
				indices.append(v00); indices.append(v10); indices.append(v01)
				indices.append(v10); indices.append(v11); indices.append(v01)
				continue

			# Border cell: create center vertex and fan cleanly to all 4 edges (zero T-junctions!)
			var wx_c := (float(cx) + 0.5) * cell_m
			var wz_c := (float(cz) + 0.5) * cell_m
			var h_c := shaped_height_at(wx_c, wz_c)
			var vc := verts.size()
			verts.append(Vector3(wx_c, h_c, wz_c))
			norms.append(_normal_at_shaped(wx_c, wz_c, step_m * 0.5))
			uvs.append(Vector2((float(cx * SUB) + float(SUB) * 0.5) * inv_u, (float(cz * SUB) + float(SUB) * 0.5) * inv_v))
			var sl_c := _slope_shaped(wx_c, wz_c, step_m * 0.5)
			cols.append(_fast_tint(h_c).darkened(clampf(sl_c * 1.4, 0.0, 0.48)))

			# North edge (-Z: v00 -> v10)
			if n_top:
				for k: int in SUB:
					var ea: int = int(v_map[(cz * SUB) * fine_stride + (cx * SUB + k)])
					var eb: int = int(v_map[(cz * SUB) * fine_stride + (cx * SUB + k + 1)])
					indices.append(vc); indices.append(ea); indices.append(eb)
			else:
				indices.append(vc); indices.append(v00); indices.append(v10)

			# East edge (+X: v10 -> v11)
			if n_rgt:
				for k: int in SUB:
					var ea2: int = int(v_map[(cz * SUB + k) * fine_stride + ((cx + 1) * SUB)])
					var eb2: int = int(v_map[(cz * SUB + k + 1) * fine_stride + ((cx + 1) * SUB)])
					indices.append(vc); indices.append(ea2); indices.append(eb2)
			else:
				indices.append(vc); indices.append(v10); indices.append(v11)

			# South edge (+Z: v11 -> v01)
			if n_bot:
				for k: int in SUB:
					var ea3: int = int(v_map[((cz + 1) * SUB) * fine_stride + ((cx + 1) * SUB - k)])
					var eb3: int = int(v_map[((cz + 1) * SUB) * fine_stride + ((cx + 1) * SUB - k - 1)])
					indices.append(vc); indices.append(ea3); indices.append(eb3)
			else:
				indices.append(vc); indices.append(v11); indices.append(v01)

			# West edge (-X: v01 -> v00)
			if n_lft:
				for k: int in SUB:
					var ea4: int = int(v_map[((cz + 1) * SUB - k) * fine_stride + (cx * SUB)])
					var eb4: int = int(v_map[((cz + 1) * SUB - k - 1) * fine_stride + (cx * SUB)])
					indices.append(vc); indices.append(ea4); indices.append(eb4)
			else:
				indices.append(vc); indices.append(v01); indices.append(v00)

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


# Builds a shared-vertex `250 m` contoured water surface mesh covering all wet & warped-bay cells
func build_water_mesh() -> Dictionary:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()

	var cw := nx - 1
	var ch := nz - 1
	var fine_stride := cw * SUB + 1
	var v_map := {}
	var sub_m := step_m / float(SUB)
	var wet_cells := 0
	var quad_cnt := 0

	for cz: int in ch:
		for cx: int in cw:
			var i00 := cz * nx + cx
			var fmin := minf(
				minf(f_raw_m[i00], f_raw_m[i00 + 1]),
				minf(f_raw_m[i00 + nx], f_raw_m[i00 + nx + 1])
			)
			if fmin > 4200.0:
				continue
			wet_cells += 1
			for sz: int in SUB:
				var fz0 := cz * SUB + sz
				var wz0 := float(fz0) * sub_m
				var wz1 := wz0 + sub_m
				for sx: int in SUB:
					var fx0 := cx * SUB + sx
					var wx0 := float(fx0) * sub_m
					var wx1 := wx0 + sub_m
					# Fast bilinear pre-reject well inland before exact B-spline coast evaluation
					var c_est := _bilerp_cgrid(c0_grid, (wx0 + wx1) * 0.5 / c_step_m, (wz0 + wz1) * 0.5 / c_step_m)
					if c_est > 680.0:
						continue
					var c_a := coast_c_at(wx0, wz0)
					var c_b := coast_c_at(wx1, wz0)
					var c_c := coast_c_at(wx1, wz1)
					var c_d := coast_c_at(wx0, wz1)
					if minf(minf(c_a, c_b), minf(c_c, c_d)) > 160.0:
						continue
					var corners: Array[Vector3i] = [
						Vector3i(fx0, fz0, 0),
						Vector3i(fx0 + 1, fz0, 1),
						Vector3i(fx0 + 1, fz0 + 1, 2),
						Vector3i(fx0, fz0 + 1, 3),
					]
					var cs: Array[float] = [c_a, c_b, c_c, c_d]
					var qv := PackedInt32Array()
					qv.resize(4)
					for k: int in 4:
						var cpt: Vector3i = corners[k]
						var fkey := cpt.y * fine_stride + cpt.x
						var vid: int = -1
						if v_map.has(fkey):
							vid = int(v_map[fkey])
						else:
							var px := float(cpt.x) * sub_m
							var pz := float(cpt.y) * sub_m
							var lv := water_level_at(px, pz)
							var bed := shaped_height_at(px, pz)
							var dep := maxf(0.0, lv - bed)
							vid = verts.size()
							verts.append(Vector3(px, lv, pz))
							norms.append(Vector3.UP)
							uvs.append(Vector2(dep, -cs[k]))
							v_map[fkey] = vid
						qv[k] = vid
					# Godot front-facing from +Y is clockwise when viewed from above: (0, 1, 2) and (0, 2, 3)
					indices.append(qv[0]); indices.append(qv[1]); indices.append(qv[2])
					indices.append(qv[0]); indices.append(qv[2]); indices.append(qv[3])
					quad_cnt += 1

	if quad_cnt == 0:
		return {"mesh": null, "wet_cells": 0, "quads": 0}
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return {"mesh": mesh, "wet_cells": wet_cells, "quads": quad_cnt}


static func _fast_tint(h: float) -> Color:
	var c := Color(0.84, 0.80, 0.72)
	c = c.lerp(Color(0.73, 0.57, 0.37), smoothstep(-1080.0, -560.0, h))
	c = c.lerp(Color(0.56, 0.43, 0.31), smoothstep(320.0, 980.0, h))
	c = c.lerp(Color(0.40, 0.33, 0.29), smoothstep(2150.0, 3050.0, h))
	c = c.lerp(Color(0.50, 0.49, 0.51), smoothstep(4200.0, 5100.0, h))
	c = c.lerp(Color(0.88, 0.90, 0.94), smoothstep(6400.0, 7500.0, h))
	return c


func _tri_height_raw(wx: float, wz: float) -> float:
	if nx == 0:
		return 0.0
	var fx0 := clampf(wx / step_m, 0.0, float(nx - 1))
	var fz0 := clampf(wz / step_m, 0.0, float(nz - 1))
	var ix := mini(int(fx0), nx - 2)
	var iz := mini(int(fz0), nz - 2)
	var tx := fx0 - float(ix)
	var tz := fz0 - float(iz)
	var h00 := raw_heights[iz * nx + ix]
	var h10 := raw_heights[iz * nx + ix + 1]
	var h01 := raw_heights[(iz + 1) * nx + ix]
	var h11 := raw_heights[(iz + 1) * nx + ix + 1]
	return (h00 + tx * (h10 - h00) + tz * (h01 - h00)) if (tx + tz <= 1.0) else (h11 + (1.0 - tx) * (h01 - h11) + (1.0 - tz) * (h10 - h11))


func _normal_at_shaped(wx: float, wz: float, d: float) -> Vector3:
	var hx := (shaped_height_at(wx + d, wz) - shaped_height_at(wx - d, wz)) / (2.0 * d)
	var hz := (shaped_height_at(wx, wz + d) - shaped_height_at(wx, wz - d)) / (2.0 * d)
	return Vector3(-hx, 1.0, -hz).normalized()


func _slope_shaped(wx: float, wz: float, d: float) -> float:
	var hx := (shaped_height_at(wx + d, wz) - shaped_height_at(wx - d, wz)) / (2.0 * d)
	var hz := (shaped_height_at(wx, wz + d) - shaped_height_at(wx, wz - d)) / (2.0 * d)
	return clampf(sqrt(hx * hx + hz * hz), 0.0, 1.0)


func _bilerp_grid(g: PackedFloat32Array, fx: float, fz: float) -> float:
	var ix := clampi(int(fx), 0, nx - 2)
	var iz := clampi(int(fz), 0, nz - 2)
	var tx := clampf(fx - float(ix), 0.0, 1.0)
	var tz := clampf(fz - float(iz), 0.0, 1.0)
	var i00 := iz * nx + ix
	return lerpf(lerpf(g[i00], g[i00 + 1], tx), lerpf(g[i00 + nx], g[i00 + nx + 1], tx), tz)


func _bilerp_cgrid(g: PackedFloat32Array, fx: float, fz: float) -> float:
	var ix := clampi(int(fx), 0, cnx - 2)
	var iz := clampi(int(fz), 0, cnz - 2)
	var tx := clampf(fx - float(ix), 0.0, 1.0)
	var tz := clampf(fz - float(iz), 0.0, 1.0)
	var i00 := iz * cnx + ix
	return lerpf(lerpf(g[i00], g[i00 + 1], tx), lerpf(g[i00 + cnx], g[i00 + cnx + 1], tx), tz)


func _bspline_grid(g: PackedFloat32Array, fx: float, fz: float) -> float:
	var cx := clampf(fx, 0.0, float(nx - 1))
	var cz := clampf(fz, 0.0, float(nz - 1))
	var ix := int(floorf(cx))
	var iz := int(floorf(cz))
	var tx := cx - float(ix)
	var tz := cz - float(iz)
	var tx2 := tx * tx; var tx3 := tx2 * tx
	var tz2 := tz * tz; var tz3 := tz2 * tz
	var wx0 := (1.0 - 3.0 * tx + 3.0 * tx2 - tx3) / 6.0
	var wx1 := (4.0 - 6.0 * tx2 + 3.0 * tx3) / 6.0
	var wx2 := (1.0 + 3.0 * tx + 3.0 * tx2 - 3.0 * tx3) / 6.0
	var wx3 := tx3 / 6.0
	var wz0 := (1.0 - 3.0 * tz + 3.0 * tz2 - tz3) / 6.0
	var wz1 := (4.0 - 6.0 * tz2 + 3.0 * tz3) / 6.0
	var wz2 := (1.0 + 3.0 * tz + 3.0 * tz2 - 3.0 * tz3) / 6.0
	var wz3 := tz3 / 6.0
	var wz_arr: Array[float] = [wz0, wz1, wz2, wz3]
	var sum := 0.0
	for dz: int in 4:
		var zz := clampi(iz - 1 + dz, 0, nz - 1) * nx
		var row := g[zz + clampi(ix - 1, 0, nx - 1)] * wx0 \
			+ g[zz + clampi(ix, 0, nx - 1)] * wx1 \
			+ g[zz + clampi(ix + 1, 0, nx - 1)] * wx2 \
			+ g[zz + clampi(ix + 2, 0, nx - 1)] * wx3
		sum += row * wz_arr[dz]
	return sum


func _bspline_cgrid(g: PackedFloat32Array, fx: float, fz: float) -> float:
	var cx := clampf(fx, 0.0, float(cnx - 1))
	var cz := clampf(fz, 0.0, float(cnz - 1))
	var ix := int(floorf(cx))
	var iz := int(floorf(cz))
	var tx := cx - float(ix)
	var tz := cz - float(iz)
	var tx2 := tx * tx; var tx3 := tx2 * tx
	var tz2 := tz * tz; var tz3 := tz2 * tz
	var wx0 := (1.0 - 3.0 * tx + 3.0 * tx2 - tx3) / 6.0
	var wx1 := (4.0 - 6.0 * tx2 + 3.0 * tx3) / 6.0
	var wx2 := (1.0 + 3.0 * tx + 3.0 * tx2 - 3.0 * tx3) / 6.0
	var wx3 := tx3 / 6.0
	var wz0 := (1.0 - 3.0 * tz + 3.0 * tz2 - tz3) / 6.0
	var wz1 := (4.0 - 6.0 * tz2 + 3.0 * tz3) / 6.0
	var wz2 := (1.0 + 3.0 * tz + 3.0 * tz2 - 3.0 * tz3) / 6.0
	var wz3 := tz3 / 6.0
	var wz_arr: Array[float] = [wz0, wz1, wz2, wz3]
	var sum := 0.0
	for dz: int in 4:
		var zz := clampi(iz - 1 + dz, 0, cnz - 1) * cnx
		var row := g[zz + clampi(ix - 1, 0, cnx - 1)] * wx0 \
			+ g[zz + clampi(ix, 0, cnx - 1)] * wx1 \
			+ g[zz + clampi(ix + 1, 0, cnx - 1)] * wx2 \
			+ g[zz + clampi(ix + 2, 0, cnx - 1)] * wx3
		sum += row * wz_arr[dz]
	return sum


static func _blur_separable(src: PackedFloat32Array, w: int, h: int, kernel: Array, passes: int) -> PackedFloat32Array:
	var cur := src.duplicate()
	var tmp := PackedFloat32Array()
	tmp.resize(w * h)
	var rad := int(kernel.size() / 2)
	for _p: int in passes:
		for z: int in h:
			var row := z * w
			for x: int in w:
				var acc := 0.0
				for k: int in kernel.size():
					var xx := clampi(x + k - rad, 0, w - 1)
					acc += cur[row + xx] * float(kernel[k])
				tmp[row + x] = acc
		for z: int in h:
			for x: int in w:
				var acc2 := 0.0
				for k: int in kernel.size():
					var zz := clampi(z + k - rad, 0, h - 1)
					acc2 += tmp[zz * w + x] * float(kernel[k])
				cur[z * w + x] = acc2
	return cur


static func _blur_clamped_level(src: PackedFloat32Array, w: int, h: int) -> PackedFloat32Array:
	# Smooths water levels only among neighbors within 35 m so high cirque tarns never bleed into low lakes
	var out := src.duplicate()
	for z: int in h:
		for x: int in w:
			var c := src[z * w + x]
			var acc := c * 2.0
			var wt := 2.0
			for dz: int in range(-1, 2):
				var zz := clampi(z + dz, 0, h - 1)
				for dx: int in range(-1, 2):
					if dx == 0 and dz == 0:
						continue
					var v := src[zz * w + clampi(x + dx, 0, w - 1)]
					if absf(v - c) < 35.0:
						acc += v
						wt += 1.0
			out[z * w + x] = acc / wt
	return out
