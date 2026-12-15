# Thread-safe Terrain, Water, Ground-Color & Canopy Sampler for Biome Testbed (`godot/krator/biome_testbed_sampler.gd`).
# Evaluates exact triangle-plane height matching `KData._grid` on the core station tile and seamlessly transitions to
# `far_terrain.json` out to +-2.24 km, so grass, understory, multi-stage tree cohorts, boulders, and the walker never
# float or sink.
extends RefCounted

var biome_id := ""
var station_id := ""
var stand_mode := "open"
var tree_guild := "broadleaf"
var grass_density := 0.5
var understory_density := 0.5
# the landform pass's outcrop multiplier (krator/biome_testbed_landforms.gd); a station may set it (ehighlands: its pages draw no crags)
var outcrop_density := 1.0
var landform_kind := "tor"
var grass_tint := Vector3(0.36, 0.54, 0.26)

# Core grid
var c_x0 := -240.0
var c_z0 := -240.0
var c_step := 4.0
var c_nx := 0
var c_nz := 0
var c_h := PackedFloat32Array()
var c_w := PackedFloat32Array()
var c_col := PackedFloat32Array()
var c_base_col := Vector3(0.28, 0.26, 0.20)
var core_box := Vector4(-240.0, -240.0, 240.0, 240.0)

# Far grid
var f_x0 := -2240.0
var f_z0 := -2240.0
var f_step := 32.0
var f_nx := 0
var f_nz := 0
var f_h := PackedFloat32Array()
var f_w := PackedFloat32Array()
var f_col_u8 := PackedByteArray()

# Exported tree / tall-flora crown footprints: (x, z, radius)
var existing_crowns := PackedVector3Array()
var exported_tree_count := 0
var has_exported_canopy := false
var exported_leaf_tint := Color(0.38, 0.56, 0.30, 1.0)


