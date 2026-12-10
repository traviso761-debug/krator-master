extends RefCounted
## ARID EAST (SE DESERT / BOWL, E BADLANDS & EAST ABYSS) 3-TIER GEOLOGICAL RELIEF,
## INSOLATION-COUPLED HEAT SHIMMER / INFERIOR MIRAGE, AND DYNAMIC 3D SWIRLING SAND DEVILS
## (`godot/arid_east/ae_landforms_and_fx.gd`).
##
## Goes far beyond the partial `catch-bowl` open-world draft (`catch_bowl_landforms.gd` / `grit_fx.gd`):
##   1. 100% 1K-PBR textured geological mesh builders (zero flat untextured vertex-color clay):
##      - Wind-fluted streamlined Kalut yardangs (`build_kalut_yardang`)
##      - Asymmetric 33-deg slipface crescentic Barchan & 4-arm Star dunes (`build_barchan_dune`, `build_star_dune`)
##      - Waisted polychrome caprock Toadstool Hoodoos & Pedestal Zeugen (`build_toadstool_hoodoo`)
##      - Flat-topped red-sandstone Mesas/Buttes with talus skirts (`build_stepped_mesa_butte`)
##      - Cross-bedded Navajo Slickrock Domes (`build_slickrock_dome`)
##      - Granite Bornhardt Kopje Tors with tafoni & summit gnamma water pools (`build_kopje_tor_and_gnamma`)
##      - Fluted 5-14 m Clay-Ant Spire Mounds (`build_clay_ant_spire_mound`, East Abyss `savanna-belt`)
##      - Danakil Hydrothermal Sulfur Chimneys & salt-crust collars (`build_danakil_sulfur_chimney`)
##      - Buckled Polygonal Halite Thrust Pressure Ridges (`build_salt_pressure_ridge`)
##      - Scalloped 1K Blue-Ice Valley Glacier Snout Cave Portal (`build_glacier_snout_portal`, `ebadlands/tundra`)
##   2. 3-Tier Near (`0-260 m`) / Mid (`260-1,050 m`) / Far (`1,050-2,300 m`) anti-flatness horizon relief.
##   3. Per-station `KTherm` 2D thermal raster + `KratorShimmerFx` (`render_priority = -12`, `0` night cost/glow).
##   4. Double-walled S-curved helical 3D Sand/Salt Devils (`sand_devil_funnel.gdshader` + basal `saltation.gdshader`
##      scour skirt) & dune-brink saltation streaks, strictly solar-insolation gated (`0.0` at night!).

