extends RefCounted
## Thalaba's Godot-native town & waterworks builder (`shvo49k0y2`, `xan.thalaba`, pop. ~2,400).
## Shared by the open-world mount (`res://xanadu/xa_thalaba_mount.gd` in `xanadu_open.tscn --drawn`)
## and the standalone host scene (`res://thalaba.tscn` / `res://thalaba.gd`), following rule 8:
## a settlement in the open world runs its own builder on the live ground (`height_fn`).
##
## Coordinates in Thalaba's north-aligned upland bench frame:
##   origin `(0, datum_m, 0)` at drawn pin `shvo49k0y2` (`datum_m = -65.0 m` in scene datum, ~455 m above Lake Erehwon),
##   `+x` east across the Bench (Granaries, Threshing Floors, Dalab Mission),
##   `-x` west down the Pher & Qol Caravan Road (Caravan Muster Yard),
##   `-z` north up the spring riser (Sipringz, Baoli Tank, Leat, Orchards, Solt Sitrim Bridge, Watchhouse, Sulfur Kilns),
##   `+z` south down the Pher Mule Path,
##   vertical heights in world metres (`_datum_m + rel_y`).

const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")

const DATA_DIR := "res://data/thalaba"

var laid: Dictionary = {}
var ground_meta: Dictionary = {}
var _h_q := PackedByteArray()
var _nx := 0
var _nz := 0
var _x0 := 0.0
var _z0 := 0.0
var _step := 4.0
var _datum_m := -65.0
var replace_dalab_biohub := true

var stats := {}


func load_data(dir: String = DATA_DIR) -> bool:
	var l_p := dir + "/town-laid.json"
	var gm_p := dir + "/town-ground.json"
	var gb_p := dir + "/town-ground.bin"
	if not FileAccess.file_exists(l_p) or not FileAccess.file_exists(gm_p) or not FileAccess.file_exists(gb_p):
		return false
	var ld: Variant = JSON.parse_string(FileAccess.get_file_as_string(l_p))
	var gd: Variant = JSON.parse_string(FileAccess.get_file_as_string(gm_p))
	if not (ld is Dictionary) or not (gd is Dictionary):
		return false
	laid = ld as Dictionary
	ground_meta = gd as Dictionary
	_h_q = FileAccess.get_file_as_bytes(gb_p)
	_nx = int(ground_meta.get("nx", 0))
	_nz = int(ground_meta.get("nz", 0))
	_x0 = float(ground_meta.get("x0", -1200.0))
	_z0 = float(ground_meta.get("z0", -1400.0))
	_step = float(ground_meta.get("step", 4.0))
	_datum_m = float(ground_meta.get("datum_m", -65.0))
	return _nx > 1 and _nz > 1 and _h_q.size() >= _nx * _nz * 2


func _grid_y(ix: int, iz: int) -> float:
	var cx := clampi(ix, 0, _nx - 1)
	var cz := clampi(iz, 0, _nz - 1)
	var q := _h_q.decode_s16((cz * _nx + cx) * 2)
	return _datum_m + (0.0 if q == -32768 else float(q) * 0.1)


## World height (`_datum_m + y_rel`) from `town-ground.bin` when running standalone
func height_at(x: float, z: float) -> float:
	if _nx <= 1 or _nz <= 1:
		return _datum_m
	var fx := (x - _x0) / _step
	var fz := (z - _z0) / _step
	var ix := int(floor(fx))
	var iz := int(floor(fz))
	if ix < 0 or iz < 0 or ix >= _nx - 1 or iz >= _nz - 1:
		return _grid_y(ix, iz)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	return lerpf(
		lerpf(_grid_y(ix, iz), _grid_y(ix + 1, iz), tx),
		lerpf(_grid_y(ix, iz + 1), _grid_y(ix + 1, iz + 1), tx),
		tz
	)


static func is_biohub_overlap_lot(L: Dictionary) -> bool:
	if str(L.get("kit", "")) == "dalab" or str(L.get("key", "")).begins_with("dalab_"):
		return true
	var lx := float(L.get("x", 0.0))
	var lz := float(L.get("z", 0.0))
	return lx >= 355.0 and lx <= 470.0 and lz >= 43.0 and lz <= 149.0


func page_lots() -> Array:
	var out: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L0: Dictionary = L_v
		if replace_dalab_biohub and is_biohub_overlap_lot(L0):
			continue
		var L: Dictionary = L0.duplicate()
		L["y"] = _datum_m + float(L.get("y", 0.0))
		if L.has("base"):
			L["base"] = _datum_m + float(L["base"])
		out.append(L)
	return out


func page_ways() -> Array:
	var raw_ways: Array = laid.get("ways", [])
	if not replace_dalab_biohub:
		return raw_ways
	# Clip way segments that pass through the 8-Zone Dalab Bio-Hub slab footprint ([364..465] x [52..140])
	# so East Bench Avenue terminates flush at the Tiwanaku Toll Trilithon threshold (x = 364.0) without z-fighting.
	var out: Array = []
	for w_v: Variant in raw_ways:
		var w: Dictionary = w_v
		var pts: Array = w.get("pts", [])
		var run: Array = []
		var any_clipped := false
		for p_v: Variant in pts:
			var p: Array = p_v
			var px := float(p[0])
			var pz := float(p[1])
			if px > 350.5 and px < 465.2 and pz > 52.0 and pz < 140.0:
				any_clipped = true
				if run.size() >= 2:
					var w_sub := w.duplicate()
					w_sub["pts"] = run
					out.append(w_sub)
				run = []
			else:
				run.append(p)
		if not any_clipped:
			out.append(w)
		elif run.size() >= 2:
			var w_tail := w.duplicate()
			w_tail["pts"] = run
			out.append(w_tail)
	return out