func setup(biome_rec: Dictionary, station_rec: Dictionary, world_root: Node3D, world_json_path: String, far_json_path: String) -> void:
	biome_id = str(biome_rec.get("id", ""))
	station_id = str(station_rec.get("id", ""))
	stand_mode = str(station_rec.get("stand_mode", "open"))
	tree_guild = str(station_rec.get("tree_guild", "broadleaf"))
	grass_density = float(station_rec.get("grass_density", 0.5))
	understory_density = float(station_rec.get("understory_density", 0.5))
	outcrop_density = float(station_rec.get("outcrop_density", 1.0))
	landform_kind = str(station_rec.get("landform", "tor"))

	var sky_p: Dictionary = biome_rec.get("sky_preset", {}) if biome_rec.get("sky_preset") is Dictionary else {}
	var gt: Array = sky_p.get("grass_tint", [0.36, 0.54, 0.26]) if sky_p.get("grass_tint") is Array else [0.36, 0.54, 0.26]
	if gt.size() >= 3:
		grass_tint = Vector3(float(gt[0]), float(gt[1]), float(gt[2]))

	var bx: Array = station_rec.get("box", [-240.0, -240.0, 240.0, 240.0])
	if bx.size() >= 4:
		core_box = Vector4(float(bx[0]), float(bx[1]), float(bx[2]), float(bx[3]))

	# 1. Load core terrain + water + stage ground colors from world_root / world.json
	c_nx = 0; c_nz = 0
	c_h = PackedFloat32Array()
	c_w = PackedFloat32Array()
	c_col = PackedFloat32Array()
	var d: Variant = KData.read_json(world_json_path)
	if d is Dictionary:
		var wd: Dictionary = d
		var org := [0.0, 0.0, 0.0]
		if wd.get("origin") is Array and (wd["origin"] as Array).size() == 3:
			org = [float(wd["origin"][0]), float(wd["origin"][1]), float(wd["origin"][2])]
		var t_sec: Variant = wd.get("terrain")
		if t_sec is Dictionary and (t_sec as Dictionary).get("grid") is Dictionary:
			var g: Dictionary = (t_sec as Dictionary)["grid"]
			c_nx = int(g.get("nx", 0))
			c_nz = int(g.get("nz", 0))
			c_step = float(g.get("step", 4.0))
			c_x0 = float(g.get("x0", core_box.x)) - org[0]
			c_z0 = float(g.get("z0", core_box.y)) - org[2]
			if g.get("heights") is Dictionary:
				c_h = KData.floats(g["heights"])
				if org[1] != 0.0:
					for idx: int in c_h.size():
						c_h[idx] -= org[1]
			if g.get("water") is Dictionary and (g["water"] as Dictionary).get("type") == "Float32Array":
				c_w = KData.floats(g["water"])
				if org[1] != 0.0:
					for idx: int in c_w.size():
						c_w[idx] -= org[1]
		elif world_root != null and world_root.has_meta("ground"):
			# Fallback for KField terrain: sample KField or Terrain mesh grid meta
			var gn: Node3D = world_root.get_meta("ground") as Node3D
			var t_mi: MeshInstance3D = gn as MeshInstance3D if gn is MeshInstance3D else (gn.get_node_or_null("Terrain") as MeshInstance3D if gn != null else null)
			if t_mi != null and t_mi.has_meta("grid"):
				var gm: Dictionary = t_mi.get_meta("grid")
				c_nx = int(gm.get("nx", 0))
				c_nz = int(gm.get("nz", 0))
				c_step = float(gm.get("step", 4.0))
				c_x0 = float(gm.get("x0", core_box.x))
				c_z0 = float(gm.get("z0", core_box.y))
				c_h = gm.get("h", PackedFloat32Array())

		# Stage ground color
		if wd.get("stage") is Dictionary and (wd["stage"] as Dictionary).get("ground") is Dictionary:
			var sg: Dictionary = (wd["stage"] as Dictionary)["ground"]
			if sg.get("material") is Dictionary:
				var mc := KData.colour((sg["material"] as Dictionary).get("colour", "#ffffff"), false)
				c_base_col = Vector3(mc.r, mc.g, mc.b)
			if sg.get("colour") is Dictionary:
				c_col = KData.floats(sg["colour"])

		# Also rasterize any `KratorWater` 3D meshes (`World/Water` or `World/PageFrame/Water`) into `c_w` so river ribbons &
		# streams suppress in-channel grass, understory shrubs, and trees with 100% accuracy!
		if world_root != null and c_nx > 0 and c_nz > 0:
			var w_nodes: Array[Node] = []
			var wn1 := world_root.get_node_or_null("Water")
			if wn1 != null:
				w_nodes.append(wn1)
			var pf := world_root.get_node_or_null("PageFrame")
			if pf != null and pf.get_node_or_null("Water") != null:
				w_nodes.append(pf.get_node("Water"))
			if not w_nodes.is_empty():
				if c_w.size() < c_nx * c_nz:
					c_w.resize(c_nx * c_nz)
					c_w.fill(-1e9)
				for wn_root: Node in w_nodes:
					_rasterize_water_node(wn_root, Transform3D.IDENTITY)

	# 2. Load far_terrain.json
	f_nx = 0; f_nz = 0
	f_h = PackedFloat32Array()
	f_w = PackedFloat32Array()
	f_col_u8 = PackedByteArray()
	if far_json_path != "" and FileAccess.file_exists(far_json_path):
		var fd_v: Variant = KData.read_json(far_json_path)
		if fd_v is Dictionary:
			var fd: Dictionary = fd_v
			f_nx = int(fd.get("nx", 0))
			f_nz = int(fd.get("nz", 0))
			f_step = float(fd.get("step", 32.0))
			f_x0 = float(fd.get("x0", -2240.0))
			f_z0 = float(fd.get("z0", -2240.0))
			if fd.get("heights") is Dictionary:
				f_h = KData.floats(fd["heights"])
			if fd.get("water") is Dictionary:
				f_w = KData.floats(fd["water"])
			if fd.get("colour_rgb8") is Dictionary:
				f_col_u8 = KData.raw(fd["colour_rgb8"])

	# 3. Scan World/Buckets and World/Items for exported tree trunks & crowns so canopy_cover(x, z) and procedural cohorts
	#    respect native exported flora (Carboniferous lycopods in eastabyss, acacias/baobabs in rift, lotus-trumpets in xanadu, etc.)!
	existing_crowns = PackedVector3Array()
	exported_tree_count = 0
	has_exported_canopy = false
	exported_leaf_tint = Color(0.38, 0.56, 0.30, 1.0)
	var leaf_col_acc := Vector3.ZERO
	var leaf_col_n := 0
	var crown_cells := {}

	if world_root != null:
		# 3a. Index bark/trunk Buckets footprints on an 8 m spatial grid inside core_box
		var buckets_node := world_root.get_node_or_null("Buckets")
		if buckets_node != null:
			for ch_b: Node in buckets_node.get_children():
				var mi_b := ch_b as MeshInstance3D
				if mi_b == null or not mi_b.visible or mi_b.mesh == null or mi_b.mesh.get_surface_count() == 0:
					continue
				var bmeta: Dictionary = mi_b.get_meta("krator", {}) if mi_b.has_meta("krator") else {}
				var bname := (str(bmeta.get("id", "")) + " " + str(bmeta.get("name", "")) + " " + mi_b.name).to_lower()
				if bname.contains("far") or bname.contains("rock") or bname.contains("stone") or bname.contains("host_solid") or bname.contains("arcade"):
					continue
				var is_bark_bucket := bname.contains("bark") or bname.contains("trunk") or bname.contains("bole") or bname.contains("stem")
				if not is_bark_bucket:
					continue
				var arr_b := mi_b.mesh.surface_get_arrays(0)
				if arr_b.size() <= Mesh.ARRAY_VERTEX or not (arr_b[Mesh.ARRAY_VERTEX] is PackedVector3Array):
					continue
				var vb: PackedVector3Array = arr_b[Mesh.ARRAY_VERTEX]
				var vstep := maxi(1, int(vb.size() / 2400))
				for vi: int in range(0, vb.size(), vstep):
					var wp := mi_b.position + vb[vi]
					if not in_core_box(wp.x, wp.z, 12.0):
						continue
					var gh0 := terrain_h(wp.x, wp.z)
					if wp.y > gh0 + 3.2:
						var ck := (int(floor(wp.x / 9.0)) * 73856093) ^ (int(floor(wp.z / 9.0)) * 19349663)
						var prev_h: float = float(crown_cells.get(ck, Vector3.ZERO).z)
						var h_rel := wp.y - gh0
						if h_rel > prev_h:
							crown_cells[ck] = Vector3(wp.x, wp.z, h_rel)

		for ck_v: Variant in crown_cells:
			var cv: Vector3 = crown_cells[ck_v]
			existing_crowns.append(Vector3(cv.x, cv.y, clampf(cv.z * 0.42, 3.2, 11.5)))
			exported_tree_count += 1

		# 3b. Scan World/Items for tall stems AND elevated canopy leaf cards (aabb.size.y may be 1.0 on unit leaf cards!)
		var items_node := world_root.get_node_or_null("Items")
		if items_node != null:
			for ch: Node in items_node.get_children():
				var mmi := ch as MultiMeshInstance3D
				if mmi == null or not mmi.visible or mmi.multimesh == null or mmi.multimesh.mesh == null:
					continue
				var imeta: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
				var iname := (str(imeta.get("id", "")) + " " + str(imeta.get("name", "")) + " " + mmi.name).to_lower()
				if iname.contains("far") or iname.contains("imp"):
					continue
				var aabb := mmi.multimesh.mesh.get_aabb()
				var mm := mmi.multimesh
				var buf := mm.buffer
				var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
				var n_inst := mm.instance_count
				if n_inst <= 0:
					continue
				var is_leaf_mat := false
				if mmi.material_override is ShaderMaterial:
					var sm0 := mmi.material_override as ShaderMaterial
					if sm0.shader != null and sm0.shader.resource_path.ends_with("foliage.gdshader"):
						is_leaf_mat = true
				var step_i := maxi(1, n_inst / 450)
				for i: int in range(0, n_inst, step_i):
					var o := i * stride
					if o + 11 >= buf.size():
						break
					var wx := mmi.position.x + buf[o + 3]
					var wy := mmi.position.y + buf[o + 7]
					var wz := mmi.position.z + buf[o + 11]
					if not in_core_box(wx, wz, 8.0):
						continue
					var sc_xz := sqrt(buf[o] * buf[o] + buf[o + 8] * buf[o + 8])
					var sc_y := sqrt(buf[o + 1] * buf[o + 1] + buf[o + 5] * buf[o + 5] + buf[o + 9] * buf[o + 9])
					var top_y := wy + (aabb.position.y + aabb.size.y) * sc_y
					var gh_i := terrain_h(wx, wz)
					if top_y > gh_i + 3.8:
						if is_leaf_mat and mm.use_colors and o + 14 < buf.size():
							var cr := clampf(buf[o + 12], 0.02, 1.2)
							var cg := clampf(buf[o + 13], 0.02, 1.2)
							var cb := clampf(buf[o + 14], 0.02, 1.2)
							if cg >= cr * 0.65 and (cr + cg + cb) > 0.08:
								leaf_col_acc += Vector3(pow(cr, 1.0 / 2.2), pow(cg, 1.0 / 2.2), pow(cb, 1.0 / 2.2))
								leaf_col_n += 1
						var ck2 := (int(floor(wx / 10.0)) * 73856093) ^ (int(floor(wz / 10.0)) * 19349663)
						if not crown_cells.has(ck2):
							var cr_r := clampf(maxf(maxf(aabb.size.x, aabb.size.z) * sc_xz * 0.55, (top_y - gh_i) * 0.34), 2.8, 10.5)
							crown_cells[ck2] = Vector3(wx, wz, top_y - gh_i)
							existing_crowns.append(Vector3(wx, wz, cr_r))
							exported_tree_count += 1

	has_exported_canopy = exported_tree_count >= 12
	if leaf_col_n >= 4:
		var avg := leaf_col_acc / float(leaf_col_n)
		exported_leaf_tint = Color(
			clampf(avg.x * 0.92, 0.20, 0.62),
			clampf(avg.y * 0.92, 0.28, 0.68),
			clampf(avg.z * 0.92, 0.16, 0.54),
			1.0
		)