const KRand := preload("res://tests/rand/krand.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const ShimmerScript := preload("res://krator/shimmer_fx.gd")
const FUNNEL_SHADER := preload("res://shaders/sand_devil_funnel.gdshader")
const SALT_SHADER := preload("res://shaders/saltation.gdshader")


static func _min_perim_y(sampler: RefCounted, wx: float, wz: float, rad: float) -> float:
	var lo := float(sampler.call("terrain_h", wx, wz))
	for i: int in 8:
		var a := float(i) * (TAU / 8.0)
		var h := float(sampler.call("terrain_h", wx + cos(a) * rad, wz + sin(a) * rad))
		lo = minf(lo, h)
	return lo


static func _max_perim_water(sampler: RefCounted, wx: float, wz: float, rad: float) -> float:
	var hi := float(sampler.call("water_h", wx, wz))
	for i: int in 8:
		var a := float(i) * (TAU / 8.0)
		var w := float(sampler.call("water_h", wx + cos(a) * rad, wz + sin(a) * rad))
		hi = maxf(hi, w)
	return hi


static func _swept_profile_mesh(
	prof: Array,
	sides: int,
	rad_x: float,
	rad_z: float,
	height_m: float,
	ragged: float,
	col_bot: Color,
	col_top: Color,
	cap_col: Color,
	cap_from: float,
	mat_body: Material,
	mat_cap: Material,
	seed_i: int,
	flute_n: int = 0,
	flute_amp: float = 0.0,
	prow_asym: float = 0.0
) -> ArrayMesh:
	var am := ArrayMesh.new()
	var B_body := TbFlora._new_buf()
	var B_cap := TbFlora._new_buf()
	var rings: Array = []
	var u_scale := maxf((rad_x + rad_z) * 0.5, 1.0)
	for ri: int in prof.size():
		var pair: Array = prof[ri]
		var hf := float(pair[0])
		var rf := float(pair[1])
		var ring: Array[Vector3] = []
		for si: int in range(sides + 1):
			var s_mod := si % sides
			var ang := (float(s_mod) / float(sides)) * TAU
			var h_r := KRand._hash3(seed_i, ri * 37 + s_mod, 19, 7)
			var jit := 1.0 + (KRand.unit(h_r) - 0.5) * 2.0 * ragged
			var fl := (1.0 + flute_amp * cos(ang * float(flute_n))) if flute_n > 0 else 1.0
			var cs := cos(ang)
			var sn := sin(ang)
			# Optional streamlined yardang prow asymmetry (+Z blunt windward prow, -Z long tapered leeward tail)
			var z_scale := rad_z * (1.0 - prow_asym * 0.32 if sn > 0.0 else 1.0 + prow_asym * 0.58)
			var px := cs * rad_x * rf * jit * fl
			var pz := sn * z_scale * rf * jit * fl
			var py := hf * height_m
			ring.append(Vector3(px, py, pz))
		rings.append(ring)

	for ri2: int in range(rings.size() - 1):
		var hf0 := float((prof[ri2] as Array)[0])
		var hf1 := float((prof[ri2 + 1] as Array)[0])
		var use_cap := (mat_cap != null and hf0 >= cap_from)
		var B: Dictionary = B_cap if use_cap else B_body
		var V: PackedVector3Array = B["v"]
		var N: PackedVector3Array = B["n"]
		var UV0: PackedVector2Array = B["uv"]
		var C: PackedColorArray = B["c"]
		var IDX: PackedInt32Array = B["i"]
		var base := V.size()
		var r0: Array = rings[ri2]
		var r1: Array = rings[ri2 + 1]
		var bed0 := 0.84 + 0.28 * KRand.unit(KRand._hash3(seed_i, int(hf0 * 11.0), 3, 11))
		var bed1 := 0.84 + 0.28 * KRand.unit(KRand._hash3(seed_i, int(hf1 * 11.0), 3, 11))
		var c0 := (cap_col if hf0 >= cap_from else col_bot.lerp(col_top, hf0)) * bed0
		var c1 := (cap_col if hf1 >= cap_from else col_bot.lerp(col_top, hf1)) * bed1
		c0.a = 1.0
		c1.a = 1.0
		for si2: int in range(sides + 1):
			var p0: Vector3 = r0[si2]
			var p1: Vector3 = r1[si2]
			var p_prev: Vector3 = r0[(si2 - 1 + sides) % sides]
			var p_next: Vector3 = r0[(si2 + 1) % sides]
			var tang_h := (p_next - p_prev)
			var tang_v := (p1 - p0)
			var nrm := tang_v.cross(tang_h).normalized()
			if nrm.length_squared() < 0.01:
				nrm = Vector3.UP
			var u_coord := (float(si2) / float(sides)) * (u_scale * 0.45)
			V.append(p0); N.append(nrm); UV0.append(Vector2(u_coord, p0.y * 0.22)); C.append(c0)
			V.append(p1); N.append(nrm); UV0.append(Vector2(u_coord, p1.y * 0.22)); C.append(c1)
		for si3: int in sides:
			var a := base + si3 * 2
			var b := a + 1
			var c := a + 2
			var d := a + 3
			# Outward CW winding in Godot 4 Vulkan
			IDX.append_array([a, b, c, c, b, d])

	TbFlora._buf_to_surface(am, B_body, mat_body)
	if mat_cap != null:
		TbFlora._buf_to_surface(am, B_cap, mat_cap)
	return am


static func build_kalut_yardang(len_m: float, wid_m: float, h_m: float, mat_silt: Material, seed_i: int) -> ArrayMesh:
	## Wind-fluted Pleistocene lake-silt Kalut yardang ridge (aerodynamic inverted-hull whaleback).
	var prof := [
		[0.0, 1.05],
		[0.14, 0.88],
		[0.38, 0.80],
		[0.64, 0.74],
		[0.82, 0.68],
		[0.95, 0.56],
		[1.0, 0.0],
	]
	return _swept_profile_mesh(
		prof, 14, wid_m * 0.5, len_m * 0.5, h_m, 0.08,
		Color(0.84, 0.72, 0.58), Color(0.94, 0.84, 0.70), Color(0.76, 0.64, 0.50), 2.0,
		mat_silt, null, seed_i, 7, 0.07, 0.48
	)


static func build_toadstool_hoodoo(h_m: float, stem_r: float, cap_r: float, mat_stem: Material, mat_cap: Material, seed_i: int) -> ArrayMesh:
	## Polychrome differentially eroded waisted bentonite/marl stem crowned by an overhanging sandstone/ironstone caprock!
	var ratio := clampf(stem_r / maxf(cap_r, 0.2), 0.22, 0.82)
	var prof := [
		[0.0, ratio * 1.18],
		[0.16, ratio * 0.72],
		[0.32, ratio * 0.94],
		[0.48, ratio * 0.56],
		[0.64, ratio * 0.78],
		[0.76, ratio * 0.48],
		[0.83, 1.00],
		[0.94, 0.96],
		[1.0, 0.0],
	]
	var palettes := [
		[Color(0.78, 0.44, 0.36), Color(0.92, 0.84, 0.70)],
		[Color(0.62, 0.32, 0.36), Color(0.86, 0.68, 0.42)],
		[Color(0.66, 0.54, 0.68), Color(0.90, 0.78, 0.64)],
	]
	var pal: Array = palettes[posmod(seed_i, palettes.size())]
	return _swept_profile_mesh(
		prof, 11, cap_r, cap_r * 0.92, h_m, 0.10,
		pal[0], pal[1], Color(0.46, 0.30, 0.22), 0.81,
		mat_stem, mat_cap, seed_i, 5, 0.05, 0.0
	)


static func build_stepped_mesa_butte(rad_m: float, h_m: float, mat_wall: Material, mat_talus: Material, seed_i: int) -> ArrayMesh:
	## Flat-topped stratified red-sandstone mesa/butte with a broad flaring basal talus pediment and stepped recessed cliff benches (strictly non-overhanging!).
	var prof := [
		[0.0, 1.54],
		[0.18, 1.18],
		[0.38, 0.94],
		[0.54, 0.88],
		[0.60, 0.78],
		[0.80, 0.74],
		[0.86, 0.66],
		[0.96, 0.63],
		[1.0, 0.0],
	]
	return _swept_profile_mesh(
		prof, 18, rad_m, rad_m * 0.86, h_m, 0.09,
		Color(0.76, 0.46, 0.32), Color(0.90, 0.62, 0.42), Color(0.64, 0.38, 0.26), 0.36,
		mat_talus, mat_wall, seed_i, 7, 0.04, 0.0
	)


static func build_slickrock_dome(rad_m: float, h_m: float, mat_navajo: Material, seed_i: int) -> ArrayMesh:
	## Rounded cross-bedded Navajo sandstone slickrock beehive dome.
	var prof := [
		[0.0, 1.06],
		[0.22, 0.95],
		[0.48, 0.82],
		[0.72, 0.62],
		[0.90, 0.36],
		[1.0, 0.0],
	]
	return _swept_profile_mesh(
		prof, 14, rad_m, rad_m * 0.88, h_m, 0.06,
		Color(0.84, 0.52, 0.34), Color(0.95, 0.78, 0.58), Color(0.95, 0.78, 0.58), 2.0,
		mat_navajo, null, seed_i, 4, 0.03, 0.0
	)


static func build_clay_ant_spire_mound(h_m: float, rad_m: float, mat_clay: Material, seed_i: int) -> ArrayMesh:
	## Fluted 5-14 m cathedral clay-ant termitarium spire mound (`eastabyss/savanna-belt`).
	var prof := [
		[0.0, 1.15],
		[0.15, 0.76],
		[0.42, 0.56],
		[0.70, 0.38],
		[0.90, 0.22],
		[1.0, 0.0],
	]
	return _swept_profile_mesh(
		prof, 12, rad_m, rad_m * 0.94, h_m, 0.09,
		Color(0.68, 0.44, 0.30), Color(0.84, 0.60, 0.42), Color(0.84, 0.60, 0.42), 2.0,
		mat_clay, null, seed_i, 8, 0.18, 0.0
	)


static func build_danakil_sulfur_chimney(h_m: float, rad_m: float, mat_sulfur: Material, mat_crust: Material, seed_i: int) -> ArrayMesh:
	## Hydrothermal Danakil sulfur-and-halite chimney with terraced salt-pancake basal apron (`ebadlands/waste` & `eastabyss/delta-sabkha`).
	var am := ArrayMesh.new()
	var B_base := TbFlora._new_buf()
	var B_chim := TbFlora._new_buf()
	TbFlora._add_tube(
		B_base,
		[Vector3(0.0, -0.35, 0.0), Vector3(0.0, 0.18, 0.0), Vector3(0.0, 0.42, 0.0)],
		[rad_m * 2.1, rad_m * 1.65, rad_m * 1.15],
		12, Color(0.86, 0.82, 0.72), Color(0.94, 0.88, 0.62), 7, 0.10, false
	)
	var pts: Array = []
	var rads: Array = []
	var n_seg := 6
	for i: int in range(n_seg + 1):
		var t := float(i) / float(n_seg)
		var wob_x := sin(t * 5.2 + float(seed_i)) * rad_m * 0.14 * t
		var wob_z := cos(t * 4.4 - float(seed_i)) * rad_m * 0.14 * t
		pts.append(Vector3(wob_x, 0.25 + t * h_m, wob_z))
		var bulge := 1.0 + 0.14 * sin(t * 12.0)
		rads.append(rad_m * lerpf(1.05, 0.42, pow(t, 0.82)) * bulge)
	TbFlora._add_tube(
		B_chim, pts, rads, 10,
		Color(0.84, 0.56, 0.16), Color(0.96, 0.88, 0.22), 6, 0.14, true
	)
	TbFlora._buf_to_surface(am, B_base, mat_crust)
	TbFlora._buf_to_surface(am, B_chim, mat_sulfur)
	return am


static func build_barchan_dune(span_m: float, h_m: float, mat_sand: Material, seed_i: int) -> ArrayMesh:
	## Walkable 3D asymmetric crescentic Barchan Dune:
	##   - Gentle 12-deg convex windward stoss back (-Z -> +Z wind)
	##   - Razor-sharp crescentic brinkline
	##   - Steep 33-deg concave leeward avalanche slipface & downwind horns!
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var nx := 26
	var nz := 22
	var hw := span_m * 0.5
	var hl := span_m * 0.46

	var h_grid := PackedFloat32Array()
	h_grid.resize((nx + 1) * (nz + 1))
	for j: int in range(nz + 1):
		var vz := (float(j) / float(nz)) * 2.0 - 1.0 # -1 (upwind toe) .. +1 (downwind horns)
		for i: int in range(nx + 1):
			var ux := (float(i) / float(nx)) * 2.0 - 1.0 # -1 .. +1 cross-wind
			# Crescent brink shifts downwind (+Z) toward the two lateral horns (ux -> +-1)
			var horn_shift := ux * ux * 0.62
			var brink_z := -0.06 + horn_shift
			var lat_env := clampf(1.0 - pow(absf(ux), 2.15), 0.0, 1.0)
			var crest_h := h_m * pow(lat_env, 0.72)
			var y := 0.0
			if vz <= brink_z:
				var denom := maxf(brink_z - (-1.0), 0.15)
				var t_stoss := clampf((vz - (-1.0)) / denom, 0.0, 1.0)
				y = crest_h * smoothstep(0.0, 1.0, pow(t_stoss, 1.15))
			else:
				var slip_run := lerpf(0.36, 0.54, ux * ux)
				var t_slip := clampf((vz - brink_z) / slip_run, 0.0, 1.0)
				y = crest_h * (1.0 - smoothstep(0.0, 1.0, pow(t_slip, 0.88)))
			# Sink outer apron fringe slightly (-0.45 m) so dune edges seal seamlessly into sloped terrain
			var edge_r := maxf(absf(ux), absf(vz))
			var skirt_sink := smoothstep(0.84, 1.0, edge_r) * 0.55
			h_grid[j * (nx + 1) + i] = y - skirt_sink

	var dx_step := (hw * 2.0) / float(nx)
	var dz_step := (hl * 2.0) / float(nz)
	for j2: int in range(nz + 1):
		var vz2 := (float(j2) / float(nz)) * 2.0 - 1.0
		for i2: int in range(nx + 1):
			var ux2 := (float(i2) / float(nx)) * 2.0 - 1.0
			var hc := h_grid[j2 * (nx + 1) + i2]
			var hl_x := h_grid[j2 * (nx + 1) + maxi(i2 - 1, 0)]
			var hr_x := h_grid[j2 * (nx + 1) + mini(i2 + 1, nx)]
			var hd_z := h_grid[maxi(j2 - 1, 0) * (nx + 1) + i2]
			var hu_z := h_grid[mini(j2 + 1, nz) * (nx + 1) + i2]
			var gx := (hr_x - hl_x) / (2.0 * dx_step)
			var gz := (hu_z - hd_z) / (2.0 * dz_step)
			var nrm := Vector3(-gx, 1.0, -gz).normalized()
			var px := ux2 * hw
			var pz := vz2 * hl
			var brink_here := -0.06 + ux2 * ux2 * 0.62
			var is_slip := 1.0 if vz2 > brink_here else 0.0
			var c_sand := Color(0.93, 0.80, 0.62).lerp(Color(0.82, 0.66, 0.48), is_slip * 0.65)
			var crest_bright := clampf(hc / maxf(h_m, 0.5), 0.0, 1.0)
			c_sand = c_sand.lerp(Color(0.98, 0.88, 0.72), crest_bright * 0.35)
			V.append(Vector3(px, hc, pz))
			N.append(nrm)
			UV0.append(Vector2((px + hw) * 0.22, (pz + hl) * 0.22))
			C.append(c_sand)

	var stride := nx + 1
	for j3: int in nz:
		for i3: int in nx:
			var a := j3 * stride + i3
			var b := a + 1
			var c := a + stride
			var d := c + 1
			# +Y upward normal CW winding: (a -> b -> c) has ((b-a)x(c-a)).y = (+dx)x(+dz) -> -Y, so CW from +Y!
			IDX.append_array([a, b, c, b, d, c])

	TbFlora._buf_to_surface(am, B, mat_sand)
	return am


static func build_star_dune(rad_m: float, h_m: float, mat_sand: Material, seed_i: int) -> ArrayMesh:
	## Multi-directional 4-arm pyramidal Star Dune with razor sinuous radiating ridges.
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var n := 26
	var h_grid := PackedFloat32Array()
	h_grid.resize((n + 1) * (n + 1))
	var phase0 := float(seed_i % 17) * 0.37
	for j: int in range(n + 1):
		var vz := (float(j) / float(n)) * 2.0 - 1.0
		for i: int in range(n + 1):
			var ux := (float(i) / float(n)) * 2.0 - 1.0
			var r := sqrt(ux * ux + vz * vz)
			var ang := atan2(vz, ux) + 0.28 * sin(r * 3.4 + phase0)
			var arm := pow(absf(cos(ang * 2.0 + phase0)), 1.65)
			var env := clampf(1.0 - r, 0.0, 1.0)
			var y := h_m * pow(env, 1.35) * (0.42 + 0.58 * arm) - smoothstep(0.82, 1.05, r) * 0.55
			h_grid[j * (n + 1) + i] = y

	var step_m := (rad_m * 2.0) / float(n)
	for j2: int in range(n + 1):
		var vz2 := (float(j2) / float(n)) * 2.0 - 1.0
		for i2: int in range(n + 1):
			var ux2 := (float(i2) / float(n)) * 2.0 - 1.0
			var hc := h_grid[j2 * (n + 1) + i2]
			var hl_x := h_grid[j2 * (n + 1) + maxi(i2 - 1, 0)]
			var hr_x := h_grid[j2 * (n + 1) + mini(i2 + 1, n)]
			var hd_z := h_grid[maxi(j2 - 1, 0) * (n + 1) + i2]
			var hu_z := h_grid[mini(j2 + 1, n) * (n + 1) + i2]
			var nrm := Vector3(-(hr_x - hl_x) / (2.0 * step_m), 1.0, -(hu_z - hd_z) / (2.0 * step_m)).normalized()
			var px := ux2 * rad_m
			var pz := vz2 * rad_m
			var col := Color(0.86, 0.70, 0.52).lerp(Color(0.98, 0.87, 0.70), clampf(hc / maxf(h_m, 0.5), 0.0, 1.0))
			V.append(Vector3(px, hc, pz))
			N.append(nrm)
			UV0.append(Vector2((px + rad_m) * 0.20, (pz + rad_m) * 0.20))
			C.append(col)

	var stride := n + 1
	for j3: int in n:
		for i3: int in n:
			var a := j3 * stride + i3
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])
	TbFlora._buf_to_surface(am, B, mat_sand)
	return am