func new_city() -> KratorMultikitCity:
	return XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), page_lots())


## Warm PBR materials on the main thread before any background worker task runs `build()`
static func warm_materials() -> void:
	XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	if hlp != null:
		hlp.call("make_moonglass_material", 1.35, 1.4)


func build(parent: Node3D, p_city: KratorMultikitCity = null, ext_height: Callable = Callable()) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	var city: KratorMultikitCity = p_city if p_city != null else new_city()
	var plots := page_lots()
	var ways: Array = page_ways()

	var st := XsLakeTownBuild.build_buildings(parent, plots, city, h_fn, ways)
	st["ways"] = XsLakeTownBuild.build_ways(parent, ways, h_fn, plots)

	# Sipringz & Siteps Waterworks (7 Stone-Rimmed Springs, Stepped Stone Baoli Tank, Leat of the Siteps) + 3 Paved Threshing Floors
	var ww_st := _build_waterworks_and_threshing(parent, laid.get("waterworks", {}) as Dictionary, h_fn)
	for wk: String in ww_st.keys():
		st[wk] = ww_st[wk]

	# Devisers' brass & moonglass streetlamps along Market Square, Sipringz Walk, Caravan Road & East Bench Avenue
	st["lamps"] = _build_street_lamps(parent, laid.get("lamps", []) as Array, h_fn)
	st["build_ms"] = Time.get_ticks_msec() - t0
	stats = st
	return st


