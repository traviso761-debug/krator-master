# THE TWINS' MOUNTAIN RELIEF FOR THE CATCH-BOWL REGION HOST (`godot/krator/catch_bowl_relief.gd`)
#
# The owner, 2026-12-14: "overhaul the twins open world in general. It needs to feel like a rugged, mountainous region
# but currently reads as too flat." The region is the scale model at 2 km a sample, so the Twins' range came through as
# a 3,000-5,600 m plateau of 4 % slopes with two broad domes where `biomes/twins/PLAN.md` section 1 asks for a "steep,
# black basaltic-andesite volcano-cordillera": a range spine of +4,800 to +5,600 m outside the pass corridor, two crisp
# stratocones (NW Twin 988,1458 to 6,480 m; SE Twin 1042,1498 to 5,880 m) with their fissure vents, the box vales of
# Traps F1 and F2, and the Col of the Two Horns kept low for Route B.
#
# This adds that relief on a 500 m grid over the Twins and nowhere else, as an OFFSET on the scale model's heights:
#   - a domain-warped ridged range (17 km wavelength, five octaves), 6 km spurs off it and 2.2 km crags on its crests;
#   - the two Twins stood up as stratocones: the model's broad 6,000 m dome under each is let down toward a base
#     1,650 m under the plan's peak (the saddle's level, PLAN.md 1.4) and a concave cone rises from it to the peak,
#     with radial barrancos and a crisp crater rim; the two fissure vents as spatter cones;
#   - Traps F1 and F2 carved as flat-floored box vales between raised walls;
#   - none of it within reach of a route or a stop: Route B, the caravans' line and every stop and site keep the scale
#     model's height to the metre (the corridor runs as a valley between the new ridges), so nothing placed moves;
#     the same for the Black Ninth's planned Dry Hollow and sub-camps (BF-11), which are not in the export yet;
#   - none of it near water (the coast field) or below 2,400 m, so the Catch's floor and the Bowl are untouched.
# Every height consumer reads it through `KratorCatchBowlCoast.shaped_height_at` (the host's `height_at`), and the
# terrain mesh draws the Twins at 500 m. The offset is sampled on the mesh's own triangles (same diagonal), so the
# walker, the flora and the mesh agree exactly. The ground shader gets the grid as `cb_relief_tex` for its normals.
# Test: `godot --headless --path godot --script res://tests/catchbowl/catch_bowl_test.gd` (section 9).
extends RefCounted

const RES_M := 500.0                     # the grid's step: the 2 km samples split 4 x 4, as the coastal mesh does
const MARGIN_CELLS := 5                  # 2 km cells past the polygon's blurred weight
const SEED := 1458                       # the NW Twin's row on the map
const RIDGE_AMP := 2300.0                # metres from valley to crest in the range
const RIDGE_MID := 0.34                  # the ridged field's level that stays at the scale model's height
const CRAG_AMP := 380.0
const SPUR_AMP := 620.0
const KEEP_FULL_M := 1000.0              # a route or a stop: no relief within this ...
const KEEP_RAMP_M := 4800.0              # ... and full relief from this far out
const STOP_KEEP_FULL_M := 2400.0
const STOP_KEEP_RAMP_M := 7000.0

# The cones and vents of `biomes/twins/PLAN.md` section 1 (Option A heights, as the 5.1 model carries them)
const CONES := [
	{"name": "NW Twin (Al-Qaran al-Kabir)", "px": Vector2(988.0, 1458.0), "r_m": 9000.0, "peak": 6480.0, "gullies": 23, "rim_m": 1500.0},
	{"name": "SE Twin (Al-Qaran al-Saghir)", "px": Vector2(1042.0, 1498.0), "r_m": 8500.0, "peak": 5880.0, "gullies": 19, "rim_m": 1400.0},
]
const VENTS := [
	{"name": "Fissure Vent NW (the Cinder Stitch)", "px": Vector2(1007.0, 1472.0), "r_m": 3200.0, "h_m": 170.0},
	{"name": "Fissure Vent SE (the Steam Stitch)", "px": Vector2(1024.0, 1485.0), "r_m": 3200.0, "h_m": 120.0},
]
# Box vales (PLAN.md section 1.4): centre, long axis (degrees from +x, clockwise on the map), half length/width, depth
const VALES := [
	{"name": "Trap F1 (Valley of the Iron Shroud)", "px": Vector2(968.0, 1442.0), "axis_deg": 35.0, "half_l": 5200.0, "half_w": 900.0, "depth": 380.0},
	{"name": "Trap F2", "px": Vector2(1068.0, 1528.0), "axis_deg": -20.0, "half_l": 4600.0, "half_w": 850.0, "depth": 340.0},
]