static func build_kopje_tor_and_gnamma(rad_m: float, h_m: float, mat_granite: Material, mat_water: Material, seed_i: int) -> Node3D:
	## Exfoliated pink-grey granite Bornhardt kopje dome crowned by stacked balanced joint-block tors & a rain-catching gnamma rock pool!
	var root := Node3D.new()
	root.name = "GraniteKopjeTor"
	var dome_prof := [
		[0.0, 1.12],
		[0.24, 0.98],
		[0.54, 0.84],
		[0.78, 0.64],
		[0.92, 0.42],
		[1.0, 0.0],
	]
	var dome_mi := MeshInstance3D.new()
	dome_mi.mesh = _swept_profile_mesh(
		dome_prof, 14, rad_m, rad_m * 0.84, h_m * 0.62, 0.08,
		Color(0.68, 0.60, 0.56), Color(0.84, 0.75, 0.70), Color(0.84, 0.75, 0.70), 2.0,
		mat_granite, null, seed_i, 6, 0.05, 0.0
	)
	dome_mi.create_trimesh_collision()
	root.add_child(dome_mi)

	# Stacked balanced spheroidal corestone tors on crown
	var cur_y := h_m * 0.56
	for ti: int in 3:
		var tr := rad_m * (0.30 - float(ti) * 0.055)
		var th := h_m * (0.18 - float(ti) * 0.025)
		var tor_mi := MeshInstance3D.new()
		tor_mi.mesh = _swept_profile_mesh(
			[[0.0, 0.78], [0.22, 1.0], [0.76, 0.96], [0.95, 0.68], [1.0, 0.0]],
			10, tr, tr * 0.86, th, 0.09,
			Color(0.64, 0.56, 0.52), Color(0.86, 0.78, 0.72), Color(0.86, 0.78, 0.72), 2.0,
			mat_granite, null, seed_i + ti * 29 + 7
		)
		tor_mi.position = Vector3(sin(float(ti + seed_i)) * rad_m * 0.10, cur_y, cos(float(ti * 2 + seed_i)) * rad_m * 0.08)
		tor_mi.rotation.y = float(ti) * 1.1
		root.add_child(tor_mi)
		cur_y += th * 0.86

	# Summit gnamma rain-basin mirror pool nestled on shoulder slab
	var pool_cyl := CylinderMesh.new()
	pool_cyl.top_radius = rad_m * 0.22
	pool_cyl.bottom_radius = rad_m * 0.20
	pool_cyl.height = 0.14
	pool_cyl.material = mat_water
	var pool_mi := MeshInstance3D.new()
	pool_mi.name = "GnammaRockPool"
	pool_mi.mesh = pool_cyl
	pool_mi.position = Vector3(rad_m * 0.34, h_m * 0.44, -rad_m * 0.18)
	root.add_child(pool_mi)
	return root