func _sample_tri_grid(h: PackedFloat32Array, nx: int, nz: int, x0: float, z0: float, step: float, x: float, z: float) -> float:
	if nx < 2 or nz < 2 or h.size() < nx * nz:
		return 0.0
	var gx := clampf((x - x0) / step, 0.0, float(nx - 1) - 1e-4)
	var gz := clampf((z - z0) / step, 0.0, float(nz - 1) - 1e-4)
	var i0 := mini(int(floor(gx)), nx - 2)
	var j0 := mini(int(floor(gz)), nz - 2)
	var fx := gx - float(i0)
	var fz := gz - float(j0)
	var a := j0 * nx + i0
	var h00 := h[a]
	var h10 := h[a + 1]
	var h01 := h[a + nx]
	var h11 := h[a + nx + 1]
	if fx + fz <= 1.0:
		return h00 + fx * (h10 - h00) + fz * (h01 - h00)
	return h11 + (1.0 - fx) * (h01 - h11) + (1.0 - fz) * (h10 - h11)


func in_core_box(x: float, z: float, margin: float = 0.0) -> bool:
	return x >= core_box.x + margin and x <= core_box.z - margin and z >= core_box.y + margin and z <= core_box.w - margin


func terrain_h(x: float, z: float) -> float:
	var has_c := c_nx >= 2 and c_nz >= 2 and c_h.size() >= c_nx * c_nz
	var has_f := f_nx >= 2 and f_nz >= 2 and f_h.size() >= f_nx * f_nz
	if has_c and in_core_box(x, z, 0.0):
		return _sample_tri_grid(c_h, c_nx, c_nz, c_x0, c_z0, c_step, x, z)
	if has_c and has_f and in_core_box(x, z, -28.0):
		var hc := _sample_tri_grid(c_h, c_nx, c_nz, c_x0, c_z0, c_step, x, z)
		var hf := _sample_tri_grid(f_h, f_nx, f_nz, f_x0, f_z0, f_step, x, z)
		var dx := maxf(maxf(core_box.x - x, x - core_box.z), 0.0)
		var dz := maxf(maxf(core_box.y - z, z - core_box.w), 0.0)
		var t := clampf(maxf(dx, dz) / 28.0, 0.0, 1.0)
		var blend := t * t * (3.0 - 2.0 * t)
		return lerpf(hc, hf, blend)
	if has_f:
		return _sample_tri_grid(f_h, f_nx, f_nz, f_x0, f_z0, f_step, x, z)
	if has_c:
		return _sample_tri_grid(c_h, c_nx, c_nz, c_x0, c_z0, c_step, x, z)
	return 0.0


