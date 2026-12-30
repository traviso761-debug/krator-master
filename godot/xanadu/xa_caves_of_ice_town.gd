extends RefCounted
## Self-contained, relocatable Godot-native builder for The Caves of Ice Sanctuary (`er.caves`).
## All lots, ways, meltwater rill, lamps, hero stations (`dlv_ancient_cell_door_socket_rig`,
## `dlv_expedition_camp_map_brazier_rig`), and delve/trailside setpieces (`Ruin_AncientDoorPoweredCyan`,
## `Longsong_QuietVaultStele`, `Pilgrim_XanaduCircuitChortenPillar`) live in the unit's own local frame `(0, 0)`,
## seated against a live `ext_height(x, z)` callable so the unit can be dropped at ANY `[x, z]` pin later.

const _GlbTexShare := preload("res://krator/glb_tex_share.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")

const DATA_DIR := "res://data/caves-of-ice"

var laid: Dictionary = {}
var ground_meta: Dictionary = {}
var _h_q := PackedByteArray()
var _nx := 0
var _nz := 0
var _x0 := -160.0
var _z0 := -160.0
var _step := 4.0
var datum_m := -315.0
var stats := {}


func load_data(dir: String = DATA_DIR) -> bool:
	var l_p := dir + "/site-laid.json"
	var gm_p := dir + "/site-ground.json"
	var gb_p := dir + "/site-ground.bin"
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
	_x0 = float(ground_meta.get("x0", -160.0))
	_z0 = float(ground_meta.get("z0", -160.0))
	_step = float(ground_meta.get("step", 4.0))
	return _nx > 1 and _nz > 1 and _h_q.size() >= _nx * _nz * 2


func _grid_y(ix: int, iz: int) -> float:
	var cx := clampi(ix, 0, _nx - 1)
	var cz := clampi(iz, 0, _nz - 1)
	var q := _h_q.decode_s16((cz * _nx + cx) * 2)
	var hv := 0.0 if q == -32768 else float(q) * 0.1
	var gx := _x0 + float(cx) * _step
	var gz := _z0 + float(cz) * _step
	if absf(gx) <= 10.0 and gz >= 16.0 and gz <= 36.0:
		hv = minf(hv, -0.85)
	return datum_m + hv


func height_at(x: float, z: float) -> float:
	if _nx <= 1 or _nz <= 1:
		return datum_m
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


func resolved_lots(h_fn: Callable) -> Array:
	var out: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ry := float(L.get("ry", 0.0))
		var w := float(L.get("w", 8.0))
		var d := float(L.get("d", 8.0))
		if str(L.get("key", "")) == "xa_ice_cave":
			# Seat cavern floor flush with mouth threshold so the walker enters cleanly; hollow walk-in cavern!
			var fx := sin(ry)
			var fz := cos(ry)
			L["y"] = float(h_fn.call(lx + fx * 11.8, lz + fz * 11.8)) + 0.05
			L["gate"] = false
			L["hollow_cave"] = true
		else:
			var hi := float(h_fn.call(lx, lz))
			var c := cos(ry)
			var s := sin(ry)
			for sx: float in [-0.45, 0.45]:
				for sz: float in [-0.45, 0.45]:
					var qx := lx + sx * w * c + sz * d * s
					var qz := lz - sx * w * s + sz * d * c
					hi = maxf(hi, float(h_fn.call(qx, qz)))
			L["y"] = hi + 0.06
		out.append(L)
	return out


func new_city() -> KratorMultikitCity:
	var dummy: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		dummy.append((L_v as Dictionary).duplicate())
	return XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), dummy)


static func warm_materials() -> void:
	XaPbrMaterials.get_palette()


func build(parent: Node3D, p_city: KratorMultikitCity = null, ext_height: Callable = Callable()) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	var city: KratorMultikitCity = p_city if p_city != null else new_city()
	var plots := resolved_lots(h_fn)
	var ways: Array = laid.get("ways", [])
	var cave_y := -INF
	for Lp_v: Variant in plots:
		var Lp: Dictionary = Lp_v
		if str(Lp.get("key", "")) == "xa_ice_cave":
			cave_y = float(Lp["y"])
			break
	var surf_h: Callable = func(x: float, z: float) -> float:
		var gh := float(h_fn.call(x, z))
		if cave_y > -1.0e8 and absf(x) <= 9.5 and z >= 14.0 and z <= 35.0:
			return maxf(gh, cave_y + 0.04)
		return gh

	var st := XsLakeTownBuild.build_buildings(parent, plots, city, h_fn, ways)
	st["ways"] = XsLakeTownBuild.build_ways(parent, ways, surf_h, plots)
	st["stations"] = _build_stations(parent, surf_h)
	st["setpieces"] = _build_setpieces(parent, surf_h)
	st["rill_segments"] = _build_meltwater_rill(parent, surf_h)
	st["build_ms"] = Time.get_ticks_msec() - t0
	stats = st
	return st


func _build_stations(parent: Node3D, h_fn: Callable) -> int:
	var root := Node3D.new()
	root.name = "HeroStations"
	parent.add_child(root)
	var cnt := 0
	for s_v: Variant in (laid.get("stations", []) as Array):
		var s: Dictionary = s_v
		var sx := float(s["x"])
		var sz := float(s["z"])
		var e := float(s.get("half", 1.1))
		var y := float(h_fn.call(sx, sz))
		for o: Vector2 in [Vector2(-e, -e), Vector2(e, -e), Vector2(e, e), Vector2(-e, e)]:
			y = minf(y, float(h_fn.call(sx + o.x, sz + o.y)))
		y += float(s.get("y_off", 0.0))
		var rig: Node3D = KratorHeroStationRig.make(str(s["id"]), Transform3D(Basis(Vector3.UP, float(s.get("ry", 0.0))), Vector3(sx, y - 0.02, sz)))
		if rig != null:
			rig.name = str(s.get("name", s["id"]))
			root.add_child(rig)
			cnt += 1
	return cnt