static func build_salt_pressure_ridge(len_m: float, h_m: float, mat_halite: Material, seed_i: int) -> ArrayMesh:
	## Buckled polygonal halite salt-crust thrust ridge (`1.4-2.4 m` relief) on hypersaline sabkhas.
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	for sgn: float in [-1.0, 1.0]:
		var p0 := Vector3(-len_m * 0.5, -0.22, sgn * 1.35)
		var p1 := Vector3(len_m * 0.5, -0.22, sgn * 1.15)
		var apex0 := Vector3(-len_m * 0.44, h_m, sgn * 0.06)
		var apex1 := Vector3(len_m * 0.44, h_m * 0.88, -sgn * 0.06)
		TbFlora._add_tube(
			B,
			[p0.lerp(apex0, 0.05), (p0 + p1) * 0.5 * 0.3 + (apex0 + apex1) * 0.35, p1.lerp(apex1, 0.95)],
			[0.42, 0.52, 0.36],
			6, Color(0.84, 0.68, 0.62), Color(0.96, 0.92, 0.88), 4, 0.12, false
		)
	var _unused := seed_i
	TbFlora._buf_to_surface(am, B, mat_halite)
	return am


static func build_glacier_snout_portal(wid_m: float, h_m: float, mat_blue_ice: Material, mat_moraine: Material, seed_i: int) -> Node3D:
	## Thick-walled annular horseshoe 1K blue-ice valley-glacier terminus & scalloped ablation cave portal (`ebadlands/tundra`):
	## stitches inner scalloped dark-blue cave tunnel (`r_in`), outer snow-mantled glacier snout cliff (`r_out`), and the front
	## glacier cliff face (`z = 0`) into a single solid hollow glacier mass with a wide unobstructed dark-blue meltwater mouth!
	var root := Node3D.new()
	root.name = "GlacierSnoutAblationPortal"
	var B_ice := TbFlora._new_buf()
	var arch_segs := 20
	var depth_m := wid_m * 1.35
	var rings_z := 7
	var V: PackedVector3Array = B_ice["v"]
	var N: PackedVector3Array = B_ice["n"]
	var UV0: PackedVector2Array = B_ice["uv"]
	var C: PackedColorArray = B_ice["c"]
	var IDX: PackedInt32Array = B_ice["i"]

	var in_base := V.size()
	for rz: int in range(rings_z + 1):
		var tz := float(rz) / float(rings_z)
		var z_pos := -tz * depth_m
		var scale_in := lerpf(1.0, 0.22, pow(tz, 0.9))
		for sa: int in range(arch_segs + 1):
			var ta := float(sa) / float(arch_segs)
			var ang := ta * PI
			var scall := 1.0 + 0.07 * sin(ang * 11.0 + tz * 8.0) + 0.04 * cos(ang * 5.0 - tz * 6.0)
			var rx := cos(ang) * (wid_m * 0.42) * scale_in * scall
			var ry := sin(ang) * (h_m * 0.72) * scale_in * scall - 0.55
			var nrm := Vector3(-cos(ang), -sin(ang) * 0.85, 0.28).normalized()
			var col := Color(0.46, 0.78, 0.96).lerp(Color(0.03, 0.14, 0.34), clampf(tz * 1.15 + 0.18, 0.0, 1.0))
			V.append(Vector3(rx, ry, z_pos))
			N.append(nrm)
			UV0.append(Vector2(ta * 3.0, tz * 2.8))
			C.append(col)

	var out_base := V.size()
	for rz_o: int in range(rings_z + 1):
		var tz_o := float(rz_o) / float(rings_z)
		var z_out := -tz_o * (depth_m * 1.25)
		var widen := lerpf(1.0, 1.48, tz_o)
		var rise := lerpf(1.0, 1.42, tz_o)
		for sa_o: int in range(arch_segs + 1):
			var ta_o := float(sa_o) / float(arch_segs)
			var ang_o := ta_o * PI
			var crev := 1.0 + 0.06 * sin(ang_o * 7.0 + tz_o * 5.0)
			var rx_o := cos(ang_o) * (wid_m * 1.18) * widen * crev
			var skirt_drop := 5.5 * (1.0 - smoothstep(0.0, 0.35, sin(ang_o)))
			var ry_o := sin(ang_o) * (h_m * 1.28) * rise * crev - 1.35 - skirt_drop
			var nrm_o := Vector3(cos(ang_o) * 0.55, sin(ang_o) * 0.75, 0.36).normalized()
			var snow_t := clampf(pow(sin(ang_o), 0.75) * 0.75 + tz_o * 0.35, 0.0, 1.0)
			var col_o := Color(0.58, 0.82, 0.96).lerp(Color(0.95, 0.97, 1.0), snow_t)
			V.append(Vector3(rx_o, ry_o, z_out))
			N.append(nrm_o)
			UV0.append(Vector2(ta_o * 5.0, tz_o * 3.5))
			C.append(col_o)

	var stride := arch_segs + 1
	for rz2: int in rings_z:
		for sa2: int in arch_segs:
			# Inner cave vault (double-sided so zero culling seams)
			var ai := in_base + rz2 * stride + sa2
			var bi_i := ai + 1
			var ci := ai + stride
			var di := ci + 1
			IDX.append_array([ai, ci, bi_i, bi_i, ci, di, ai, bi_i, ci, bi_i, di, ci])
			# Outer glacier snout shell
			var ao := out_base + rz2 * stride + sa2
			var bo := ao + 1
			var co := ao + stride
			var do_i := co + 1
			IDX.append_array([ao, bo, co, bo, do_i, co, ao, co, bo, bo, co, do_i])

	# Stitch front glacier terminus cliff face (`rz == 0`) between `in_base` rim and `out_base` rim!
	var face_base := V.size()
	for sa_f: int in range(arch_segs + 1):
		var ta_f := float(sa_f) / float(arch_segs)
		var ang_f := ta_f * PI
		var p_in: Vector3 = V[in_base + sa_f]
		var p_out: Vector3 = V[out_base + sa_f]
		var c_in := Color(0.42, 0.76, 0.95)
		var c_out := Color(0.76, 0.90, 0.98).lerp(Color(0.96, 0.98, 1.0), sin(ang_f) * 0.75)
		var fn := Vector3(cos(ang_f) * 0.18, sin(ang_f) * 0.15, 0.96).normalized()
		V.append(p_in); N.append(fn); UV0.append(Vector2(ta_f * 4.0, 0.0)); C.append(c_in)
		V.append(p_out); N.append(fn); UV0.append(Vector2(ta_f * 4.0, 1.6)); C.append(c_out)
	for sa_f2: int in arch_segs:
		var f0 := face_base + sa_f2 * 2
		IDX.append_array([f0, f0 + 1, f0 + 2, f0 + 2, f0 + 1, f0 + 3, f0, f0 + 2, f0 + 1, f0 + 2, f0 + 3, f0 + 1])

	# Close dark subglacial rear throat cap at `rz == rings_z` so zero sky leaks through the back of the ice cave!
	var rear_ctr_idx := V.size()
	var rear_z := -depth_m * 1.02
	V.append(Vector3(0.0, h_m * 0.06, rear_z))
	N.append(Vector3(0.0, 0.0, 1.0))
	UV0.append(Vector2(0.5, 0.5))
	C.append(Color(0.015, 0.05, 0.12))
	var rear_ring := in_base + rings_z * stride
	for sa_r: int in arch_segs:
		IDX.append_array([rear_ctr_idx, rear_ring + sa_r, rear_ring + sa_r + 1, rear_ctr_idx, rear_ring + sa_r + 1, rear_ring + sa_r])

	var ice_am := ArrayMesh.new()
	TbFlora._buf_to_surface(ice_am, B_ice, mat_blue_ice)
	var portal_mi := MeshInstance3D.new()
	portal_mi.mesh = ice_am
	root.add_child(portal_mi)
	return root