func water_h(x: float, z: float) -> float:
	if c_nx >= 2 and c_nz >= 2 and c_w.size() >= c_nx * c_nz and in_core_box(x, z, 0.0):
		var gx := clampf((x - c_x0) / c_step, 0.0, float(c_nx - 1) - 1e-4)
		var gz := clampf((z - c_z0) / c_step, 0.0, float(c_nz - 1) - 1e-4)
		var i0 := mini(int(floor(gx)), c_nx - 2)
		var j0 := mini(int(floor(gz)), c_nz - 2)
		var a := j0 * c_nx + i0
		var wmax := maxf(maxf(c_w[a], c_w[a + 1]), maxf(c_w[a + c_nx], c_w[a + c_nx + 1]))
		if wmax > -1e6:
			return wmax
		return -1e9
	if f_nx >= 2 and f_nz >= 2 and f_w.size() >= f_nx * f_nz:
		var gx2 := clampf((x - f_x0) / f_step, 0.0, float(f_nx - 1) - 1e-4)
		var gz2 := clampf((z - f_z0) / f_step, 0.0, float(f_nz - 1) - 1e-4)
		var i1 := mini(int(floor(gx2)), f_nx - 2)
		var j1 := mini(int(floor(gz2)), f_nz - 2)
		var b := j1 * f_nx + i1
		var wmax2 := maxf(maxf(f_w[b], f_w[b + 1]), maxf(f_w[b + f_nx], f_w[b + f_nx + 1]))
		if wmax2 > -1e6:
			return wmax2
	return -1e9