func _build_waterworks_and_threshing(parent: Node3D, ww: Dictionary, h_fn: Callable) -> Dictionary:
	var pal := XaPbrMaterials.get_palette()
	var mat_ashlar: Material = pal.get("terrace_stone") as Material
	var mat_flag: Material = pal.get("flagstone") as Material
	var mat_teal: Material = pal.get("teal_tile") as Material
	var mat_bronze: Material = pal.get("bronze_trim") as Material
	var mat_sand: Material = pal.get("sandstone_ashlar") as Material

	var mat_still := ShaderMaterial.new()
	mat_still.shader = STILL_SHADER
	mat_still.set_shader_parameter("colour", Vector3(0.022, 0.088, 0.096))
	mat_still.set_shader_parameter("roughness", 0.05)

	var mat_flow := ShaderMaterial.new()
	mat_flow.shader = FLOW_SHADER
	mat_flow.set_shader_parameter("colour", Vector3(0.032, 0.115, 0.145))
	mat_flow.set_shader_parameter("foam_colour", Vector3(0.78, 0.86, 0.90))
	mat_flow.set_shader_parameter("flow_speed", 1.15)

	var holder := Node3D.new()
	holder.name = "SipringzWaterworks"
	var body := StaticBody3D.new()
	body.name = "WaterworksColliders"
	holder.add_child(body)

	var st_ashlar := SurfaceTool.new(); st_ashlar.begin(Mesh.PRIMITIVE_TRIANGLES); st_ashlar.set_material(mat_ashlar)
	var st_flag := SurfaceTool.new(); st_flag.begin(Mesh.PRIMITIVE_TRIANGLES); st_flag.set_material(mat_flag)
	var st_teal := SurfaceTool.new(); st_teal.begin(Mesh.PRIMITIVE_TRIANGLES); st_teal.set_material(mat_teal)
	var st_bronze := SurfaceTool.new(); st_bronze.begin(Mesh.PRIMITIVE_TRIANGLES); st_bronze.set_material(mat_bronze)
	var st_sand := SurfaceTool.new(); st_sand.begin(Mesh.PRIMITIVE_TRIANGLES); st_sand.set_material(mat_sand)
	var st_still := SurfaceTool.new(); st_still.begin(Mesh.PRIMITIVE_TRIANGLES); st_still.set_material(mat_still)
	var st_flow := SurfaceTool.new(); st_flow.begin(Mesh.PRIMITIVE_TRIANGLES); st_flow.set_material(mat_flow)

	var n_springs := 0
	var n_thresh := 0
	var has_baoli := false
	var leat_segs := 0

	# 1. Seven Stone-Rimmed Spring Basins (Sipringz)
	for sp_v: Variant in (ww.get("springs", []) as Array):
		var sp: Dictionary = sp_v
		var sx := float(sp.get("x", 0.0))
		var sz := float(sp.get("z", 0.0))
		var sr := float(sp.get("r", 3.4))
		var r_apron := sr + 1.45
		var g_lo := INF
		var g_hi := -INF
		for dx: float in [-r_apron, 0.0, r_apron]:
			for dz: float in [-r_apron, 0.0, r_apron]:
				var gh := float(h_fn.call(sx + dx, sz + dz))
				g_lo = minf(g_lo, gh)
				g_hi = maxf(g_hi, gh)
		var y_deck := g_hi + 0.18
		var y_bot := g_lo - 0.90
		# Walkable 16-gon flagstone apron + ashlar retaining skirt
		_add_disc(st_flag, Vector3(sx, y_deck, sz), r_apron, 16)
		_add_ring_wall(st_ashlar, Vector3(sx, y_bot, sz), Vector3(sx, y_deck, sz), r_apron + 0.12, r_apron, 16)
		# Hollow 16-gon dressed stone spring basin curb + teal coping + turquoise spring pool
		var r_in := sr - 0.20
		var r_out := sr + 0.38
		var y_rim := y_deck + 0.54
		var y_wat := y_deck + 0.38
		_add_ring_wall(st_sand, Vector3(sx, y_deck, sz), Vector3(sx, y_rim, sz), r_out, r_out, 16)
		_add_ring_wall_inward(st_sand, Vector3(sx, y_deck + 0.05, sz), Vector3(sx, y_rim, sz), r_in, 16)
		_add_annulus_top(st_teal, Vector3(sx, y_rim, sz), r_in, r_out + 0.04, 16)
		_add_disc_water(st_still, Vector3(sx, y_wat, sz), r_in + 0.04, 16)
		# Uphill (-z) stone springhead stele & bronze lion/lotus spout
		_add_box(st_sand, Vector3(sx, y_deck + 0.72, sz - r_out + 0.08), Vector3(1.15, 1.44, 0.62))
		_add_box(st_teal, Vector3(sx, y_deck + 1.50, sz - r_out + 0.08), Vector3(1.28, 0.14, 0.74))
		_add_prism(st_bronze, Vector3(sx, y_deck + 0.86, sz - r_in + 0.05), Vector3(sx, y_deck + 0.76, sz - r_in + 0.55), 0.10, 0.07, 8)
		# Collider for apron deck + spring curb
		var cs_ap := CollisionShape3D.new()
		var cyl_ap := CylinderShape3D.new()
		cyl_ap.radius = r_apron
		cyl_ap.height = maxf(0.5, y_deck - y_bot)
		cs_ap.shape = cyl_ap
		cs_ap.position = Vector3(sx, (y_deck + y_bot) * 0.5, sz)
		body.add_child(cs_ap)
		n_springs += 1

	# 2. The Stepped Stone Baoli Tank (multi-tier ashlar water court, 4 corner pavilions, south approach stair & inner ghats)
	var baoli: Dictionary = ww.get("baoli", {})
	if not baoli.is_empty():
		var bx := float(baoli.get("cx", -54.0))
		var bz := float(baoli.get("cz", -52.0))
		var bw := float(baoli.get("w", 22.0))
		var bd := float(baoli.get("d", 18.0))
		var g_lo_b := INF
		var g_hi_b := -INF
		var g_pool_hi := -INF
		for ux: float in [-0.5, -0.25, 0.0, 0.25, 0.5]:
			for uz: float in [-0.5, -0.25, 0.0, 0.25, 0.5]:
				var qx := bx + ux * (bw + 3.0)
				var qz := bz + uz * (bd + 3.0)
				var gh := float(h_fn.call(qx, qz))
				g_lo_b = minf(g_lo_b, gh)
				g_hi_b = maxf(g_hi_b, gh)
				if absf(ux) <= 0.30 and absf(uz) <= 0.30:
					g_pool_hi = maxf(g_pool_hi, gh)
		var y_water := g_pool_hi + 0.38
		var y_rim := maxf(g_hi_b + 0.24, y_water + 1.68)
		var y_foot := g_lo_b - 1.10
		var walk_w := 2.4

		# Outer battered ashlar retaining walls around full bw x bd court
		_add_hollow_rect_tier(st_ashlar, st_flag, Vector3(bx, 0.0, bz), bw, bd, bw - walk_w * 2.0, bd - walk_w * 2.0, y_foot, y_rim)
		# Three stepped inner ghat tiers descending from y_rim down into y_water - 0.35
		var cur_w := bw - walk_w * 2.0
		var cur_d := bd - walk_w * 2.0
		var n_tiers := 4
		var tier_dy := (y_rim - (y_water - 0.22)) / float(n_tiers)
		for ti in range(n_tiers):
			var nxt_w := cur_w - 1.55
			var nxt_d := cur_d - 1.35
			var ty_top := y_rim - float(ti + 1) * tier_dy
			var ty_bot := ty_top - tier_dy - 0.25
			_add_hollow_rect_tier(st_sand, st_flag, Vector3(bx, 0.0, bz), cur_w, cur_d, nxt_w, nxt_d, ty_bot, ty_top)
			cur_w = nxt_w
			cur_d = nxt_d
		# Shimmering turquoise Baoli water plane
		_add_rect_water(st_still, Vector3(bx, y_water, bz), bw - walk_w * 2.0 - 0.4, bd - walk_w * 2.0 - 0.4)
		# Low dressed parapet curbs on West, North, East rims + 4 corner chhatri piers with turquoise tile caps
		var p_h := 0.72
		_add_box(st_sand, Vector3(bx, y_rim + p_h * 0.5, bz - bd * 0.5 + 0.28), Vector3(bw, p_h, 0.56))
		_add_box(st_sand, Vector3(bx - bw * 0.5 + 0.28, y_rim + p_h * 0.5, bz), Vector3(0.56, p_h, bd))
		_add_box(st_sand, Vector3(bx + bw * 0.5 - 0.28, y_rim + p_h * 0.5, bz), Vector3(0.56, p_h, bd))
		# South parapet flanking the wide 5.6 m south entrance stair
		var side_span := (bw - 5.6) * 0.5
		_add_box(st_sand, Vector3(bx - bw * 0.5 + side_span * 0.5, y_rim + p_h * 0.5, bz + bd * 0.5 - 0.28), Vector3(side_span, p_h, 0.56))
		_add_box(st_sand, Vector3(bx + bw * 0.5 - side_span * 0.5, y_rim + p_h * 0.5, bz + bd * 0.5 - 0.28), Vector3(side_span, p_h, 0.56))
		for sx_s: float in [-1.0, 1.0]:
			for sz_s: float in [-1.0, 1.0]:
				var px_c := bx + sx_s * (bw * 0.5 - 0.65)
				var pz_c := bz + sz_s * (bd * 0.5 - 0.65)
				_add_box(st_sand, Vector3(px_c, y_rim + 1.35, pz_c), Vector3(1.30, 2.70, 1.30))
				_add_prism(st_teal, Vector3(px_c, y_rim + 2.70, pz_c), Vector3(px_c, y_rim + 3.45, pz_c), 1.02, 0.08, 8)
				_add_prism(st_bronze, Vector3(px_c, y_rim + 3.45, pz_c), Vector3(px_c, y_rim + 3.82, pz_c), 0.10, 0.02, 6)
		# North intake cascade spout where the Leat of the Siteps pours into the Baoli
		_add_box(st_teal, Vector3(bx, y_rim + 0.42, bz - bd * 0.5 + 0.65), Vector3(2.2, 0.92, 1.4))
		_add_prism(st_bronze, Vector3(bx, y_rim + 0.30, bz - bd * 0.5 + 1.30), Vector3(bx, y_rim + 0.15, bz - bd * 0.5 + 2.15), 0.18, 0.14, 8)

		# Walkable wide south approach stair from ground at (bx, bz + bd*0.5 + stair_run) up to y_rim
		var z_rim_s := bz + bd * 0.5
		var g_south := float(h_fn.call(bx, z_rim_s + 4.5))
		var rise := maxf(0.30, y_rim - g_south)
		var n_steps := maxi(2, int(ceil(rise / 0.19)))
		var step_run := 0.34
		var tot_run := float(n_steps) * step_run
		var g_foot := float(h_fn.call(bx, z_rim_s + tot_run))
		rise = maxf(0.25, y_rim - (g_foot - 0.06))
		n_steps = maxi(2, int(ceil(rise / 0.19)))
		tot_run = float(n_steps) * step_run
		var dy_s := rise / float(n_steps)
		for si in range(n_steps):
			var sy_top := y_rim - float(si) * dy_s
			var sz_mid := z_rim_s + (float(si) + 0.5) * step_run
			_add_box(st_flag, Vector3(bx, (sy_top + y_foot) * 0.5, sz_mid), Vector3(5.4, sy_top - y_foot, step_run + 0.02))
		# Flank cheek walls on south stair
		for side_c: float in [-1.0, 1.0]:
			_add_box(st_ashlar, Vector3(bx + side_c * 2.95, (y_rim + 0.45 + y_foot) * 0.5, z_rim_s + tot_run * 0.5), Vector3(0.50, y_rim + 0.45 - y_foot, tot_run))

		# Physics colliders for Baoli walkable rim (4 walkway slabs) + central pool floor + smooth stair ramp (< 30 deg!)
		var add_bcol := func(cpos: Vector3, csize: Vector3, rot_x: float = 0.0) -> void:
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = csize
			cs.shape = bs
			cs.transform = Transform3D(Basis(Vector3.RIGHT, rot_x), cpos)
			body.add_child(cs)
		add_bcol.call(Vector3(bx, y_rim - 0.35, bz - bd * 0.5 + walk_w * 0.5), Vector3(bw, 0.70, walk_w))
		add_bcol.call(Vector3(bx, y_rim - 0.35, bz + bd * 0.5 - walk_w * 0.5), Vector3(bw, 0.70, walk_w))
		add_bcol.call(Vector3(bx - bw * 0.5 + walk_w * 0.5, y_rim - 0.35, bz), Vector3(walk_w, 0.70, bd - walk_w * 2.0))
		add_bcol.call(Vector3(bx + bw * 0.5 - walk_w * 0.5, y_rim - 0.35, bz), Vector3(walk_w, 0.70, bd - walk_w * 2.0))
		add_bcol.call(Vector3(bx, y_water - 0.25, bz), Vector3(bw - walk_w * 2.0, 0.50, bd - walk_w * 2.0))
		var ramp_len := sqrt(tot_run * tot_run + rise * rise)
		var ramp_pitch := atan2(rise, tot_run) # positive rotation about +X tilts -Z up (+Y) and +Z down (-Y)
		add_bcol.call(Vector3(bx, y_rim - rise * 0.5 - 0.18, z_rim_s + tot_run * 0.5), Vector3(5.4, 0.36, ramp_len + 0.3), ramp_pitch)
		has_baoli = true
		holder.set_meta("baoli_rim_y", y_rim)
		holder.set_meta("baoli_south_foot_z", z_rim_s + tot_run + 0.8)

	# 3. The Leat of the Siteps (stone-curbed gravity channel + flowing water ribbon)
	var leat: Array = ww.get("leat", [])
	if leat.size() >= 2:
		var v_acc := 0.0
		var prev_y := INF
		var pts3: Array[Vector3] = []
		for p_v: Variant in leat:
			var p: Array = p_v
			var lx := float(p[0])
			var lz := float(p[2])
			var gy := float(h_fn.call(lx, lz))
			var wy := maxf(_datum_m + float(p[1]), gy + 0.26)
			if prev_y < INF:
				wy = maxf(gy + 0.24, minf(wy, prev_y + 0.15))
			prev_y = wy
			pts3.append(Vector3(lx, wy, lz))
		for i in range(1, pts3.size()):
			var a := pts3[i - 1]
			var b := pts3[i]
			var d2 := Vector2(b.x - a.x, b.z - a.z)
			var seg_l := d2.length()
			if seg_l < 0.15:
				continue
			var n2 := Vector2(-d2.y, d2.x) / seg_l
			var hw_w := 0.68
			var dv := seg_l / 4.0
			var wl0 := Vector3(a.x - n2.x * hw_w, a.y, a.z - n2.y * hw_w)
			var wr0 := Vector3(a.x + n2.x * hw_w, a.y, a.z + n2.y * hw_w)
			var wl1 := Vector3(b.x - n2.x * hw_w, b.y, b.z - n2.y * hw_w)
			var wr1 := Vector3(b.x + n2.x * hw_w, b.y, b.z + n2.y * hw_w)
			st_flow.set_normal(Vector3.UP)
			st_flow.set_uv(Vector2(0.0, v_acc)); st_flow.add_vertex(wl0)
			st_flow.set_uv(Vector2(1.0, v_acc)); st_flow.add_vertex(wr0)
			st_flow.set_uv(Vector2(1.0, v_acc + dv)); st_flow.add_vertex(wr1)
			st_flow.set_uv(Vector2(0.0, v_acc)); st_flow.add_vertex(wl0)
			st_flow.set_uv(Vector2(1.0, v_acc + dv)); st_flow.add_vertex(wr1)
			st_flow.set_uv(Vector2(0.0, v_acc + dv)); st_flow.add_vertex(wl1)
			v_acc += dv
			# Twin continuous stone leat curbs skirted cleanly into the slope
			var ga_lo := float(h_fn.call(a.x, a.z)) - 0.95
			var gb_lo := float(h_fn.call(b.x, b.z)) - 0.95
			for side_l: float in [-1.0, 1.0]:
				var ci0 := Vector3(a.x + n2.x * side_l * hw_w, a.y + 0.16, a.z + n2.y * side_l * hw_w)
				var co0 := Vector3(a.x + n2.x * side_l * (hw_w + 0.42), a.y + 0.16, a.z + n2.y * side_l * (hw_w + 0.42))
				var ci1 := Vector3(b.x + n2.x * side_l * hw_w, b.y + 0.16, b.z + n2.y * side_l * hw_w)
				var co1 := Vector3(b.x + n2.x * side_l * (hw_w + 0.42), b.y + 0.16, b.z + n2.y * side_l * (hw_w + 0.42))
				var bi0 := Vector3(ci0.x, ga_lo, ci0.z)
				var bo0 := Vector3(co0.x, ga_lo, co0.z)
				var bi1 := Vector3(ci1.x, gb_lo, ci1.z)
				var bo1 := Vector3(co1.x, gb_lo, co1.z)
				if side_l > 0.0:
					_add_quad_uv(st_sand, ci0, co0, co1, ci1)
					_add_quad_uv(st_ashlar, bo0, bo1, co1, co0)
					_add_quad_uv(st_ashlar, bi1, bi0, ci0, ci1)
				else:
					_add_quad_uv(st_sand, co0, ci0, ci1, co1)
					_add_quad_uv(st_ashlar, bo1, bo0, co0, co1)
					_add_quad_uv(st_ashlar, bi0, bi1, ci1, ci0)
			leat_segs += 1

	# 4. Three Paved Circular Stone Threshing Floors on the East Bench
	for tf_v: Variant in (ww.get("threshing_floors", []) as Array):
		var tf: Dictionary = tf_v
		var tx := float(tf.get("x", 0.0))
		var tz := float(tf.get("z", 0.0))
		var tr := float(tf.get("r", 9.2))
		var g_lo_t := INF
		var g_hi_t := -INF
		for ux_t: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			for uz_t: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				var gh_t := float(h_fn.call(tx + ux_t * tr, tz + uz_t * tr))
				g_lo_t = minf(g_lo_t, gh_t)
				g_hi_t = maxf(g_hi_t, gh_t)
		var y_top := g_hi_t + 0.30
		var y_bot_t := g_lo_t - 0.85
		_add_disc(st_flag, Vector3(tx, y_top, tz), tr, 24)
		_add_annulus_top(st_sand, Vector3(tx, y_top + 0.09, tz), tr - 0.35, tr + 0.12, 24)
		_add_ring_wall(st_ashlar, Vector3(tx, y_bot_t, tz), Vector3(tx, y_top + 0.09, tz), tr + 0.22, tr + 0.12, 24)
		# Central threshing mule-sweep post with bronze collar
		_add_prism(st_sand, Vector3(tx, y_top, tz), Vector3(tx, y_top + 1.45, tz), 0.22, 0.18, 8)
		_add_prism(st_bronze, Vector3(tx, y_top + 1.15, tz), Vector3(tx, y_top + 1.32, tz), 0.21, 0.20, 8)
		var cs_t := CollisionShape3D.new()
		var cyl_t := CylinderShape3D.new()
		cyl_t.radius = tr + 0.12
		cyl_t.height = maxf(0.5, y_top - y_bot_t)
		cs_t.shape = cyl_t
		cs_t.position = Vector3(tx, (y_top + y_bot_t) * 0.5, tz)
		body.add_child(cs_t)
		n_thresh += 1

	for entry: Array in [
		["AshlarMasonry", st_ashlar, mat_ashlar, true],
		["FlagstoneDecks", st_flag, mat_flag, true],
		["SandstoneTrim", st_sand, mat_sand, true],
		["TealTileCaps", st_teal, mat_teal, true],
		["BronzeSpouts", st_bronze, mat_bronze, true],
		["SpringWaterStill", st_still, mat_still, false],
		["LeatWaterFlow", st_flow, mat_flow, false],
	]:
		var st_cur: SurfaceTool = entry[1]
		if entry[3]:
			st_cur.generate_normals()
		st_cur.generate_tangents()
		var m := st_cur.commit()
		if m != null and m.get_surface_count() > 0:
			var mi := MeshInstance3D.new()
			mi.name = str(entry[0])
			mi.mesh = m
			mi.material_override = entry[2] as Material
			if not bool(entry[3]):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(mi)

	parent.add_child(holder)
	return {
		"springs": n_springs,
		"baoli": 1 if has_baoli else 0,
		"leat_segments": leat_segs,
		"threshing_floors": n_thresh,
	}