static func build_glacier_snowfield_apron(
	sampler: RefCounted,
	cx: float,
	cz: float,
	rx: float,
	rz: float,
	mat_snow: Material
) -> MeshInstance3D:
	## Terrain-conforming wind-drifted firn snowfield apron surrounding the valley-glacier terminus
	## (`ebadlands/tundra`), feathering smoothly below terrain at its moraine perimeter so zero floating rim exists.
	var B := TbFlora._new_buf()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var segs := 30
	for iz: int in range(segs + 1):
		var fz := float(iz) / float(segs) * 2.0 - 1.0
		var wz := cz + fz * rz
		for ix: int in range(segs + 1):
			var fx := float(ix) / float(segs) * 2.0 - 1.0
			var wx := cx + fx * rx
			# Asymmetric glacier tongue: extends broadly uphill (+X) and tapers cleanly at the western moraine toe (-X)
			var ex_norm := fx / (0.82 if fx < 0.0 else 1.18)
			var u := sqrt(ex_norm * ex_norm + fz * fz)
			var warp := 0.08 * sin(wx * 0.09 + wz * 0.07) + 0.05 * cos(wx * 0.17 - wz * 0.13)
			var u_eff := clampf(u + warp, 0.0, 1.25)
			var gh := float(sampler.call("terrain_h", wx, wz))
			var sastrugi := 0.09 * sin(wx * 0.24 + wz * 0.16) + 0.05 * cos(wx * 0.41 - wz * 0.29)
			var lift := lerpf(0.22 + sastrugi, -0.55, smoothstep(0.74, 1.02, u_eff))
			var wy := gh + lift
			var h_px := float(sampler.call("terrain_h", wx + 1.5, wz))
			var h_nx := float(sampler.call("terrain_h", wx - 1.5, wz))
			var h_pz := float(sampler.call("terrain_h", wx, wz + 1.5))
			var h_nz := float(sampler.call("terrain_h", wx, wz - 1.5))
			var nrm := Vector3(h_nx - h_px, 3.0, h_nz - h_pz).normalized()
			var firn_blue := smoothstep(0.55, 0.0, u_eff) * 0.18
			var col := Color(0.95, 0.97, 1.0).lerp(Color(0.78, 0.90, 0.98), firn_blue)
			V.append(Vector3(wx - cx, wy, wz - cz))
			N.append(nrm)
			UV0.append(Vector2((fx + 1.0) * 6.0, (fz + 1.0) * 6.0))
			C.append(col)
	var stride := segs + 1
	for iz2: int in segs:
		for ix2: int in segs:
			var a := iz2 * stride + ix2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])
	var am := ArrayMesh.new()
	TbFlora._buf_to_surface(am, B, mat_snow)
	var mi := MeshInstance3D.new()
	mi.name = "GlacierSnowfieldApron"
	mi.mesh = am
	mi.position = Vector3(cx, 0.0, cz)
	return mi


# ==============================================================================
# 2. 3-TIER NEAR / MID / FAR ANTI-MONOTONY GEOLOGICAL LANDFORM POPULATOR
# ==============================================================================