# Planned places not yet in the export's sites, kept at the model's height like a stop: the Black Ninth (BF-11,
# `kits/xanadu/PLAN-BANDITS.md`, PR 37) in the Dry Hollow, its four sub-camps on the saddles and the gorge mouth
const PLANNED_KEEP_PX := [
	Vector2(1038.0, 1552.0), Vector2(1008.0, 1520.0), Vector2(1050.0, 1588.0), Vector2(1028.0, 1508.0), Vector2(1076.0, 1512.0),
]

var gx0 := 0                              # first 2 km column / row the grid covers
var gz0 := 0
var rnx := 0                              # grid samples
var rnz := 0
var x0_m := 0.0
var z0_m := 0.0
var dh := PackedFloat32Array()            # the offset in metres, rnx * rnz
var cell_on := PackedByteArray()          # per 2 km cell of the host grid: 1 where the relief is non-zero anywhere on it
var host_nx := 0
var host_nz := 0
var stats := {}
var relief_tex: ImageTexture


# heights: the scale model at 2 km (`raw_heights`); f_raw_m: the coast field (< 0 water) on the same grid;
# twins_w: the blurred Twins polygon weight on the same grid; meta: the export's meta.json
func build(heights: PackedFloat32Array, f_raw_m: PackedFloat32Array, twins_w: PackedFloat32Array,
		nx: int, nz: int, step_m: float, meta: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	host_nx = nx
	host_nz = nz
	var bpx: Array = meta.get("box_px", [913, 1042, 1555, 1571])
	var bx := float(bpx[0])
	var by := float(bpx[1])

	# 1. the grid's box: every 2 km sample with a Twins weight, plus a margin
	var minx := nx
	var minz := nz
	var maxx := -1
	var maxz := -1
	for z: int in nz:
		for x: int in nx:
			if twins_w[z * nx + x] > 0.02:
				minx = mini(minx, x)
				maxx = maxi(maxx, x)
				minz = mini(minz, z)
				maxz = maxi(maxz, z)
	cell_on.resize(maxi(nx - 1, 0) * maxi(nz - 1, 0))
	cell_on.fill(0)
	if maxx < 0:
		return
	gx0 = maxi(minx - MARGIN_CELLS, 0)
	gz0 = maxi(minz - MARGIN_CELLS, 0)
	var gx1 := mini(maxx + MARGIN_CELLS, nx - 1)
	var gz1 := mini(maxz + MARGIN_CELLS, nz - 1)
	var sub := int(roundf(step_m / RES_M))
	rnx = (gx1 - gx0) * sub + 1
	rnz = (gz1 - gz0) * sub + 1
	x0_m = float(gx0) * step_m
	z0_m = float(gz0) * step_m
	dh.resize(rnx * rnz)
	dh.fill(0.0)

	# 2. what must not move: the route and caravan lines through the box, and every stop and site
	var segs: Array[PackedVector2Array] = []
	for r_any in meta.get("routes", []):
		var rd: Dictionary = r_any
		if bool(rd.get("underground", false)):
			continue
		segs.append(_px_line(rd.get("px", []), bx, by, step_m))
	for c_any in meta.get("caravans", []):
		segs.append(_px_line((c_any as Dictionary).get("px", []), bx, by, step_m))
	var pts := PackedVector2Array()
	for key: String in ["stops", "sites", "bothies"]:
		for s_any in meta.get(key, []):
			var sd: Dictionary = s_any
			if sd.has("px") and sd.has("py"):
				pts.append(Vector2((float(sd["px"]) - bx) * step_m, (float(sd["py"]) - by) * step_m))
	for kp: Vector2 in PLANNED_KEEP_PX:
		pts.append(Vector2((kp.x - bx) * step_m, (kp.y - by) * step_m))
	var keep := _keep_field(segs, pts)

	# 3. the noise: FastNoiseLite (Godot's own, seeded, the same on every machine)
	var ridge := FastNoiseLite.new()
	ridge.seed = SEED
	ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ridge.frequency = 1.0 / 17000.0
	ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	ridge.fractal_octaves = 5
	ridge.fractal_lacunarity = 2.07
	ridge.fractal_gain = 0.55
	ridge.fractal_weighted_strength = 0.35
	ridge.domain_warp_enabled = true
	ridge.domain_warp_type = FastNoiseLite.DOMAIN_WARP_SIMPLEX
	ridge.domain_warp_amplitude = 7000.0
	ridge.domain_warp_frequency = 1.0 / 36000.0
	ridge.domain_warp_fractal_type = FastNoiseLite.DOMAIN_WARP_FRACTAL_PROGRESSIVE
	ridge.domain_warp_fractal_octaves = 2
	var crag := FastNoiseLite.new()
	crag.seed = SEED + 1
	crag.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	crag.frequency = 1.0 / 2200.0
	crag.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	crag.fractal_octaves = 2
	crag.fractal_gain = 0.45
	var spur := FastNoiseLite.new()
	spur.seed = SEED + 3
	spur.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	spur.frequency = 1.0 / 6200.0
	spur.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	spur.fractal_octaves = 2
	spur.fractal_gain = 0.5
	var gully := FastNoiseLite.new()
	gully.seed = SEED + 2
	gully.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	gully.frequency = 1.0 / 6000.0

	var cones: Array[Dictionary] = []
	for c: Dictionary in CONES:
		var cx := (c["px"] as Vector2).x - bx
		var cz := (c["px"] as Vector2).y - by
		var peak: float = float(c["peak"])
		var base := minf(_ring_mean(heights, nx, nz, cx, cz, 24000.0 / step_m), peak - 1650.0)
		cones.append({"x": cx * step_m, "z": cz * step_m, "r": float(c["r_m"]), "n": int(c["gullies"]),
			"rim": float(c["rim_m"]), "peak": peak, "base": base})
	var vents: Array[Dictionary] = []
	for v: Dictionary in VENTS:
		vents.append({"x": ((v["px"] as Vector2).x - bx) * step_m, "z": ((v["px"] as Vector2).y - by) * step_m,
			"r": float(v["r_m"]), "h": float(v["h_m"])})
	var vales: Array[Dictionary] = []
	for b: Dictionary in VALES:
		var a := deg_to_rad(float(b["axis_deg"]))
		vales.append({"x": ((b["px"] as Vector2).x - bx) * step_m, "z": ((b["px"] as Vector2).y - by) * step_m,
			"u": Vector2(cos(a), sin(a)), "hl": float(b["half_l"]), "hw": float(b["half_w"]), "d": float(b["depth"])})

	# 4. the offset, sample by sample
	var n_on := 0
	var dmin := 0.0
	var dmax := 0.0
	for j: int in rnz:
		var wz := z0_m + float(j) * RES_M
		var fz := wz / step_m
		for i: int in rnx:
			var wx := x0_m + float(i) * RES_M
			var fx := wx / step_m
			var tw := _bilerp(twins_w, nx, nz, fx, fz)
			if tw < 0.02:
				continue
			var h_raw := _bilerp(heights, nx, nz, fx, fz)
			var f_w := absf(_bilerp(f_raw_m, nx, nz, fx, fz))
			var w := smoothstep(0.05, 0.75, tw) * smoothstep(2300.0, 3500.0, h_raw) * smoothstep(5200.0, 9000.0, f_w)
			var k := keep[j * rnx + i]
			if w * k <= 0.0005:
				continue

			# the range: ridges up, valleys down, about the scale model's own height
			var r01 := clampf(ridge.get_noise_2d(wx, wz) * 0.5 + 0.5, 0.0, 1.0)
			var d_range := (pow(r01, 1.6) - RIDGE_MID) * RIDGE_AMP   # the power sharpens crests and opens the valleys
			# spurs and side ridges at 6 km, everywhere but the valley floors
			var s01 := spur.get_noise_2d(wx, wz) * 0.5 + 0.5
			d_range += (pow(s01, 1.5) - 0.40) * SPUR_AMP * smoothstep(0.18, 0.45, r01)
			# crags on the crests (only where the ridged field is high, so valleys stay smooth-floored)
			var c01 := crag.get_noise_2d(wx, wz) * 0.5 + 0.5
			d_range += (c01 - 0.5) * CRAG_AMP * smoothstep(0.42, 0.85, r01)

			# the cones: the dome let down toward the base, a concave cone stood on it, barrancos, a crater rim
			var d_cone := 0.0
			var cone_k := 0.0
			for cd: Dictionary in cones:
				var ddx := wx - float(cd["x"])
				var ddz := wz - float(cd["z"])
				var rr := sqrt(ddx * ddx + ddz * ddz)
				if rr >= 27000.0:
					continue
				var rad: float = cd["r"]
				var rim: float = cd["rim"]
				var peak: float = cd["peak"]
				var base: float = cd["base"]
				var flat_k := 1.0 - smoothstep(15000.0, 26000.0, rr)
				var h_base := h_raw
				if h_raw > base:
					h_base = lerpf(h_raw, base + (h_raw - base) * 0.1, flat_k)
				var x := clampf((rr - rim) / maxf(rad - rim, 1.0), 0.0, 1.0)
				var h_cone := base + (peak - base) * pow(1.0 - x, 1.8)
				var h_new := maxf(h_base, h_cone) if rr < rad else h_base
				# radial barrancos, warped so they wander, deepest on the mid-flank
				var ang := atan2(ddz, ddx)
				var wob := gully.get_noise_2d(wx, wz) * 0.9
				var ph := absf(sin(ang * float(cd["n"]) * 0.5 + wob + rr / 5200.0))
				var band := smoothstep(rim * 1.3, rim * 2.6, rr) * (1.0 - smoothstep(rad * 0.7, rad * 1.05, rr))
				h_new -= (1.0 - smoothstep(0.0, 0.42, ph)) * 150.0 * band
				# a crisp crater rim and the bowl inside it
				var e := (rr - rim) / 380.0
				h_new += 60.0 * exp(-e * e)
				if rr < rim:
					h_new = lerpf(peak - 420.0, h_new, smoothstep(rim * 0.55, rim * 1.0, rr))
				d_cone += h_new - h_raw
				cone_k = maxf(cone_k, 1.0 - smoothstep(rad * 0.9, rad * 1.5, rr))
			for vd: Dictionary in vents:
				var vx := wx - float(vd["x"])
				var vz := wz - float(vd["z"])
				var vr := sqrt(vx * vx + vz * vz)
				var vrad: float = vd["r"]
				if vr < vrad:
					var vt := vr / vrad
					d_cone += float(vd["h"]) * (1.0 - smoothstep(0.0, 1.0, vt)) - float(vd["h"]) * 0.7 * (1.0 - smoothstep(0.0, 0.22, vt))
					cone_k = maxf(cone_k, 1.0 - smoothstep(0.6, 1.0, vt))

			# the box vales: a flat floor between raised walls
			var d_vale := 0.0
			for bd: Dictionary in vales:
				var rel := Vector2(wx - float(bd["x"]), wz - float(bd["z"]))
				var u: Vector2 = bd["u"]
				var along := absf(rel.dot(u))
				var across := absf(rel.dot(Vector2(-u.y, u.x)))
				var hl: float = bd["hl"]
				var hw: float = bd["hw"]
				if along < hl * 1.5 and across < hw * 4.0:
					var floor_k := (1.0 - smoothstep(hw * 0.7, hw * 1.25, across)) * (1.0 - smoothstep(hl * 0.85, hl * 1.15, along))
					var wall_k := smoothstep(hw * 0.9, hw * 1.6, across) * (1.0 - smoothstep(hw * 2.2, hw * 4.0, across)) \
						* (1.0 - smoothstep(hl * 0.9, hl * 1.5, along))
					d_vale += -float(bd["d"]) * floor_k + float(bd["d"]) * 0.9 * wall_k

			# the range yields to the cones, so their profile reads clean
			var d := d_range * (1.0 - cone_k * 0.85) + d_cone + d_vale
			var v := d * w * k
			dh[j * rnx + i] = v
			if absf(v) > 0.01:
				n_on += 1
				dmin = minf(dmin, v)
				dmax = maxf(dmax, v)
				var cx2 := gx0 + int(float(i) / float(sub))
				var cz2 := gz0 + int(float(j) / float(sub))
				for oz: int in [-1, 0]:
					for ox: int in [-1, 0]:
						var ccx := cx2 + (ox if i % sub == 0 else 0)
						var ccz := cz2 + (oz if j % sub == 0 else 0)
						if ccx >= 0 and ccz >= 0 and ccx < nx - 1 and ccz < nz - 1:
							cell_on[ccz * (nx - 1) + ccx] = 1

	# 5. the shader's copy (metres, R32F)
	var bytes := PackedByteArray()
	bytes.resize(rnx * rnz * 4)
	for idx: int in rnx * rnz:
		bytes.encode_float(idx * 4, dh[idx])
	var im := Image.create_from_data(rnx, rnz, false, Image.FORMAT_RF, bytes)
	relief_tex = ImageTexture.create_from_image(im)
	stats = {"grid": [rnx, rnz], "samples_on": n_on, "min_m": dmin, "max_m": dmax, "ms": Time.get_ticks_msec() - t0,
		"cones": cones.size(), "keep_lines": segs.size(), "keep_points": pts.size()}


# The offset at a world point, on the mesh's own triangles (diagonal from (x+1, z) to (x, z+1), as the mesh splits)
func at(wx: float, wz: float) -> float:
	if rnx < 2:
		return 0.0
	var fx := (wx - x0_m) / RES_M
	var fz := (wz - z0_m) / RES_M
	if fx < 0.0 or fz < 0.0 or fx > float(rnx - 1) or fz > float(rnz - 1):
		return 0.0
	var ix := mini(int(fx), rnx - 2)
	var iz := mini(int(fz), rnz - 2)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var b := iz * rnx + ix
	var h00 := dh[b]
	var h10 := dh[b + 1]
	var h01 := dh[b + rnx]
	var h11 := dh[b + rnx + 1]
	if tx + tz <= 1.0:
		return h00 + tx * (h10 - h00) + tz * (h01 - h00)
	return h11 + (1.0 - tx) * (h01 - h11) + (1.0 - tz) * (h10 - h11)


# A thread-safe copy for the flora and grass workers' height snapshots (`_sample_h`); `at_snap` reads it
func snap() -> Dictionary:
	return {"dh": dh, "rnx": rnx, "rnz": rnz, "x0": x0_m, "z0": z0_m}


static func at_snap(r: Dictionary, wx: float, wz: float) -> float:
	var n_x: int = int(r.get("rnx", 0))
	var n_z: int = int(r.get("rnz", 0))
	if n_x < 2:
		return 0.0
	var fx := (wx - float(r["x0"])) / RES_M
	var fz := (wz - float(r["z0"])) / RES_M
	if fx < 0.0 or fz < 0.0 or fx > float(n_x - 1) or fz > float(n_z - 1):
		return 0.0
	var g: PackedFloat32Array = r["dh"]
	var ix := mini(int(fx), n_x - 2)
	var iz := mini(int(fz), n_z - 2)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var b := iz * n_x + ix
	if tx + tz <= 1.0:
		return g[b] + tx * (g[b + 1] - g[b]) + tz * (g[b + n_x] - g[b])
	return g[b + n_x + 1] + (1.0 - tx) * (g[b + n_x] - g[b + n_x + 1]) + (1.0 - tz) * (g[b + 1] - g[b + n_x + 1])


# Binds the grid on a material that includes `res://shaders/lib/cb_relief.gdshaderinc`
func bind_shader(mat: ShaderMaterial) -> void:
	if mat == null or relief_tex == null:
		return
	mat.set_shader_parameter("cb_relief_tex", relief_tex)
	mat.set_shader_parameter("cb_relief_box", box())
	mat.set_shader_parameter("cb_relief_dims", Vector2(float(rnx), float(rnz)))
	mat.set_shader_parameter("has_relief_tex", true)


# 1 where a 2 km cell of the host's grid carries relief (the mesh subdivides those cells to 500 m)
func cell_has_relief(cx: int, cz: int) -> bool:
	if cell_on.is_empty() or cx < 0 or cz < 0 or cx >= host_nx - 1 or cz >= host_nz - 1:
		return false
	return cell_on[cz * (host_nx - 1) + cx] == 1


# A 2 km vertex of the host's grid that touches a relief cell (its height must come through the relief)
func vertex_has_relief(gx: int, gz: int) -> bool:
	return cell_has_relief(gx, gz) or cell_has_relief(gx - 1, gz) or cell_has_relief(gx, gz - 1) or cell_has_relief(gx - 1, gz - 1)


# Shader binding: origin and size of the grid in world metres
func box() -> Vector4:
	return Vector4(x0_m, z0_m, float(rnx - 1) * RES_M, float(rnz - 1) * RES_M)


func _px_line(pts_any: Array, bx: float, by: float, step_m: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts_any:
		var pa: Array = p
		out.append(Vector2((float(pa[0]) - bx) * step_m, (float(pa[1]) - by) * step_m))
	return out


# 0 on a line or at a stop, rising to 1 past the ramp: rasterised segment by segment over the grid
func _keep_field(segs: Array[PackedVector2Array], pts: PackedVector2Array) -> PackedFloat32Array:
	var dist := PackedFloat32Array()
	dist.resize(rnx * rnz)
	dist.fill(1e9)
	var dstop := PackedFloat32Array()
	dstop.resize(rnx * rnz)
	dstop.fill(1e9)
	var reach := KEEP_RAMP_M
	for line: PackedVector2Array in segs:
		for s: int in line.size() - 1:
			_stamp_segment(dist, line[s], line[s + 1], reach)
	for p: Vector2 in pts:
		_stamp_segment(dstop, p, p, STOP_KEEP_RAMP_M)
	var keep := PackedFloat32Array()
	keep.resize(rnx * rnz)
	for idx: int in rnx * rnz:
		keep[idx] = smoothstep(KEEP_FULL_M, KEEP_RAMP_M, dist[idx]) * smoothstep(STOP_KEEP_FULL_M, STOP_KEEP_RAMP_M, dstop[idx])
	return keep


func _stamp_segment(field: PackedFloat32Array, a: Vector2, b: Vector2, reach: float) -> void:
	var i0 := clampi(int(floorf((minf(a.x, b.x) - reach - x0_m) / RES_M)), 0, rnx - 1)
	var i1 := clampi(int(ceilf((maxf(a.x, b.x) + reach - x0_m) / RES_M)), 0, rnx - 1)
	var j0 := clampi(int(floorf((minf(a.y, b.y) - reach - z0_m) / RES_M)), 0, rnz - 1)
	var j1 := clampi(int(ceilf((maxf(a.y, b.y) + reach - z0_m) / RES_M)), 0, rnz - 1)
	if (maxf(a.x, b.x) + reach < x0_m) or (minf(a.x, b.x) - reach > x0_m + float(rnx - 1) * RES_M):
		return
	if (maxf(a.y, b.y) + reach < z0_m) or (minf(a.y, b.y) - reach > z0_m + float(rnz - 1) * RES_M):
		return
	var ab := b - a
	var l2 := maxf(ab.length_squared(), 1e-6)
	for j: int in range(j0, j1 + 1):
		var pz := z0_m + float(j) * RES_M
		for i: int in range(i0, i1 + 1):
			var p := Vector2(x0_m + float(i) * RES_M, pz)
			var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
			var d := p.distance_to(a + ab * t)
			var idx := j * rnx + i
			if d < field[idx]:
				field[idx] = d


static func _bilerp(g: PackedFloat32Array, nx: int, nz: int, fx: float, fz: float) -> float:
	var cx := clampf(fx, 0.0, float(nx - 1))
	var cz := clampf(fz, 0.0, float(nz - 1))
	var ix := mini(int(cx), nx - 2)
	var iz := mini(int(cz), nz - 2)
	var tx := cx - float(ix)
	var tz := cz - float(iz)
	var a := g[iz * nx + ix]
	var b := g[iz * nx + ix + 1]
	var c := g[(iz + 1) * nx + ix]
	var d := g[(iz + 1) * nx + ix + 1]
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)


static func _ring_mean(g: PackedFloat32Array, nx: int, nz: int, cx: float, cz: float, r_cells: float) -> float:
	var s := 0.0
	var n := 0
	for k: int in 24:
		var a := TAU * float(k) / 24.0
		s += _bilerp(g, nx, nz, cx + cos(a) * r_cells, cz + sin(a) * r_cells)
		n += 1
	return s / float(n)