func _build_street_lamps(parent: Node3D, lamps: Array, h_fn: Callable) -> int:
	if lamps.is_empty():
		return 0
	var pal := XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	var mat_post: Material = pal.get("bronze_trim") as Material
	var mat_globe: Material = hlp.call("make_moonglass_material", 1.35, 1.4) as Material

	var root := Node3D.new()
	root.name = "StreetLamps"

	var post_mesh := _make_lamp_post_mesh(mat_post)
	var globe_mesh := _make_lamp_globe_mesh(mat_globe)

	var mm_post := MultiMesh.new()
	mm_post.transform_format = MultiMesh.TRANSFORM_3D
	mm_post.mesh = post_mesh
	mm_post.instance_count = lamps.size()

	var mm_globe := MultiMesh.new()
	mm_globe.transform_format = MultiMesh.TRANSFORM_3D
	mm_globe.mesh = globe_mesh
	mm_globe.instance_count = lamps.size()

	for i in range(lamps.size()):
		var L: Dictionary = lamps[i]
		var lx := float(L.get("x", 0.0))
		var lz := float(L.get("z", 0.0))
		var lry := float(L.get("ry", 0.0))
		var ly := float(h_fn.call(lx, lz))
		var xf := Transform3D(Basis(Vector3.UP, lry), Vector3(lx, ly - 0.12, lz))
		mm_post.set_instance_transform(i, xf)
		mm_globe.set_instance_transform(i, xf)

	var mmi_post := MultiMeshInstance3D.new()
	mmi_post.name = "LampPosts"
	mmi_post.multimesh = mm_post
	root.add_child(mmi_post)

	var mmi_globe := MultiMeshInstance3D.new()
	mmi_globe.name = "LampGlobes"
	mmi_globe.multimesh = mm_globe
	mmi_globe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mmi_globe)

	parent.add_child(root)
	return lamps.size()