static func populate_3tier_relief(
	parent: Node3D,
	sampler: RefCounted,
	biome_id: String,
	station_id: String,
	mats: Dictionary,
	exclusions: Array,
	stats: Dictionary
) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	# Choose primary Near, Mid, and Far geological meshes per biome & station!
	var near_mesh: ArrayMesh = null
	var mid_mesh: ArrayMesh = null
	var far_mesh: ArrayMesh = null
	var near_n := 18
	var mid_n := 22
	var far_n := 16
	var near_sink := 0.45
	var mid_sink := 1.4
	var far_sink := 3.5
	var align_wind := false
	var wind_yaw := atan2(0.34, 0.94)

	if biome_id == "bowl-sedesert":
		match station_id:
			"erg-kaluts":
				near_mesh = build_barchan_dune(44.0, 6.8, mats["dune_sand"], 7101)
				mid_mesh = build_kalut_yardang(96.0, 26.0, 21.0, mats["kalut_silt"], 7102)
				far_mesh = build_star_dune(135.0, 32.0, mats["dune_sand"], 7103)
				near_n = 16; mid_n = 26; far_n = 18; align_wind = true
			"jabal-solta":
				near_mesh = build_salt_pressure_ridge(14.0, 1.65, mats["halite_crust"], 7111)
				mid_mesh = build_kalut_yardang(88.0, 24.0, 19.0, mats["kalut_silt"], 7112)
				far_mesh = build_stepped_mesa_butte(115.0, 68.0, mats["red_sandstone"], mats["desert_reg"], 7113)
				near_n = 22; mid_n = 24; far_n = 14; align_wind = true; near_sink = 0.22
			"bowl":
				near_mesh = build_salt_pressure_ridge(13.0, 1.55, mats["halite_crust"], 7121)
				mid_mesh = build_kalut_yardang(92.0, 24.0, 18.0, mats["kalut_silt"], 7122)
				far_mesh = build_stepped_mesa_butte(130.0, 82.0, mats["red_sandstone"], mats["kalut_silt"], 7123)
				near_n = 24; mid_n = 18; far_n = 14; near_sink = 0.20
			"oasis", "abyss-cataract":
				near_mesh = build_toadstool_hoodoo(7.5, 1.4, 2.6, mats["chinle_marl"], mats["varnish_cap"], 7131)
				mid_mesh = build_stepped_mesa_butte(78.0, 52.0, mats["red_sandstone"], mats["desert_reg"], 7132)
				far_mesh = build_stepped_mesa_butte(165.0, 118.0, mats["red_sandstone"], mats["desert_reg"], 7133)
				near_n = 14; mid_n = 16; far_n = 16
			_: # steppe, parabola-apron, mantis
				near_mesh = build_toadstool_hoodoo(6.2, 1.3, 2.3, mats["red_sandstone"], mats["varnish_cap"], 7141)
				mid_mesh = build_slickrock_dome(46.0, 24.0, mats["granite_tor"], 7142)
				far_mesh = build_stepped_mesa_butte(140.0, 86.0, mats["red_sandstone"], mats["desert_reg"], 7143)
				near_n = 12; mid_n = 16; far_n = 14
	elif biome_id == "ebadlands":
		match station_id:
			"hoodoos":
				near_mesh = build_toadstool_hoodoo(7.8, 1.35, 2.75, mats["chinle_marl"], mats["varnish_cap"], 7201)
				mid_mesh = build_toadstool_hoodoo(16.5, 3.2, 5.8, mats["chinle_marl"], mats["varnish_cap"], 7202)
				far_mesh = build_stepped_mesa_butte(145.0, 96.0, mats["navajo_sandstone"], mats["chinle_marl"], 7203)
				near_n = 28; mid_n = 24; far_n = 16
			"waste":
				near_mesh = build_danakil_sulfur_chimney(4.4, 0.95, mats["sulfur_crust"], mats["halite_crust"], 7211)
				mid_mesh = build_toadstool_hoodoo(14.0, 2.8, 4.9, mats["chinle_marl"], mats["varnish_cap"], 7212)
				far_mesh = build_stepped_mesa_butte(150.0, 105.0, mats["navajo_sandstone"], mats["chinle_marl"], 7213)
				near_n = 20; mid_n = 22; far_n = 16; near_sink = 0.28
			"slot-escarpment", "canyons":
				near_mesh = build_toadstool_hoodoo(6.8, 1.25, 2.4, mats["navajo_sandstone"], mats["varnish_cap"], 7221)
				mid_mesh = build_slickrock_dome(42.0, 26.0, mats["navajo_sandstone"], 7222)
				far_mesh = build_stepped_mesa_butte(160.0, 124.0, mats["navajo_sandstone"], mats["desert_reg"], 7223)
				near_n = 16; mid_n = 20; far_n = 16
			_: # montane, tundra
				near_mesh = build_slickrock_dome(5.2, 3.4, mats["granite_tor"], 7231)
				mid_mesh = build_slickrock_dome(34.0, 21.0, mats["granite_tor"], 7232)
				far_mesh = build_stepped_mesa_butte(155.0, 115.0, mats["granite_tor"], mats["granite_tor"], 7233)
				near_n = 16; mid_n = 16; far_n = 14
	elif biome_id == "eastabyss":
		match station_id:
			"savanna-belt":
				near_mesh = build_clay_ant_spire_mound(8.6, 2.35, mats["chinle_marl"], 7301)
				mid_mesh = build_clay_ant_spire_mound(12.4, 3.2, mats["chinle_marl"], 7302)
				far_mesh = build_stepped_mesa_butte(175.0, 145.0, mats["red_sandstone"], mats["desert_reg"], 7303)
				near_n = 24; mid_n = 22; far_n = 16; near_sink = 0.35
			"delta-sabkha":
				near_mesh = build_danakil_sulfur_chimney(3.6, 0.85, mats["halite_crust"], mats["sulfur_crust"], 7311)
				mid_mesh = build_salt_pressure_ridge(22.0, 2.1, mats["halite_crust"], 7312)
				far_mesh = build_stepped_mesa_butte(180.0, 160.0, mats["red_sandstone"], mats["kalut_silt"], 7313)
				near_n = 16; mid_n = 22; far_n = 16; near_sink = 0.25
			"lakes":
				near_mesh = build_salt_pressure_ridge(15.0, 1.7, mats["halite_crust"], 7321)
				mid_mesh = build_kalut_yardang(72.0, 20.0, 14.0, mats["halite_crust"], 7322)
				far_mesh = build_stepped_mesa_butte(170.0, 135.0, mats["red_sandstone"], mats["kalut_silt"], 7323)
				near_n = 22; mid_n = 18; far_n = 14; near_sink = 0.22
			_: # chasm, bench
				near_mesh = build_slickrock_dome(7.5, 5.2, mats["red_sandstone"], 7331)
				mid_mesh = build_stepped_mesa_butte(72.0, 56.0, mats["red_sandstone"], mats["desert_reg"], 7332)
				far_mesh = build_stepped_mesa_butte(190.0, 175.0, mats["red_sandstone"], mats["desert_reg"], 7333)
				near_n = 14; mid_n = 18; far_n = 18

	var tier_specs := [
		["NearRelief_MM", near_mesh, near_n, 38.0, 245.0, 4.5, near_sink, "near_landforms", 9101],
		["MidRelief_MM", mid_mesh, mid_n, 260.0, 960.0, 16.0, mid_sink, "mid_landforms", 9202],
		["FarRelief_MM", far_mesh, far_n, 980.0, 2150.0, 42.0, far_sink, "far_landforms", 9303],
	]

	for ts: Array in tier_specs:
		var t_name := String(ts[0])
		var t_mesh: ArrayMesh = ts[1]
		var want_n := int(ts[2])
		var r_min := float(ts[3])
		var r_max := float(ts[4])
		var foot_r := float(ts[5])
		var sink_m := float(ts[6])
		var stat_k := String(ts[7])
		var salt_i := int(ts[8])
		if t_mesh == null or want_n <= 0:
			continue
		var xforms: Array[Transform3D] = []
		var tries := want_n * 5
		for k: int in tries:
			if xforms.size() >= want_n:
				break
			var h0 := KRand._hash3(salt_i, k, station_id.hash() & 0xffff, biome_id.hash() & 0xffff)
			var ang := KRand.unit(h0) * TAU
			var rad := lerpf(r_min, r_max, sqrt(KRand.unit(KRand.mix32(h0 + 3))))
			var wx := cx + cos(ang) * rad
			var wz := cz + sin(ang) * rad
			# Keep the eastern valley-glacier snowfield on `ebadlands/tundra` free of warm rock tors
			if biome_id == "ebadlands" and station_id == "tundra" and wx > 872.0:
				continue
			var blocked := false
			for ex_v: Vector3 in exclusions:
				if Vector2(wx - ex_v.x, wz - ex_v.y).length() < (ex_v.z + foot_r):
					blocked = true
					break
			if blocked:
				continue
			var min_y := _min_perim_y(sampler, wx, wz, foot_r)
			var max_w := _max_perim_water(sampler, wx, wz, foot_r)
			if min_y <= max_w + 0.45:
				continue
			var sc := lerpf(0.76, 1.28, KRand.unit(KRand.mix32(h0 + 7)))
			var yaw := (wind_yaw + (KRand.unit(KRand.mix32(h0 + 11)) - 0.5) * 0.22) if align_wind else (KRand.unit(KRand.mix32(h0 + 11)) * TAU)
			var bas := Basis(Vector3.UP, yaw).scaled(Vector3(sc, lerpf(0.82, 1.22, KRand.unit(KRand.mix32(h0 + 13))), sc))
			xforms.append(Transform3D(bas, Vector3(wx, min_y - sink_m, wz)))
		if not xforms.is_empty():
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = t_mesh
			mm.instance_count = xforms.size()
			for xi: int in xforms.size():
				mm.set_instance_transform(xi, xforms[xi])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = t_name
			mmi.multimesh = mm
			parent.add_child(mmi)
			stats[stat_k] = int(stats.get(stat_k, 0)) + xforms.size()


# ==============================================================================
# 3. INSOLATION-COUPLED HEAT SHIMMER & INFERIOR MIRAGE (`KratorShimmerFx`)
# ==============================================================================