func terrain_normal(x: float, z: float, eps: float = 2.0) -> Vector3:
	var hx := terrain_h(x + eps, z) - terrain_h(x - eps, z)
	var hz := terrain_h(x, z + eps) - terrain_h(x, z - eps)
	return Vector3(-hx, 2.0 * eps, -hz).normalized()


func slope(x: float, z: float) -> float:
	return 1.0 - clampf(terrain_normal(x, z).y, 0.0, 1.0)


func shore_moisture(x: float, z: float) -> float:
	var gh := terrain_h(x, z)
	var wh := water_h(x, z)
	if wh > gh:
		return 1.0
	var best := 0.0
	var probes: Array[Vector2] = [
		Vector2(6.0, 0.0), Vector2(-6.0, 0.0), Vector2(0.0, 6.0), Vector2(0.0, -6.0),
		Vector2(14.0, 10.0), Vector2(-14.0, 10.0), Vector2(14.0, -10.0), Vector2(-14.0, -10.0)
	]
	for p: Vector2 in probes:
		var pw := water_h(x + p.x, z + p.y)
		var pg := terrain_h(x + p.x, z + p.y)
		if pw > pg + 0.02:
			var dy := maxf(0.0, gh - pw)
			var dist := p.length()
			var k := (1.0 - clampf(dist / 22.0, 0.0, 1.0)) * (1.0 - clampf(dy / 3.2, 0.0, 1.0))
			if k > best:
				best = k
	return best