static func add_lamp_lights(town_node: Node3D, laid_doc: Dictionary, h_fn: Callable, max_lights: int = 24) -> int:
	var lamps: Array = laid_doc.get("lamps", [])
	if lamps.is_empty():
		return 0
	# every lamp lights the ground, walls and trees round it at night through the town's lamp map (krator/lamp_glow.gd,
	# asset-pack study M3); the OmniLights below are the few real lights
	var heads: Array = []
	for L_v: Variant in lamps:
		var LL: Dictionary = L_v
		var hx := float(LL.get("x", 0.0))
		var hz := float(LL.get("z", 0.0))
		heads.append(Vector3(hx, float(h_fn.call(hx, hz)), hz) + Basis(Vector3.UP, float(LL.get("ry", 0.0))) * Vector3(0.0, 3.68, 0.52))
	KLampGlow.attach(town_node, heads)
	if max_lights <= 0:
		return 0
	var holder := Node3D.new()
	holder.name = "LampLights"
	var step := maxi(1, int(ceil(float(lamps.size()) / float(max_lights))))
	var n := 0
	for i in range(0, lamps.size(), step):
		if n >= max_lights:
			break
		var L: Dictionary = lamps[i]
		var lx := float(L.get("x", 0.0))
		var lz := float(L.get("z", 0.0))
		var lry := float(L.get("ry", 0.0))
		var ly := float(h_fn.call(lx, lz))
		var b := Basis(Vector3.UP, lry)
		var lt := OmniLight3D.new()
		lt.light_color = Color(1.0, 0.82, 0.52)
		lt.light_energy = 1.15
		lt.omni_range = 16.0
		lt.omni_attenuation = 1.35
		lt.shadow_enabled = false
		lt.distance_fade_enabled = true
		lt.distance_fade_begin = 70.0
		lt.distance_fade_length = 28.0
		lt.position = Vector3(lx, ly, lz) + b * Vector3(0.0, 3.68, 0.52)
		holder.add_child(lt)
		n += 1
	town_node.add_child(holder)
	return n