static func create_station_shimmer(
	parent: Node3D,
	cam: Camera3D,
	sun: DirectionalLight3D,
	sampler: RefCounted,
	biome_id: String,
	station_id: String,
	hot_vents: Array
) -> Node3D:
	if cam == null or sampler == null:
		return null
	# Cold alpine/montane stations have zero desert heat shimmer
	if biome_id == "ebadlands" and station_id in ["montane", "tundra"]:
		return null

	var sh: Node3D = ShimmerScript.new()
	sh.name = "AridEastShimmerFx"
	sh.call("bind", cam, null, sun, null)

	var bx: Vector4 = sampler.get("core_box")
	var pad := 220.0
	var x0 := bx.x - pad
	var z0 := bx.y - pad
	var span_x := (bx.z - bx.x) + pad * 2.0
	var span_z := (bx.w - bx.y) + pad * 2.0
	var nx := 48
	var nz := 48
	var cell := maxf(span_x / float(nx - 1), span_z / float(nz - 1))

	var base_t := 41.0
	var scale_k := 0.85
	if biome_id == "bowl-sedesert":
		if station_id in ["bowl", "jabal-solta", "erg-kaluts"]:
			base_t = 47.0
			scale_k = 1.08
		elif station_id == "mantis":
			base_t = 31.0
			scale_k = 0.35
		else:
			base_t = 40.0
			scale_k = 0.78
	elif biome_id == "ebadlands":
		base_t = 43.0 if station_id in ["waste", "hoodoos", "slot-escarpment"] else 35.0
		scale_k = 0.92 if station_id in ["waste", "hoodoos", "slot-escarpment"] else 0.48
	elif biome_id == "eastabyss":
		if station_id in ["lakes", "delta-sabkha"]:
			base_t = 45.0
			scale_k = 1.02
		elif station_id == "savanna-belt":
			base_t = 41.0
			scale_k = 0.82
		elif station_id == "bench":
			base_t = 37.0
			scale_k = 0.65
		else: # chasm dense coal-swamp canopy
			base_t = 29.0
			scale_k = 0.28

	var temps := PackedFloat32Array()
	temps.resize(nx * nz)
	for j: int in nz:
		var wz := z0 + float(j) * cell
		for i: int in nx:
			var wx := x0 + float(i) * cell
			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			var t_c := base_t
			# Suppress mirage/boil over open cool water
			if gh <= wh + 0.20:
				t_c -= 24.0
			else:
				# Flat sun-baked pans & south/west-facing slopes heat strongly
				var gx := (float(sampler.call("terrain_h", wx + 4.0, wz)) - float(sampler.call("terrain_h", wx - 4.0, wz))) / 8.0
				var gz := (float(sampler.call("terrain_h", wx, wz + 4.0)) - float(sampler.call("terrain_h", wx, wz - 4.0))) / 8.0
				var flat_bonus := clampf(1.0 - sqrt(gx * gx + gz * gz) * 2.2, 0.0, 1.0) * 7.5
				t_c += flat_bonus
			# Local geothermal hot-brine / Danakil acid-vent thermal spikes (68-92 degC)
			for hv: Vector3 in hot_vents:
				var d_v := Vector2(wx - hv.x, wz - hv.y).length()
				if d_v < hv.z * 2.5:
					t_c += 34.0 * (1.0 - smoothstep(0.0, hv.z * 2.5, d_v))
			temps[j * nx + i] = t_c

	sh.set("master_scale", scale_k)
	parent.add_child(sh)
	sh.call("set_thermal_field", {"x0": x0, "z0": z0, "cell": cell, "nx": nx, "nz": nz, "T": temps}, 27.0, 68.0)
	return sh


# ==============================================================================
# 4. DYNAMIC 3D SWIRLING SAND / SALT DEVILS & BLOWN-SAND SALTATION
# ==============================================================================

static func _build_funnel_cylinder(r_bot: float, r_top: float, height_m: float, radial_segs: int = 24, height_rings: int = 18) -> ArrayMesh:
	## Open-ended tapered vortex funnel mesh with bottom exactly at `y = 0.0` (so vertex shader S-bend pins the foot to ground!).
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	for j: int in range(height_rings + 1):
		var vf := float(j) / float(height_rings)
		var y := vf * height_m
		# Slight hourglass pinch just above the ground scouring collar, flaring gracefully aloft
		var flare := pow(vf, 0.76)
		var pinch := 1.0 - 0.16 * sin(clampf(vf * 4.5, 0.0, 1.0) * PI)
		var rad := lerpf(r_bot, r_top, flare) * pinch
		for i: int in range(radial_segs + 1):
			var uf := float(i) / float(radial_segs)
			var ang := uf * TAU
			var nrm := Vector3(cos(ang), 0.08, sin(ang)).normalized()
			V.append(Vector3(cos(ang) * rad, y, sin(ang) * rad))
			N.append(nrm)
			UV0.append(Vector2(uf, vf))
			C.append(Color.WHITE)
	var stride := radial_segs + 1
	for j2: int in height_rings:
		for i2: int in radial_segs:
			var a := j2 * stride + i2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, c, b, b, c, d])
	TbFlora._buf_to_surface(am, B, null)
	return am