func ground_color_linear(x: float, z: float) -> Color:
	if c_nx >= 2 and c_nz >= 2 and c_col.size() >= c_nx * c_nz * 3 and in_core_box(x, z, 0.0):
		var i := clampi(int(round((x - c_x0) / c_step)), 0, c_nx - 1)
		var j := clampi(int(round((z - c_z0) / c_step)), 0, c_nz - 1)
		var o := (j * c_nx + i) * 3
		return Color(
			clampf(c_col[o] * c_base_col.x, 0.02, 1.0),
			clampf(c_col[o + 1] * c_base_col.y, 0.02, 1.0),
			clampf(c_col[o + 2] * c_base_col.z, 0.02, 1.0),
			1.0
		)
	if f_nx >= 2 and f_nz >= 2 and f_col_u8.size() >= f_nx * f_nz * 3:
		var i2 := clampi(int(round((x - f_x0) / f_step)), 0, f_nx - 1)
		var j2 := clampi(int(round((z - f_z0) / f_step)), 0, f_nz - 1)
		var o2 := (j2 * f_nx + i2) * 3
		return Color(
			float(f_col_u8[o2]) / 255.0,
			float(f_col_u8[o2 + 1]) / 255.0,
			float(f_col_u8[o2 + 2]) / 255.0,
			1.0
		)
	return Color(c_base_col.x, c_base_col.y, c_base_col.z, 1.0)


static func hash01(ix: int, iz: int, salt: int) -> float:
	var n: int = (ix * 374761393 + iz * 668265263 + salt * 1442695041) & 0x7FFFFFFF
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7FFFFFFF
	return float((n ^ (n >> 16)) & 0xFFFFFF) / float(0x1000000)


static func vnoise2(x: float, z: float, salt: int) -> float:
	var ix := int(floor(x))
	var iz := int(floor(z))
	var fx := x - float(ix)
	var fz := z - float(iz)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := hash01(ix, iz, salt)
	var b := hash01(ix + 1, iz, salt)
	var c := hash01(ix, iz + 1, salt)
	var d := hash01(ix + 1, iz + 1, salt)
	return a + (b - a) * ux + (c - a) * uz + (a - b - c + d) * ux * uz


func canopy_cover(x: float, z: float) -> float:
	if stand_mode == "treeless":
		return 0.0
	var cov := 0.0
	for k: int in existing_crowns.size():
		var cr := existing_crowns[k]
		var dx := x - cr.x
		var dz := z - cr.y
		var r := cr.z
		var d2 := dx * dx + dz * dz
		if d2 < r * r * 1.35:
			cov = maxf(cov, 1.0 - sqrt(d2) / (r * 1.16))
	# Combine with procedural stand canopy structure (light gaps along streams, slopes & glade openings)
	var gap_n := 0.62 * vnoise2(x * 0.022, z * 0.022, 509) + 0.38 * vnoise2(x * 0.058, z * 0.058, 911)
	var sl := slope(x, z)
	var moist := shore_moisture(x, z)
	if stand_mode == "climax":
		# Closed-canopy climax stand with ~18% natural windthrow light gaps & stream-edge openings
		var stand_base := clampf(0.32 + 0.78 * gap_n - sl * 1.15 - moist * 0.45, 0.0, 0.94)
		return maxf(cov, stand_base)
	elif stand_mode == "open":
		var open_base := clampf((gap_n - 0.38) * 0.75 - sl * 0.9, 0.0, 0.52)
		return maxf(cov * 0.85, open_base)
	else:
		return clampf(maxf(cov * 0.65, (gap_n - 0.58) * 0.55), 0.0, 0.35)