static func extract_glb_node(glb_path: String, root_name: String) -> Node3D:
	if not FileAccess.file_exists(glb_path):
		return null
	var f := FileAccess.open(glb_path, FileAccess.READ)
	if f == null or f.get_length() < 256 or f.get_buffer(4) != PackedByteArray([0x67, 0x6C, 0x54, 0x46]):
		return null
	f.close()
	var doc := GLTFDocument.new()
	var gst := GLTFState.new()
	var tex_h := _GlbTexShare.image_hashes(glb_path)
	preload("res://krator/glb_mips.gd").want(gst)
	if doc.append_from_file(glb_path, gst) != OK:
		return null
	_GlbTexShare.share(gst, tex_h)
	# one prop of a world kit: generate that subtree only, not every prop in the file (perf pass 2026-12-11)
	var pruned := _GlbTexShare.keep_only_node(gst, root_name)
	var sc: Node = doc.generate_scene(gst)
	if sc == null:
		return null
	XaInteriorBuilder.sanitize_runtime_gltf(sc)
	if root_name.is_empty():
		return sc as Node3D
	if pruned and sc.get_child_count() == 1 and sc.get_child(0) is Node3D:
		var only := sc.get_child(0) as Node3D
		sc.remove_child(only)
		sc.free()
		return only
	var target := sc.find_child(root_name, true, false)
	if target == null:
		target = sc.find_child(root_name.validate_node_name(), true, false)
	if target != null and target is Node3D and target != sc:
		var p := target.get_parent()
		if p != null:
			p.remove_child(target)
		sc.free()
		return target as Node3D
	return sc as Node3D


func _build_setpieces(parent: Node3D, h_fn: Callable) -> int:
	var root := Node3D.new()
	root.name = "Setpieces"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "SetpieceColliders"
	root.add_child(body)
	var cnt := 0
	for sp_v: Variant in (laid.get("setpieces", []) as Array):
		var sp: Dictionary = sp_v
		var n3 := extract_glb_node(str(sp["glb"]), str(sp.get("root", "")))
		if n3 == null:
			continue
		var sx := float(sp["x"])
		var sz := float(sp["z"])
		var ry := float(sp.get("ry", 0.0))
		var sy := float(h_fn.call(sx, sz)) + float(sp.get("y_off", 0.0))
		n3.name = str(sp.get("name", "Setpiece_%d" % cnt))
		n3.position = Vector3(sx, sy, sz)
		n3.rotation = Vector3(0.0, ry, 0.0)
		root.add_child(n3)
		var bx: Array = sp.get("box", [2.0, 2.5, 2.0])
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(float(bx[0]), float(bx[1]), float(bx[2]))
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(sx, sy + bs.size.y * 0.5, sz))
		body.add_child(cs)
		cnt += 1
	return cnt


## the meltwater rill: one flowing ribbon down the laid line (krator/water_bake.gd stream_mesh: its current down its heights,
## white water where it steps, narrows or runs over stones), 1.8 m of water 0.10 m over the cave's floor. Returns its rows
## (the box segments it was drawn as before: one a leg, no current; --no-water-bake keeps an even current, no white water)
func _build_meltwater_rill(parent: Node3D, h_fn: Callable) -> int:
	var pts: Array = laid.get("meltwater_rill", [])
	if pts.size() < 2:
		return 0
	var root := Node3D.new()
	root.name = "MeltwaterRill"
	parent.add_child(root)
	var surf := func(x: float, z: float) -> float:
		return float(h_fn.call(x, z)) + 0.10
	var m := KWaterBake.stream_mesh(pts, 1.8, surf, h_fn, 2.0, 5, 0.08)
	if m == null:
		return 0
	var mat := ShaderMaterial.new()
	mat.shader = FLOW_SHADER
	mat.set_shader_parameter("shallow", Vector3(0.16, 0.56, 0.72))
	mat.set_shader_parameter("deep", Vector3(0.03, 0.14, 0.20))
	mat.set_shader_parameter("roughness", 0.05)
	mat.set_shader_parameter("margin", 0.3)
	mat.set_shader_parameter("use_bake", KWaterBake.on())
	if m.has_meta("flow_tex"):
		KWaterBake.flow_tex_material(mat, m.get_meta("flow_tex"))
	var mi := MeshInstance3D.new()
	mi.name = "RillWater"
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return m.surface_get_array_len(0) / 5


static func add_lamp_lights(parent: Node3D, p_laid: Dictionary, h_fn: Callable) -> void:
	var ice_light := OmniLight3D.new()
	ice_light.name = "CavernIceGlow"
	ice_light.light_color = Color(0.45, 0.85, 0.98)
	ice_light.light_energy = 1.65
	ice_light.omni_range = 24.0
	ice_light.position = Vector3(0.0, float(h_fn.call(0.0, 14.0)) + 3.8, 22.0)
	parent.add_child(ice_light)

	var idx := 0
	for lp_v: Variant in (p_laid.get("lamps", []) as Array):
		var lp: Array = lp_v
		var lx := float(lp[0])
		var lz := float(lp[1])
		var ly := float(h_fn.call(lx, lz)) + 2.6
		var om := OmniLight3D.new()
		om.name = "SanctuaryLamp_%d" % idx
		om.light_color = Color(1.0, 0.78, 0.45)
		om.light_energy = 0.85
		om.omni_range = 14.0
		om.position = Vector3(lx, ly, lz)
		parent.add_child(om)
		idx += 1