static func spawn_station_sand_devils(
	parent: Node3D,
	sampler: RefCounted,
	biome_id: String,
	station_id: String,
	exclusions: Array
) -> Array:
	## Spawns 2-4 deterministic wandering 3D helical sand/salt devils on hot arid stations
	## (`erg-kaluts`, `jabal-solta`, `bowl`, `oasis`, `parabola-apron`, `steppe`, `hoodoos`, `waste`, `slot-escarpment`,
	## `lakes`, `delta-sabkha`, `savanna-belt`). Returns records for frame-by-frame insolation & terrain advection!
	var out: Array = []
	var count := 0
	var dust_col := Color(0.82, 0.65, 0.46, 0.44)
	if biome_id == "bowl-sedesert":
		if station_id == "erg-kaluts":
			count = 4
			dust_col = Color(0.85, 0.67, 0.47, 0.48)
		elif station_id in ["jabal-solta", "bowl"]:
			count = 3
			dust_col = Color(0.88, 0.78, 0.68, 0.42)
		elif station_id in ["parabola-apron", "steppe", "oasis"]:
			count = 2
			dust_col = Color(0.80, 0.60, 0.42, 0.38)
	elif biome_id == "ebadlands":
		if station_id in ["hoodoos", "waste", "slot-escarpment"]:
			count = 3 if station_id == "hoodoos" else 2
			dust_col = Color(0.78, 0.55, 0.42, 0.42)
	elif biome_id == "eastabyss":
		if station_id in ["lakes", "delta-sabkha"]:
			count = 3
			dust_col = Color(0.86, 0.76, 0.72, 0.42) # pale rose-halite & gypsum dust!
		elif station_id in ["savanna-belt", "bench"]:
			count = 2
			dust_col = Color(0.80, 0.66, 0.48, 0.36)

	if count <= 0:
		return out

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	for di: int in count:
		# Find a flat, dry home center inside the walkable station view!
		var home := Vector2(cx, cz)
		var found := false
		for attempt: int in 95:
			var h0 := KRand._hash3(8841 + di * 53, attempt, station_id.hash() & 0xffff, 17)
			var tx := 0.0
			var tz := 0.0
			if attempt < 36:
				var ang := (float(di) / float(count)) * TAU + (KRand.unit(h0) - 0.5) * 1.6
				var rad := lerpf(38.0, 195.0, KRand.unit(KRand.mix32(h0 + 5)))
				tx = clampf(cx + cos(ang) * rad, bx.x + 30.0, bx.z - 30.0)
				tz = clampf(cz + sin(ang) * rad, bx.y + 30.0, bx.w - 30.0)
			else:
				tx = lerpf(bx.x + 30.0, bx.z - 30.0, KRand.unit(h0))
				tz = lerpf(bx.y + 30.0, bx.w - 30.0, KRand.unit(KRand.mix32(h0 + 5)))
			var gh := float(sampler.call("terrain_h", tx, tz))
			var wh := float(sampler.call("water_h", tx, tz))
			if gh <= wh + 0.45:
				continue
			var sx := absf(float(sampler.call("terrain_h", tx + 8.0, tz)) - float(sampler.call("terrain_h", tx - 8.0, tz))) / 16.0
			var sz := absf(float(sampler.call("terrain_h", tx, tz + 8.0)) - float(sampler.call("terrain_h", tx, tz - 8.0))) / 16.0
			if sx + sz > 0.30:
				continue
			var hit_excl := false
			for ex_v: Vector3 in exclusions:
				if Vector2(tx - ex_v.x, tz - ex_v.y).length() < ex_v.z + 8.0:
					hit_excl = true
					break
			if hit_excl:
				continue
			home = Vector2(tx, tz)
			found = true
			break
		if not found:
			continue

		var h_m := lerpf(24.0, 44.0, float(di % 3) * 0.5)
		var r_bot := lerpf(1.25, 2.05, float(di % 2))
		var r_top := lerpf(4.8, 8.2, float(di % 3) * 0.5)

		var root := Node3D.new()
		root.name = "SandDevil_%d" % di
		var gy0 := float(sampler.call("terrain_h", home.x, home.y))
		root.position = Vector3(home.x, gy0 - 0.15, home.y)

		# 1. Outer Translucent Helical Dust Funnel
		var outer_mat := ShaderMaterial.new()
		outer_mat.shader = FUNNEL_SHADER
		outer_mat.render_priority = 8
		outer_mat.set_shader_parameter("dust_color", dust_col)
		outer_mat.set_shader_parameter("funnel_height", h_m)
		outer_mat.set_shader_parameter("spin_speed", 4.2 + float(di) * 0.65)
		outer_mat.set_shader_parameter("wind_lean", Vector2(2.4 + float(di) * 0.6, 1.5))
		outer_mat.set_shader_parameter("phase_seed", float(di) * 0.37)
		outer_mat.set_shader_parameter("day_insol", 1.0)
		var outer_mi := MeshInstance3D.new()
		outer_mi.name = "OuterHelicalFunnel"
		outer_mi.mesh = _build_funnel_cylinder(r_bot, r_top, h_m, 24, 18)
		outer_mi.material_override = outer_mat
		outer_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(outer_mi)

		# 2. Inner Dense Vortex Core
		var inner_mat := ShaderMaterial.new()
		inner_mat.shader = FUNNEL_SHADER
		inner_mat.render_priority = 7
		var core_col := Color(dust_col.r * 0.94, dust_col.g * 0.92, dust_col.b * 0.90, minf(0.56, dust_col.a * 1.25))
		inner_mat.set_shader_parameter("dust_color", core_col)
		inner_mat.set_shader_parameter("funnel_height", h_m * 0.86)
		inner_mat.set_shader_parameter("spin_speed", -(5.6 + float(di) * 0.7))
		inner_mat.set_shader_parameter("wind_lean", Vector2(2.4 + float(di) * 0.6, 1.5) * 0.86)
		inner_mat.set_shader_parameter("phase_seed", float(di) * 0.37 + 0.5)
		inner_mat.set_shader_parameter("day_insol", 1.0)
		var inner_mi := MeshInstance3D.new()
		inner_mi.name = "InnerVortexCore"
		inner_mi.mesh = _build_funnel_cylinder(r_bot * 0.52, r_top * 0.46, h_m * 0.86, 18, 14)
		inner_mi.material_override = inner_mat
		inner_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(inner_mi)

		# 3. Basal Spinning Saltation Scour Collar (`GPUParticles3D` + `saltation.gdshader`)
		var gp := GPUParticles3D.new()
		gp.name = "BasalSaltationScour"
		gp.amount = 64
		gp.lifetime = 1.15
		gp.preprocess = 1.15
		gp.local_coords = true
		gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gp.visibility_aabb = AABB(Vector3(-14.0, -2.0, -14.0), Vector3(28.0, 22.0, 28.0))
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
		pm.emission_ring_axis = Vector3.UP
		pm.emission_ring_height = 0.8
		pm.emission_ring_radius = r_bot * 2.1
		pm.emission_ring_inner_radius = r_bot * 0.45
		pm.direction = Vector3(0.0, 1.0, 0.0)
		pm.spread = 22.0
		pm.initial_velocity_min = 2.4
		pm.initial_velocity_max = 5.6
		pm.gravity = Vector3(0.3, 1.4, 0.2)
		pm.orbit_velocity_min = 1.1
		pm.orbit_velocity_max = 1.8
		pm.radial_velocity_min = 0.4
		pm.radial_velocity_max = 1.4
		gp.process_material = pm
		var sq := QuadMesh.new()
		sq.size = Vector2(2.6, 2.6)
		var salt_m := ShaderMaterial.new()
		salt_m.shader = SALT_SHADER
		salt_m.set_shader_parameter("is_streak", false)
		salt_m.set_shader_parameter("billboard_kind", 2)
		salt_m.set_shader_parameter("mie_gain", 0.50)
		salt_m.set_shader_parameter("base_tint", Vector4(dust_col.r, dust_col.g, dust_col.b, 0.30))
		sq.material = salt_m
		gp.draw_pass_1 = sq
		gp.position = Vector3(0.0, 0.35, 0.0)
		gp.emitting = true
		root.add_child(gp)

		parent.add_child(root)
		out.append({
			"root": root,
			"outer_mat": outer_mat,
			"inner_mat": inner_mat,
			"salt_mat": salt_m,
			"particles": gp,
			"home": home,
			"base_tint": dust_col,
			"phase": float(di) * 2.09,
			"orbit_r": 16.0 + float(di) * 6.5,
			"speed": 0.14 + float(di) * 0.04,
		})
	return out


static func tick_sand_devils(devils: Array, sampler: RefCounted, sun: DirectionalLight3D, hour: float, clock_t: float) -> void:
	if devils.is_empty() or sampler == null:
		return
	var sun_dir := Vector3(-0.4, 0.55, -0.65)
	var sun_sin := sin( clampf((hour - 6.0) / 12.0, 0.0, 1.0) * PI )
	if sun != null and is_instance_valid(sun):
		sun_dir = sun.global_transform.basis.z.normalized()
		sun_sin = sun_dir.y
	# Strictly zero at night / deep dusk (`sun_sin <= 0.04`) so sand devils NEVER glow or silhouette against night sky!
	var day_insol := smoothstep(0.04, 0.34, sun_sin)
	var active := day_insol > 0.02

	for rec: Dictionary in devils:
		var root: Node3D = rec["root"]
		if root == null or not is_instance_valid(root):
			continue
		root.visible = active
		var gp: GPUParticles3D = rec["particles"]
		gp.emitting = active
		if not active:
			continue
		var home: Vector2 = rec["home"]
		var ph := float(rec["phase"]) + clock_t * float(rec["speed"])
		var orb := float(rec["orbit_r"])
		var wx := home.x + cos(ph) * orb + sin(ph * 0.53) * (orb * 0.45)
		var wz := home.y + sin(ph * 0.81) * orb
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		var dry_fade := clampf((gh - wh - 0.35) / 0.85, 0.0, 1.0)
		var eff_insol := day_insol * dry_fade
		root.position = Vector3(wx, gh - 0.15, wz)

		var om: ShaderMaterial = rec["outer_mat"]
		var im: ShaderMaterial = rec["inner_mat"]
		var sm: ShaderMaterial = rec["salt_mat"]
		var bt: Color = rec["base_tint"]
		om.set_shader_parameter("sun_dir", sun_dir)
		om.set_shader_parameter("day_insol", eff_insol)
		im.set_shader_parameter("sun_dir", sun_dir)
		im.set_shader_parameter("day_insol", eff_insol)
		# Multiply saltation unshaded RGB & alpha by eff_insol so night/wet falls cleanly to 0.0!
		sm.set_shader_parameter("base_tint", Vector4(bt.r * eff_insol, bt.g * eff_insol, bt.b * eff_insol, 0.30 * eff_insol))