func build_core_nc_texture() -> ImageTexture:
	if c_nx < 2 or c_nz < 2 or c_h.size() < c_nx * c_nz:
		return null
	var n := c_nx * c_nz
	# 32-bit float FORMAT_RGBAF eliminates 8-bit normal quantization Mach-band ripples on gentle sinter/dune slopes!
	var ncf := PackedFloat32Array()
	ncf.resize(n * 4)
	var has_w := c_w.size() >= n
	var inv_s := 1.0 / maxf(c_step, 0.5)
	for j: int in c_nz:
		var jm1 := maxi(j - 1, 0)
		var jp1 := mini(j + 1, c_nz - 1)
		var jm3 := maxi(j - 3, 0)
		var jp3 := mini(j + 3, c_nz - 1)
		var dy := maxf(float(jp1 - jm1) * c_step, 0.5)
		for i: int in c_nx:
			var im1 := maxi(i - 1, 0)
			var ip1 := mini(i + 1, c_nx - 1)
			var im3 := maxi(i - 3, 0)
			var ip3 := mini(i + 3, c_nx - 1)
			var s := j * c_nx + i
			var o := s * 4
			var hs := c_h[s]
			var m1 := 0.25 * (c_h[j * c_nx + im1] + c_h[j * c_nx + ip1] + c_h[jm1 * c_nx + i] + c_h[jp1 * c_nx + i]) - hs
			var m3 := 0.25 * (c_h[j * c_nx + im3] + c_h[j * c_nx + ip3] + c_h[jm3 * c_nx + i] + c_h[jp3 * c_nx + i]) - hs
			var conc := maxf(0.0, m1 * inv_s * 1.25) + maxf(0.0, m3 * inv_s * 0.45)
			var cav := clampf(1.0 - conc * 0.52, 0.36, 1.0)
			var dx := maxf(float(ip1 - im1) * c_step, 0.5)
			var hx := (c_h[j * c_nx + ip1] - c_h[j * c_nx + im1]) / dx
			var hz := (c_h[jp1 * c_nx + i] - c_h[jm1 * c_nx + i]) / dy
			var nl := sqrt(hx * hx + 1.0 + hz * hz)
			var nx_f := -hx / nl
			var nz_f := -hz / nl
			var wet := 0.0
			if has_w:
				var ws := maxf(maxf(c_w[j * c_nx + im1], c_w[j * c_nx + ip1]), maxf(c_w[jm1 * c_nx + i], c_w[jp1 * c_nx + i]))
				ws = maxf(ws, c_w[s])
				if ws > -1e6 and hs < ws + 2.2:
					wet = clampf(1.0 - maxf(0.0, hs - ws) / 2.2, 0.0, 0.92)
			ncf[o] = nx_f * 0.5 + 0.5
			ncf[o + 1] = nz_f * 0.5 + 0.5
			ncf[o + 2] = cav
			ncf[o + 3] = wet
	var img := Image.create_from_data(c_nx, c_nz, false, Image.FORMAT_RGBAF, ncf.to_byte_array())
	return ImageTexture.create_from_image(img)


func build_far_col_texture() -> ImageTexture:
	if f_nx < 2 or f_nz < 2 or f_col_u8.size() < f_nx * f_nz * 3:
		return null
	var img := Image.create_from_data(f_nx, f_nz, false, Image.FORMAT_RGB8, f_col_u8)
	return ImageTexture.create_from_image(img)