static func _make_lamp_post_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mat != null:
		st.set_material(mat)
	_add_prism(st, Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.72, 0.0), 0.17, 0.13, 8)
	_add_prism(st, Vector3(0.0, 0.72, 0.0), Vector3(0.0, 3.85, 0.0), 0.085, 0.055, 8)
	_add_prism(st, Vector3(0.0, 3.72, 0.0), Vector3(0.0, 3.92, 0.52), 0.045, 0.038, 6)
	_add_prism(st, Vector3(0.0, 3.35, 0.0), Vector3(0.0, 3.78, 0.34), 0.030, 0.028, 6)
	_add_prism(st, Vector3(0.0, 3.88, 0.52), Vector3(0.0, 4.02, 0.52), 0.20, 0.04, 8)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


static func _make_lamp_globe_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mat != null:
		st.set_material(mat)
	_add_prism(st, Vector3(0.0, 3.50, 0.52), Vector3(0.0, 3.68, 0.52), 0.09, 0.17, 8)
	_add_prism(st, Vector3(0.0, 3.68, 0.52), Vector3(0.0, 3.88, 0.52), 0.17, 0.14, 8)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


static func _add_quad_uv(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3) -> void:
	var u_len := p0.distance_to(p1) * 0.5
	var v_len := p1.distance_to(p2) * 0.5
	st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
	st.set_uv(Vector2(u_len, 0.0)); st.add_vertex(p1)
	st.set_uv(Vector2(u_len, v_len)); st.add_vertex(p2)
	st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
	st.set_uv(Vector2(u_len, v_len)); st.add_vertex(p2)
	st.set_uv(Vector2(0.0, v_len)); st.add_vertex(p3)