func build_far_nc_texture() -> ImageTexture:
	if f_nx < 2 or f_nz < 2 or f_h.size() < f_nx * f_nz:
		return null
	var n := f_nx * f_nz
	var ncf := PackedFloat32Array()
	ncf.resize(n * 4)
	var has_w := f_w.size() >= n
	var inv_s := 1.0 / maxf(f_step, 1.0)
	for j: int in f_nz:
		var jm1 := maxi(j - 1, 0)
		var jp1 := mini(j + 1, f_nz - 1)
		var jm3 := maxi(j - 3, 0)
		var jp3 := mini(j + 3, f_nz - 1)
		var dy := maxf(float(jp1 - jm1) * f_step, 1.0)
		for i: int in f_nx:
			var im1 := maxi(i - 1, 0)
			var ip1 := mini(i + 1, f_nx - 1)
			var im3 := maxi(i - 3, 0)
			var ip3 := mini(i + 3, f_nx - 1)
			var s := j * f_nx + i
			var o := s * 4
			var hs := f_h[s]
			var m1 := 0.25 * (f_h[j * f_nx + im1] + f_h[j * f_nx + ip1] + f_h[jm1 * f_nx + i] + f_h[jp1 * f_nx + i]) - hs
			var m3 := 0.25 * (f_h[j * f_nx + im3] + f_h[j * f_nx + ip3] + f_h[jm3 * f_nx + i] + f_h[jp3 * f_nx + i]) - hs
			var conc := maxf(0.0, m1 * inv_s * 1.45) + maxf(0.0, m3 * inv_s * 0.55)
			var cav := clampf(1.0 - conc * 0.58, 0.34, 1.0)
			var dx := maxf(float(ip1 - im1) * f_step, 1.0)
			var hx := (f_h[j * f_nx + ip1] - f_h[j * f_nx + im1]) / dx
			var hz := (f_h[jp1 * f_nx + i] - f_h[jm1 * f_nx + i]) / dy
			var nl := sqrt(hx * hx + 1.0 + hz * hz)
			var nx_f := -hx / nl
			var nz_f := -hz / nl
			var wet := 0.0
			if has_w:
				var ws := maxf(f_w[s], maxf(maxf(f_w[j * f_nx + im1], f_w[j * f_nx + ip1]), maxf(f_w[jm1 * f_nx + i], f_w[jp1 * f_nx + i])))
				if ws > -1e6 and hs < ws + 3.0:
					wet = clampf(1.0 - maxf(0.0, hs - ws) / 3.0, 0.0, 0.88)
			ncf[o] = nx_f * 0.5 + 0.5
			ncf[o + 1] = nz_f * 0.5 + 0.5
			ncf[o + 2] = cav
			ncf[o + 3] = wet
	var img := Image.create_from_data(f_nx, f_nz, false, Image.FORMAT_RGBAF, ncf.to_byte_array())
	return ImageTexture.create_from_image(img)


func _rasterize_water_node(n: Node, parent_xf: Transform3D) -> void:
	var xf := parent_xf * (n as Node3D).transform if n is Node3D else parent_xf
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var km: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		# Open water sheets (`rect`) span the whole page bounds and clip via shore/bed masks in water.gdshader; their true
		# water heightfield is already in `g["water"]` / `f_w`, whereas rasterizing their unclipped rect floods lower gorges (e.g. xanadu/descent).
		if km.has("rect") and bool(km.get("bed", false)):
			return
		if mi.mesh != null:
			for s: int in mi.mesh.get_surface_count():
				var arr := mi.mesh.surface_get_arrays(s)
				if arr.size() <= Mesh.ARRAY_VERTEX or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
					continue
				var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if (arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] is PackedInt32Array) else PackedInt32Array()
				var tri_count := int(idx.size() / 3) if not idx.is_empty() else int(verts.size() / 3)
				for t: int in tri_count:
					var i0 := idx[t * 3] if not idx.is_empty() else t * 3
					var i1 := idx[t * 3 + 1] if not idx.is_empty() else t * 3 + 1
					var i2 := idx[t * 3 + 2] if not idx.is_empty() else t * 3 + 2
					var p0 := xf * verts[i0]
					var p1 := xf * verts[i1]
					var p2 := xf * verts[i2]
					var min_x := minf(p0.x, minf(p1.x, p2.x)) - 2.5
					var max_x := maxf(p0.x, maxf(p1.x, p2.x)) + 2.5
					var min_z := minf(p0.z, minf(p1.z, p2.z)) - 2.5
					var max_z := maxf(p0.z, maxf(p1.z, p2.z)) + 2.5
					var wy := maxf(p0.y, maxf(p1.y, p2.y))
					var gx0 := clampi(int(floor((min_x - c_x0) / c_step)), 0, c_nx - 1)
					var gx1 := clampi(int(ceil((max_x - c_x0) / c_step)), 0, c_nx - 1)
					var gz0 := clampi(int(floor((min_z - c_z0) / c_step)), 0, c_nz - 1)
					var gz1 := clampi(int(ceil((max_z - c_z0) / c_step)), 0, c_nz - 1)
					for gz: int in range(gz0, gz1 + 1):
						for gx: int in range(gx0, gx1 + 1):
							var si := gz * c_nx + gx
							if wy > c_w[si]:
								c_w[si] = wy
	for ch: Node in n.get_children():
		_rasterize_water_node(ch, xf)