static func _add_disc(st: SurfaceTool, c: Vector3, r: float, sides: int) -> void:
	for i in range(sides):
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var p0 := c + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		var p1 := c + Vector3(cos(a1) * r, 0.0, sin(a1) * r)
		st.set_uv(Vector2(c.x, c.z) * 0.45); st.add_vertex(c)
		st.set_uv(Vector2(p0.x, p0.z) * 0.45); st.add_vertex(p0)
		st.set_uv(Vector2(p1.x, p1.z) * 0.45); st.add_vertex(p1)


static func _add_disc_water(st: SurfaceTool, c: Vector3, r: float, sides: int) -> void:
	for i in range(sides):
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var p0 := c + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		var p1 := c + Vector3(cos(a1) * r, 0.0, sin(a1) * r)
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(c)
		st.set_uv(Vector2(0.5 + 0.5 * cos(a0), 0.5 + 0.5 * sin(a0))); st.add_vertex(p0)
		st.set_uv(Vector2(0.5 + 0.5 * cos(a1), 0.5 + 0.5 * sin(a1))); st.add_vertex(p1)


static func _add_rect_water(st: SurfaceTool, c: Vector3, w: float, d: float) -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	var p00 := c + Vector3(-hw, 0.0, -hd)
	var p10 := c + Vector3(hw, 0.0, -hd)
	var p11 := c + Vector3(hw, 0.0, hd)
	var p01 := c + Vector3(-hw, 0.0, hd)
	st.set_normal(Vector3.UP)
	st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p00)
	st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p10)
	st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p11)
	st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p00)
	st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p11)
	st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p01)


static func _add_annulus_top(st: SurfaceTool, c: Vector3, r_in: float, r_out: float, sides: int) -> void:
	for i in range(sides):
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var i0 := c + Vector3(cos(a0) * r_in, 0.0, sin(a0) * r_in)
		var i1 := c + Vector3(cos(a1) * r_in, 0.0, sin(a1) * r_in)
		var o0 := c + Vector3(cos(a0) * r_out, 0.0, sin(a0) * r_out)
		var o1 := c + Vector3(cos(a1) * r_out, 0.0, sin(a1) * r_out)
		st.set_uv(Vector2(i0.x, i0.z) * 0.5); st.add_vertex(i0)
		st.set_uv(Vector2(o0.x, o0.z) * 0.5); st.add_vertex(o0)
		st.set_uv(Vector2(o1.x, o1.z) * 0.5); st.add_vertex(o1)
		st.set_uv(Vector2(i0.x, i0.z) * 0.5); st.add_vertex(i0)
		st.set_uv(Vector2(o1.x, o1.z) * 0.5); st.add_vertex(o1)
		st.set_uv(Vector2(i1.x, i1.z) * 0.5); st.add_vertex(i1)


static func _add_ring_wall(st: SurfaceTool, c0: Vector3, c1: Vector3, r0: float, r1: float, sides: int) -> void:
	var h := c0.distance_to(c1)
	for i in range(sides):
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var b0 := c0 + Vector3(cos(a0) * r0, 0.0, sin(a0) * r0)
		var b1 := c0 + Vector3(cos(a1) * r0, 0.0, sin(a1) * r0)
		var t0 := c1 + Vector3(cos(a0) * r1, 0.0, sin(a0) * r1)
		var t1 := c1 + Vector3(cos(a1) * r1, 0.0, sin(a1) * r1)
		var u0 := float(i) / float(sides) * r0 * TAU * 0.45
		var u1 := float(i + 1) / float(sides) * r0 * TAU * 0.45
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(b0)
		st.set_uv(Vector2(u0, h)); st.add_vertex(t0)
		st.set_uv(Vector2(u1, h)); st.add_vertex(t1)
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(b0)
		st.set_uv(Vector2(u1, h)); st.add_vertex(t1)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(b1)


static func _add_ring_wall_inward(st: SurfaceTool, c0: Vector3, c1: Vector3, r: float, sides: int) -> void:
	var h := c0.distance_to(c1)
	for i in range(sides):
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var b0 := c0 + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		var b1 := c0 + Vector3(cos(a1) * r, 0.0, sin(a1) * r)
		var t0 := c1 + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		var t1 := c1 + Vector3(cos(a1) * r, 0.0, sin(a1) * r)
		var u0 := float(i) / float(sides) * r * TAU * 0.45
		var u1 := float(i + 1) / float(sides) * r * TAU * 0.45
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(b0)
		st.set_uv(Vector2(u1, h)); st.add_vertex(t1)
		st.set_uv(Vector2(u0, h)); st.add_vertex(t0)
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(b0)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(b1)
		st.set_uv(Vector2(u1, h)); st.add_vertex(t1)


static func _add_hollow_rect_tier(st_wall: SurfaceTool, st_top: SurfaceTool, c: Vector3, w_out: float, d_out: float, w_in: float, d_in: float, y0: float, y1: float) -> void:
	var t_n := (d_out - d_in) * 0.5
	var t_w := (w_out - w_in) * 0.5
	var yc := (y0 + y1) * 0.5
	var yh := y1 - y0
	# 4 solid perimeter blocks forming a watertight hollow rectangular ring (no overlap on corners)
	_add_tier_block(st_wall, st_top, Vector3(c.x, yc, c.z - d_out * 0.5 + t_n * 0.5), Vector3(w_out, yh, t_n))
	_add_tier_block(st_wall, st_top, Vector3(c.x, yc, c.z + d_out * 0.5 - t_n * 0.5), Vector3(w_out, yh, t_n))
	_add_tier_block(st_wall, st_top, Vector3(c.x - w_out * 0.5 + t_w * 0.5, yc, c.z), Vector3(t_w, yh, d_in))
	_add_tier_block(st_wall, st_top, Vector3(c.x + w_out * 0.5 - t_w * 0.5, yc, c.z), Vector3(t_w, yh, d_in))


static func _add_tier_block(st_wall: SurfaceTool, st_top: SurfaceTool, c: Vector3, sz: Vector3) -> void:
	_add_box(st_wall, Vector3(c.x, c.y - 0.03, c.z), Vector3(sz.x, maxf(0.05, sz.y - 0.06), sz.z))
	_add_box(st_top, Vector3(c.x, c.y + sz.y * 0.5 - 0.03, c.z), Vector3(sz.x + 0.04, 0.06, sz.z + 0.04))


static func _add_box(st: SurfaceTool, c: Vector3, sz: Vector3) -> void:
	_add_oriented_box(st, c, sz, 0.0)


static func _add_oriented_box(st: SurfaceTool, c: Vector3, sz: Vector3, yaw: float) -> void:
	var b := Basis(Vector3.UP, yaw)
	var hx := sz.x * 0.5
	var hy := sz.y * 0.5
	var hz := sz.z * 0.5
	var pts := [
		c + b * Vector3(-hx, -hy, -hz),
		c + b * Vector3(hx, -hy, -hz),
		c + b * Vector3(hx, -hy, hz),
		c + b * Vector3(-hx, -hy, hz),
		c + b * Vector3(-hx, hy, -hz),
		c + b * Vector3(hx, hy, -hz),
		c + b * Vector3(hx, hy, hz),
		c + b * Vector3(-hx, hy, hz),
	]
	var quads := [
		[4, 5, 6, 7], # top (+Y)
		[0, 1, 5, 4], # -Z
		[1, 2, 6, 5], # +X
		[2, 3, 7, 6], # +Z
		[3, 0, 4, 7], # -X
	]
	for q: Array in quads:
		var p0: Vector3 = pts[q[0]]
		var p1: Vector3 = pts[q[1]]
		var p2: Vector3 = pts[q[2]]
		var p3: Vector3 = pts[q[3]]
		var u_len := p0.distance_to(p1) * 0.5
		var v_len := p1.distance_to(p2) * 0.5
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
		st.set_uv(Vector2(u_len, 0.0)); st.add_vertex(p1)
		st.set_uv(Vector2(u_len, v_len)); st.add_vertex(p2)
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
		st.set_uv(Vector2(u_len, v_len)); st.add_vertex(p2)
		st.set_uv(Vector2(0.0, v_len)); st.add_vertex(p3)


static func _add_prism(st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float, sides: int) -> void:
	var axis := (p1 - p0).normalized()
	var ref := Vector3.FORWARD if absf(axis.dot(Vector3.UP)) > 0.92 else Vector3.UP
	var u := axis.cross(ref).normalized()
	var v := axis.cross(u).normalized()
	var h := p0.distance_to(p1)
	for i in range(sides):
		var a0 := TAU * float(i) / float(sides)
		var a1 := TAU * float(i + 1) / float(sides)
		var d0 := u * cos(a0) + v * sin(a0)
		var d1 := u * cos(a1) + v * sin(a1)
		var b0 := p0 + d0 * r0
		var b1 := p0 + d1 * r0
		var t1 := p1 + d1 * r1
		var t0 := p1 + d0 * r1
		var u0 := float(i) / float(sides)
		var u1 := float(i + 1) / float(sides)
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(b0)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(b1)
		st.set_uv(Vector2(u1, h)); st.add_vertex(t1)
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(b0)
		st.set_uv(Vector2(u1, h)); st.add_vertex(t1)
		st.set_uv(Vector2(u0, h)); st.add_vertex(t0)
		st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(p1)
		st.set_uv(Vector2(u1, 1.0)); st.add_vertex(t1)
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(t0)
