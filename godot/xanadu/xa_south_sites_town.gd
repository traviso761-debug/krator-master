extends RefCounted
## Unified Godot-native builder for the 8 Lake Erehwon Island & South-Shore Rim Sites (`res://data/south-sites/`):
##   1. `gret_ail`     — Grēṭ-Āil (`sgretail0001`): Order of the Azure Dream Head Monastery & Summit High Kora
##   2. `bay_isle`     — Bē-Āil (`xl.bay-isle`): Sultan's Stone-Walled Fishponds & Royal Char-Bagh Pavilion
##   3. `west_isle`    — Wesṭ-Āil (`xl.west-isle`): Fishermen's Isle off Chāph-Phlēl
##   4. `east_isle`    — Lāiṭ-Hāus (`xl.east-isle`): East-Channel Reef Bastion, Lighthouse & Customs Islet
##   5. `flashing_eye` — Red Monastery / Order of the Flashing Eye (`sflasheye01`): 3-Terrace Lip House & Way of Shrines
##   6. `beacon`       — The Beacon / Yellow Monastery (`sbeacon00001`): Sultan's Watch Fort, 18 m Lamp Plinth & Gold Order House
##   7. `march_west`   — West Watch Fort (`smarchw0001`): Western Scarp Bastion & Frontier Garrison
##   8. `march_south`  — South Watch Fort (`smarchs0001`): Gold March Road Fortress

const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaCavesOfIceTown := preload("res://xanadu/xa_caves_of_ice_town.gd")
const KitDoors := preload("res://krator/kit_doors.gd")

const DATA_ROOT := "res://data/south-sites"
const LAKE_LVL := -520.0

var site_id := ""
var laid: Dictionary = {}
var ground_meta: Dictionary = {}
var _h_q := PackedByteArray()
var _nx := 0
var _nz := 0
var _x0 := -200.0
var _z0 := -200.0
var _step := 4.0
var _datum_m := LAKE_LVL
var stats := {}


func load_site(p_site_id: String, root_dir: String = DATA_ROOT) -> bool:
	site_id = p_site_id
	var l_p := "%s/%s-laid.json" % [root_dir, site_id]
	if not FileAccess.file_exists(l_p):
		return false
	var ld: Variant = JSON.parse_string(FileAccess.get_file_as_string(l_p))
	if not (ld is Dictionary):
		return false
	laid = ld as Dictionary
	var fr: Dictionary = laid.get("frame", {})
	_datum_m = float(fr.get("datum_m", LAKE_LVL))

	var gm_p := "%s/%s-ground.json" % [root_dir, site_id]
	var gb_p := "%s/%s-ground.bin" % [root_dir, site_id]
	if FileAccess.file_exists(gm_p) and FileAccess.file_exists(gb_p):
		var gd: Variant = JSON.parse_string(FileAccess.get_file_as_string(gm_p))
		if gd is Dictionary:
			ground_meta = gd as Dictionary
			_h_q = FileAccess.get_file_as_bytes(gb_p)
			_nx = int(ground_meta.get("nx", 0))
			_nz = int(ground_meta.get("nz", 0))
			_x0 = float(ground_meta.get("x0", -200.0))
			_z0 = float(ground_meta.get("z0", -200.0))
			_step = float(ground_meta.get("step", 4.0))
			_datum_m = float(ground_meta.get("datum_m", _datum_m))
	return true


func _grid_y(ix: int, iz: int) -> float:
	var cx := clampi(ix, 0, _nx - 1)
	var cz := clampi(iz, 0, _nz - 1)
	var q := _h_q.decode_s16((cz * _nx + cx) * 2)
	return _datum_m + (0.0 if q == -32768 else float(q) * 0.1)


func height_at(x: float, z: float) -> float:
	if _nx <= 1 or _nz <= 1 or _h_q.size() < _nx * _nz * 2:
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


static func proto_lots_for_laid(p_laid: Dictionary) -> Array:
	var out: Array = []
	for L_v: Variant in (p_laid.get("lots", []) as Array):
		out.append((L_v as Dictionary).duplicate())
	for b_v: Variant in (p_laid.get("boats", []) as Array):
		var b: Dictionary = (b_v as Dictionary).duplicate()
		if not b.has("kit"):
			b["kit"] = "xanadu"
		if not b.has("v"):
			b["v"] = 0
		out.append(b)
	return out


static func warm_materials() -> void:
	XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	if hlp != null:
		hlp.call("make_moonglass_material", 1.35, 1.4)


func split_and_resolve_lots(h_fn: Callable) -> Dictionary:
	var bldgs: Array = []
	var gardens: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ry := float(L.get("ry", 0.0))
		var w := float(L.get("w", 8.0))
		var d := float(L.get("d", 8.0))
		var k := str(L.get("key", ""))
		if bool(L.get("garden", false)):
			gardens.append(L)
			continue
		var mode := str(L.get("y_mode", "abs"))
		if mode == "water":
			L["y"] = LAKE_LVL + float(L.get("y", 0.0))
		elif mode == "datum":
			L["y"] = _datum_m + float(L.get("y", 0.0))
		elif mode == "live_center":
			L["y"] = float(h_fn.call(lx, lz)) + float(L.get("y_off", 0.06))
		elif mode == "live":
			var hi := float(h_fn.call(lx, lz))
			var lo := hi
			var ca := cos(ry)
			var sa := sin(ry)
			for sx: float in [-0.42, 0.42]:
				for sz: float in [-0.42, 0.42]:
					var qx := lx + sx * w * ca + sz * d * sa
					var qz := lz - sx * w * sa + sz * d * ca
					var gh := float(h_fn.call(qx, qz))
					hi = maxf(hi, gh)
					lo = minf(lo, gh)
			var blend := float(L.get("slope_blend", 0.78))
			L["y"] = lerpf(lo, hi, blend) + float(L.get("y_off", 0.06))
			L["base"] = minf(lo, float(L["y"]))
		else:
			# "abs": y is already absolute elevation in metres
			L["y"] = float(L.get("y", _datum_m))
			if L.has("base"):
				L["base"] = float(L["base"])

		# Keep gates & waterfront landings cleanly seated on live walkable surface
		if bool(L.get("gate", false)) and mode != "abs":
			L["y"] = float(h_fn.call(lx, lz)) + 0.04
		elif k in ["xa_quay", "xa_harbour_quay"] and mode != "abs":
			L["y"] = maxf(float(L["y"]), LAKE_LVL + 1.85)
		elif k in ["xa_ghat", "qb_ghats"] and mode != "abs":
			L["y"] = LAKE_LVL + 0.30
		bldgs.append(L)
	return {"buildings": bldgs, "gardens": gardens}


func boat_lots(h_fn: Callable) -> Array:
	var out: Array = []
	for b_v: Variant in (laid.get("boats", []) as Array):
		var b: Dictionary = (b_v as Dictionary).duplicate()
		if not b.has("kit"):
			b["kit"] = "xanadu"
		if not b.has("v"):
			b["v"] = 0
		if bool(b.get("beached", false)):
			b["y"] = maxf(LAKE_LVL + 0.12, float(h_fn.call(float(b["x"]), float(b["z"]))) + 0.08)
		else:
			b["y"] = LAKE_LVL + float(b.get("y", 0.08))
		out.append(b)
	return out


func build(parent: Node3D, city: KratorMultikitCity, ext_height: Callable = Callable()) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	var sp := split_and_resolve_lots(h_fn)
	var bldg_lots: Array = sp["buildings"]
	var garden_lots: Array = sp["gardens"]
	var ways: Array = laid.get("ways", [])

	var st := XsLakeTownBuild.build_buildings(parent, bldg_lots, city, h_fn, ways)
	st["open_gates"] = _open_gate_portals(parent, bldg_lots)
	var g_rep := _build_garden_tiles(parent, garden_lots, city, h_fn)
	st["garden_lots_placed"] = int(g_rep.get("standing_lots", 0))
	st["garden_massing_lots"] = int(g_rep.get("massing_lots", 0))
	st["lots_placed"] = int(st.get("lots_placed", 0)) + int(st["garden_lots_placed"])
	st["massing_lots"] = int(st.get("massing_lots", 0)) + int(st["garden_massing_lots"])

	var boats := boat_lots(h_fn)
	if not boats.is_empty():
		var boat_root := city.build_plan({"lots": boats}, {})
		boat_root.name = "Boats"
		parent.add_child(boat_root)
		var brep: Dictionary = boat_root.get_meta("report", {})
		st["boats_placed"] = int(brep.get("standing_lots", 0))
		st["massing_lots"] = int(st["massing_lots"]) + int(brep.get("massing_lots", 0))

	st["ways"] = XsLakeTownBuild.build_ways(parent, ways, h_fn, bldg_lots)
	st["masonry"] = _build_custom_masonry(parent, h_fn)
	st["stairs"] = _build_walkable_stairs(parent, h_fn)
	st["rope_bridges"] = _build_rope_bridges(parent, h_fn)
	st["stations"] = _build_stations(parent, h_fn)
	st["setpieces"] = _build_setpieces(parent, h_fn)
	st["lamps"] = _build_lamp_posts(parent, h_fn)
	st["build_ms"] = Time.get_ticks_msec() - t0
	stats = st
	return st


## Swing gatehouse & walk-through fortress portal leaves open (`KitDoors._pose_entry`) and clear blocking `DoorBody` colliders
## so public monastery gates & march fortress portals are physically and visually open.
func _open_gate_portals(parent: Node3D, bldg_lots: Array) -> int:
	var bldgs := parent.get_node_or_null("Buildings")
	if bldgs == null:
		return 0
	var gate_lots: Array = []
	for L_v: Variant in bldg_lots:
		var L: Dictionary = L_v
		if bool(L.get("gate", false)) or bool(L.get("walk_through", false)):
			gate_lots.append(L)
	if gate_lots.is_empty():
		return 0
	var opened := 0
	for sb_n: Node in bldgs.find_children("*", "StaticBody3D", true, false):
		var sb := sb_n as StaticBody3D
		if not sb.has_meta("krator_door_entry"):
			continue
		var ent: Dictionary = sb.get_meta("krator_door_entry")
		var rec: Dictionary = ent.get("rec", {})
		var at_arr: Array = rec.get("at", [])
		if at_arr.size() < 3:
			continue
		var dp := Vector2(float(at_arr[0]), float(at_arr[2]))
		var eid := str(ent.get("id", ""))
		for L_v: Variant in gate_lots:
			var L: Dictionary = L_v
			var lid := str(L.get("id", ""))
			var matched := lid != "" and eid.begins_with(lid + "_d")
			if not matched:
				var d := dp - Vector2(float(L["x"]), float(L["z"]))
				var ry := float(L.get("ry", 0.0))
				var ca := cos(ry)
				var sa := sin(ry)
				var ux := absf(d.x * ca - d.y * sa)
				var uz := absf(d.x * sa + d.y * ca)
				matched = ux <= float(L.get("w", 10.0)) * 0.62 + 2.0 and uz <= float(L.get("d", 10.0)) * 0.62 + 2.0
			if matched:
				ent["locked"] = false
				ent["open"] = 1.0
				ent["target"] = 1.0
				KitDoors._pose_entry(ent)
				sb.collision_layer = 0
				opened += 1
				break
	return opened


func _build_garden_tiles(parent: Node3D, garden_lots: Array, city: KratorMultikitCity, h_fn: Callable) -> Dictionary:
	if garden_lots.is_empty():
		return {"standing_lots": 0, "massing_lots": 0}
	for L_v: Variant in garden_lots:
		var L: Dictionary = L_v
		var lx := float(L["x"])
		var lz := float(L["z"])
		var g_hi := float(h_fn.call(lx, lz))
		var g_lo := g_hi
		for ox: float in [-3.6, 3.6]:
			for oz: float in [-3.6, 3.6]:
				var gh := float(h_fn.call(lx + ox, lz + oz))
				g_hi = maxf(g_hi, gh)
				g_lo = minf(g_lo, gh)
		if str(L.get("y_mode", "live")) == "abs" and L.has("y"):
			L["y"] = float(L["y"])
		else:
			L["y"] = lerpf(g_lo, g_hi, 0.65) + 0.08
		L["_g_lo"] = g_lo

	var groot := city.build_plan({"lots": garden_lots}, {})
	groot.name = "GardenTiles"
	parent.add_child(groot)

	var pal := XaPbrMaterials.get_palette()
	var mat_stone: Material = pal.get("terrace_stone") as Material
	var st_tool := SurfaceTool.new()
	st_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var skirt_n := 0
	var body := StaticBody3D.new()
	body.name = "GardenColliders"
	parent.add_child(body)

	for L_v: Variant in garden_lots:
		var L: Dictionary = L_v
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := float(L["y"])
		var ry := float(L.get("ry", 0.0))
		var w := float(L.get("w", 8.0))
		var d := float(L.get("d", 8.0))
		var g_lo := float(L.get("_g_lo", ly))
		var basis := Basis(Vector3.UP, ry)
		var gkey := str(L.get("key", ""))
		if ly - g_lo > 0.14 and gkey != "xa_screen_wall":
			_append_box_full(st_tool, Vector3(lx, 0.0, lz), basis, w, d, g_lo - 0.5, ly - 0.03)
			skirt_n += 1
		if gkey == "xa_screen_wall":
			var sw_cs := CollisionShape3D.new()
			var sw_bs := BoxShape3D.new()
			sw_bs.size = Vector3(w, 2.4, 0.55)
			sw_cs.shape = sw_bs
			sw_cs.transform = Transform3D(basis, Vector3(lx, ly + 1.2, lz))
			body.add_child(sw_cs)
		elif gkey == "xa_garden_gate":
			for s_jg: float in [-1.0, 1.0]:
				var jg_cs := CollisionShape3D.new()
				var jg_bs := BoxShape3D.new()
				jg_bs.size = Vector3(2.1, 5.4, 2.8)
				jg_cs.shape = jg_bs
				jg_cs.transform = Transform3D(basis, Vector3(lx, 0.0, lz) + basis * Vector3(s_jg * 2.95, ly + 2.7, 0.0))
				body.add_child(jg_cs)
		else:
			var gd_cs := CollisionShape3D.new()
			var gd_bs := BoxShape3D.new()
			gd_bs.size = Vector3(w, 0.30, d)
			gd_cs.shape = gd_bs
			gd_cs.transform = Transform3D(basis, Vector3(lx, ly - 0.14, lz))
			body.add_child(gd_cs)

	if skirt_n > 0:
		st_tool.generate_normals()
		var smi := MeshInstance3D.new()
		smi.name = "GardenSkirts"
		smi.mesh = st_tool.commit()
		smi.material_override = mat_stone
		parent.add_child(smi)

	return groot.get_meta("report", {}) as Dictionary


## Custom architectural masonry blocks:
##   - Bē-Āil stone-walled fishpond sea-pens & flagstone walkways
##   - The Beacon's 18 m battered ashlar Lamp Plinth & gilt roof chapel
##   - Lāiṭ-Hāus's dressed-ashlar reef seawall bastion
##   - Flashing Eye's 6 columnar basalt stacks under the Way of Shrines
##   - Grēṭ-Āil & Flashing Eye stepped terrace retaining walls
func _build_custom_masonry(parent: Node3D, h_fn: Callable) -> int:
	var blocks: Array = laid.get("masonry", [])
	if blocks.is_empty():
		return 0
	var pal := XaPbrMaterials.get_palette()
	var root := Node3D.new()
	root.name = "Masonry"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "MasonryColliders"
	root.add_child(body)

	var by_mat := {}
	var cnt := 0
	for b_v: Variant in blocks:
		var B: Dictionary = b_v
		var mkey := str(B.get("mat", "terrace_stone"))
		if not by_mat.has(mkey):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			by_mat[mkey] = st
		var st_m: SurfaceTool = by_mat[mkey]
		var bx := float(B["x"])
		var bz := float(B["z"])
		var ry := float(B.get("ry", 0.0))
		var w := float(B["w"])
		var d := float(B["d"])
		var y0 := float(B.get("y0", 0.0))
		var y1 := float(B.get("y1", 2.0))
		if str(B.get("y_mode", "abs")) == "live":
			var gh := float(h_fn.call(bx, bz))
			y0 = gh + float(B.get("y0_off", -1.2))
			y1 = gh + float(B.get("y1_off", 1.2))
		elif str(B.get("y_mode", "abs")) == "live_top":
			var gh2 := float(h_fn.call(bx, bz))
			y0 = minf(float(B.get("y0", gh2 - 3.0)), gh2 - 1.5)
			y1 = float(B["y1"])
		var basis := Basis(Vector3.UP, ry)
		var batter := float(B.get("batter", 0.0))
		_append_box_full(st_m, Vector3(bx, 0.0, bz), basis, w, d, y0, y1, batter)
		if bool(B.get("collide", true)):
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(w, maxf(0.25, y1 - y0), d)
			cs.shape = bs
			cs.transform = Transform3D(basis, Vector3(bx, (y0 + y1) * 0.5, bz))
			body.add_child(cs)
		cnt += 1

	for mkey_v: Variant in by_mat.keys():
		var mk := str(mkey_v)
		var st_done: SurfaceTool = by_mat[mk]
		st_done.generate_normals()
		var mi := MeshInstance3D.new()
		mi.name = "Masonry_" + mk
		mi.mesh = st_done.commit()
		var mat: Material = pal.get(mk, pal.get("terrace_stone")) as Material
		if mk == "gilt_gold":
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.86, 0.68, 0.22)
			gm.metallic = 0.88
			gm.roughness = 0.24
			mat = gm
		elif mk == "crimson_band":
			var cm := StandardMaterial3D.new()
			cm.albedo_color = Color(0.46, 0.09, 0.08)
			cm.roughness = 0.78
			mat = cm
		mi.material_override = mat
		root.add_child(mi)
	return cnt


## Walkable dressed-stone stair flights (`stairs`: `[{a:[x,z], b:[x,z], y0, y1, w, landings}]`)
## Builds crisp stepped flagstone treads + stone cheek walls + a smooth inclined `BoxShape3D` ramp collider
## so `CharacterBody3D` walks effortlessly up/down every monastery & fort flight.
func _build_walkable_stairs(parent: Node3D, h_fn: Callable) -> int:
	var flights: Array = laid.get("stairs", [])
	if flights.is_empty():
		return 0
	var pal := XaPbrMaterials.get_palette()
	var root := Node3D.new()
	root.name = "StoneStairs"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "StoneStairColliders"
	root.add_child(body)

	var st_step := SurfaceTool.new()
	st_step.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_wall := SurfaceTool.new()
	st_wall.begin(Mesh.PRIMITIVE_TRIANGLES)

	var cnt := 0
	for f_v: Variant in flights:
		var F: Dictionary = f_v
		var pa: Array = F["a"]
		var pb: Array = F["b"]
		var a2 := Vector2(float(pa[0]), float(pa[1]))
		var b2 := Vector2(float(pb[0]), float(pb[1]))
		var run := a2.distance_to(b2)
		if run < 0.4:
			continue
		var y0 := float(F["y0"]) if F.has("y0") else float(h_fn.call(a2.x, a2.y))
		var y1 := float(F["y1"]) if F.has("y1") else float(h_fn.call(b2.x, b2.y))
		var w := float(F.get("w", 4.4))
		var dir2 := (b2 - a2) / run
		var yaw := atan2(dir2.x, dir2.y)
		var basis := Basis(Vector3.UP, yaw)
		var n_steps := maxi(3, int(ceil(absf(y1 - y0) / 0.22)))
		var step_d := run / float(n_steps)
		for s in range(n_steps):
			var t_mid := (float(s) + 0.5) / float(n_steps)
			var t_top := float(s + 1) / float(n_steps)
			var p2 := a2.lerp(b2, t_mid)
			var sy_top := lerpf(y0, y1, t_top)
			var gh := minf(sy_top - 0.8, float(h_fn.call(p2.x, p2.y)) - 0.35)
			_append_box_full(st_step, Vector3(p2.x, 0.0, p2.y), basis, w, step_d + 0.08, gh, sy_top)
		# Low dressed-stone cheek parapets along both sides
		for side: float in [-1.0, 1.0]:
			for seg in range(4):
				var tm := (float(seg) + 0.5) / 4.0
				var pm := a2.lerp(b2, tm) + Vector2(dir2.y, -dir2.x) * (side * (w * 0.5 + 0.28))
				var ym := lerpf(y0, y1, tm)
				var ghm := minf(ym - 1.0, float(h_fn.call(pm.x, pm.y)) - 0.4)
				_append_box_full(st_wall, Vector3(pm.x, 0.0, pm.y), basis, 0.56, run * 0.26, ghm, ym + 0.65)
		# Smooth walkable ramp collider from (a2, y0) to (b2, y1)
		var dy := y1 - y0
		var hyp := sqrt(run * run + dy * dy)
		var pitch := -atan2(dy, run)
		var mid2 := (a2 + b2) * 0.5
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(w + 0.4, 0.40, hyp + 0.5)
		cs.shape = bs
		var r_basis := basis * Basis(Vector3.RIGHT, pitch)
		cs.transform = Transform3D(r_basis, Vector3(mid2.x, (y0 + y1) * 0.5 - 0.18, mid2.y))
		body.add_child(cs)
		for side_c: float in [-1.0, 1.0]:
			var ccs := CollisionShape3D.new()
			var cbs := BoxShape3D.new()
			cbs.size = Vector3(0.46, 1.15, hyp + 0.1)
			ccs.shape = cbs
			ccs.transform = Transform3D(r_basis, Vector3(mid2.x, (y0 + y1) * 0.5, mid2.y) + r_basis * Vector3(side_c * (w * 0.5 + 0.26), 0.52, 0.0))
			body.add_child(ccs)
		cnt += 1

	if cnt > 0:
		st_step.generate_normals()
		var mi_s := MeshInstance3D.new()
		mi_s.name = "StairTreads"
		mi_s.mesh = st_step.commit()
		mi_s.material_override = pal.get("flagstone") as Material
		root.add_child(mi_s)

		st_wall.generate_normals()
		var mi_w := MeshInstance3D.new()
		mi_w.name = "StairCheeks"
		mi_w.mesh = st_wall.commit()
		mi_w.material_override = pal.get("terrace_stone") as Material
		root.add_child(mi_w)
	return cnt


## Catenary suspension rope bridges (`rope_bridges`: `[{a:[x,y,z], b:[x,y,z], w, sag}]`)
## for Flashing Eye's 6-step Way of Shrines across the south basalt stacks.
func _build_rope_bridges(parent: Node3D, _h_fn: Callable) -> int:
	var spans: Array = laid.get("rope_bridges", [])
	if spans.is_empty():
		return 0
	var pal := XaPbrMaterials.get_palette()
	var root := Node3D.new()
	root.name = "RopeBridges"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "RopeBridgeColliders"
	root.add_child(body)

	var st_plank := SurfaceTool.new()
	st_plank.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_rope := SurfaceTool.new()
	st_rope.begin(Mesh.PRIMITIVE_TRIANGLES)

	var cnt := 0
	for sp_v: Variant in spans:
		var S: Dictionary = sp_v
		var pa: Array = S["a"]
		var pb: Array = S["b"]
		var a := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		var b := Vector3(float(pb[0]), float(pb[1]), float(pb[2]))
		var horiz := Vector2(b.x - a.x, b.z - a.z).length()
		if horiz < 1.0:
			continue
		var w := float(S.get("w", 2.2))
		var sag := float(S.get("sag", horiz * 0.032))
		var yaw := atan2(b.x - a.x, b.z - a.z)
		var basis_y := Basis(Vector3.UP, yaw)
		var segs := maxi(6, int(ceil(horiz / 3.0)))
		for i in range(segs):
			var t0 := float(i) / float(segs)
			var t1 := float(i + 1) / float(segs)
			var tm := (t0 + t1) * 0.5
			var p0 := a.lerp(b, t0) - Vector3(0.0, 4.0 * sag * t0 * (1.0 - t0), 0.0)
			var p1 := a.lerp(b, t1) - Vector3(0.0, 4.0 * sag * t1 * (1.0 - t1), 0.0)
			var pm := (p0 + p1) * 0.5
			var d_seg := p0.distance_to(p1)
			var dy := p1.y - p0.y
			var dh := Vector2(p1.x - p0.x, p1.z - p0.z).length()
			var pitch := -atan2(dy, maxf(0.05, dh))
			var sb := basis_y * Basis(Vector3.RIGHT, pitch)
			_append_oriented_box(st_plank, pm, sb, w, 0.14, d_seg + 0.08)
			for side: float in [-1.0, 1.0]:
				var rail_p := pm + sb * Vector3(side * (w * 0.5), 1.05, 0.0)
				_append_oriented_box(st_rope, rail_p, sb, 0.07, 0.07, d_seg + 0.08)
				if i % 2 == 0:
					var hanger_p := pm + sb * Vector3(side * (w * 0.5), 0.52, 0.0)
					_append_oriented_box(st_rope, hanger_p, sb, 0.04, 1.05, 0.04)
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(w + 0.2, 0.26, d_seg + 0.18)
			cs.shape = bs
			cs.transform = Transform3D(sb, pm - Vector3(0.0, 0.06, 0.0))
			body.add_child(cs)
			for side_r: float in [-1.0, 1.0]:
				var rcs := CollisionShape3D.new()
				var rbs := BoxShape3D.new()
				rbs.size = Vector3(0.18, 1.15, d_seg + 0.1)
				rcs.shape = rbs
				rcs.transform = Transform3D(sb, pm + sb * Vector3(side_r * (w * 0.5 + 0.08), 0.55, 0.0))
				body.add_child(rcs)
			var _unused := tm
		cnt += 1

	if cnt > 0:
		st_plank.generate_normals()
		var mi_p := MeshInstance3D.new()
		mi_p.name = "BridgePlanks"
		mi_p.mesh = st_plank.commit()
		mi_p.material_override = pal.get("raw_beam") as Material
		root.add_child(mi_p)

		st_rope.generate_normals()
		var mi_r := MeshInstance3D.new()
		mi_r.name = "BridgeCables"
		mi_r.mesh = st_rope.commit()
		var mat_rope := StandardMaterial3D.new()
		mat_rope.albedo_color = Color(0.36, 0.27, 0.16)
		mat_rope.roughness = 0.92
		mi_r.material_override = mat_rope
		root.add_child(mi_r)
	return cnt


func _build_stations(parent: Node3D, h_fn: Callable) -> int:
	var stations: Array = laid.get("stations", [])
	if stations.is_empty():
		return 0
	var root := Node3D.new()
	root.name = "HeroStations"
	parent.add_child(root)
	var cnt := 0
	for s_v: Variant in stations:
		var s: Dictionary = s_v
		var sx := float(s["x"])
		var sz := float(s["z"])
		var y := 0.0
		if s.has("y"):
			y = float(s["y"])
		else:
			var e := float(s.get("half", 1.1))
			y = float(h_fn.call(sx, sz))
			for o: Vector2 in [Vector2(-e, -e), Vector2(e, -e), Vector2(e, e), Vector2(-e, e)]:
				y = minf(y, float(h_fn.call(sx + o.x, sz + o.y)))
			y += float(s.get("y_off", 0.0))
		var rig: Node3D = KratorHeroStationRig.make(str(s["id"]), Transform3D(Basis(Vector3.UP, float(s.get("ry", 0.0))), Vector3(sx, y - 0.02, sz)))
		if rig != null:
			rig.name = str(s.get("name", "%s_%d" % [str(s["id"]), cnt]))
			root.add_child(rig)
			cnt += 1
	return cnt


func _build_setpieces(parent: Node3D, h_fn: Callable) -> int:
	var sps: Array = laid.get("setpieces", [])
	if sps.is_empty():
		return 0
	var root := Node3D.new()
	root.name = "Setpieces"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "SetpieceColliders"
	root.add_child(body)
	var cache := {}
	var cnt := 0
	for sp_v: Variant in sps:
		var sp: Dictionary = sp_v
		var glb := str(sp["glb"])
		var rname := str(sp.get("root", ""))
		var ckey := glb + "::" + rname
		var proto: Node3D = null
		if cache.has(ckey):
			proto = cache[ckey]
		else:
			proto = XaCavesOfIceTown.extract_glb_node(glb, rname)
			cache[ckey] = proto
		if proto == null:
			continue
		var n3 := proto.duplicate() as Node3D
		var sx := float(sp["x"])
		var sz := float(sp["z"])
		var ry := float(sp.get("ry", 0.0))
		var sy := float(sp["y"]) if sp.has("y") else (float(h_fn.call(sx, sz)) + float(sp.get("y_off", 0.0)))
		n3.name = str(sp.get("name", "Setpiece_%d" % cnt))
		n3.position = Vector3(sx, sy, sz)
		n3.rotation = Vector3(0.0, ry, 0.0)
		root.add_child(n3)
		var bx: Array = sp.get("box", [2.0, 2.2, 2.0])
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(float(bx[0]), float(bx[1]), float(bx[2]))
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(sx, sy + bs.size.y * 0.5, sz))
		body.add_child(cs)
		cnt += 1
	for p_v: Variant in cache.values():
		if p_v != null:
			(p_v as Node).free()
	return cnt


func _build_lamp_posts(parent: Node3D, h_fn: Callable) -> int:
	var lamps: Array = laid.get("lamps", [])
	if lamps.is_empty():
		return 0
	var pal := XaPbrMaterials.get_palette()
	var mat_bronze: Material = pal.get("bronze_trim") as Material
	var hlp := XaPbrMaterials.get_helper()
	var mat_glass: Material = hlp.call("make_moonglass_material", 1.35, 1.4) as Material if hlp != null else mat_bronze

	var root := Node3D.new()
	root.name = "StreetLamps"
	parent.add_child(root)

	var post_mm := MultiMesh.new()
	post_mm.transform_format = MultiMesh.TRANSFORM_3D
	var pm := CylinderMesh.new()
	pm.top_radius = 0.055; pm.bottom_radius = 0.085; pm.height = 3.4
	# a 9 cm post needs 10 sides, not Godot's 64 (the city block's 178 lamps drew 4 M primitives a frame across the
	# shadow cascades, 2026-12-14)
	pm.radial_segments = 10; pm.rings = 0
	post_mm.mesh = pm
	post_mm.instance_count = lamps.size()

	var globe_mm := MultiMesh.new()
	globe_mm.transform_format = MultiMesh.TRANSFORM_3D
	var gm := SphereMesh.new()
	gm.radius = 0.19; gm.height = 0.38
	gm.radial_segments = 16; gm.rings = 8
	globe_mm.mesh = gm
	globe_mm.instance_count = lamps.size()

	for i in range(lamps.size()):
		var lp: Array = lamps[i]
		var lx := float(lp[0])
		var lz := float(lp[1])
		var ly := float(lp[2]) if lp.size() >= 3 else float(h_fn.call(lx, lz))
		post_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(lx, ly + 1.7, lz)))
		globe_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(lx, ly + 3.52, lz)))

	var p_mi := MultiMeshInstance3D.new()
	p_mi.name = "LampPosts"; p_mi.multimesh = post_mm; p_mi.material_override = mat_bronze
	root.add_child(p_mi)

	var g_mi := MultiMeshInstance3D.new()
	g_mi.name = "LampGlobes"; g_mi.multimesh = globe_mm; g_mi.material_override = mat_glass
	g_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # a lit glass globe casts no shadow
	root.add_child(g_mi)
	return lamps.size()


static func add_site_lights(parent: Node3D, p_laid: Dictionary, h_fn: Callable) -> void:
	for b_v: Variant in (p_laid.get("beacon_lights", []) as Array):
		var B: Dictionary = b_v
		var bx := float(B["x"])
		var bz := float(B["z"])
		var by := float(B["y"]) if B.has("y") else (float(h_fn.call(bx, bz)) + float(B.get("y_off", 4.0)))
		var om := OmniLight3D.new()
		om.name = str(B.get("name", "BeaconLight"))
		var col: Array = B.get("color", [1.0, 0.84, 0.46])
		om.light_color = Color(float(col[0]), float(col[1]), float(col[2]))
		om.light_energy = float(B.get("energy", 2.4))
		om.omni_range = float(B.get("range", 42.0))
		om.position = Vector3(bx, by, bz)
		parent.add_child(om)


static func _append_box_full(st: SurfaceTool, center_xz: Vector3, basis: Basis, w: float, d: float, y0: float, y1: float, batter: float = 0.0) -> void:
	var hw1 := w * 0.5
	var hd1 := d * 0.5
	var spread := maxf(0.0, y1 - y0) * batter
	var hw0 := hw1 + spread
	var hd0 := hd1 + spread
	var c := [
		center_xz + basis * Vector3(-hw0, y0, -hd0),
		center_xz + basis * Vector3(hw0, y0, -hd0),
		center_xz + basis * Vector3(hw0, y0, hd0),
		center_xz + basis * Vector3(-hw0, y0, hd0),
		center_xz + basis * Vector3(-hw1, y1, -hd1),
		center_xz + basis * Vector3(hw1, y1, -hd1),
		center_xz + basis * Vector3(hw1, y1, hd1),
		center_xz + basis * Vector3(-hw1, y1, hd1),
	]
	# 4 sides + top cap (clockwise winding when viewed from outside)
	for q: Array in [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [4, 5, 6, 7]]:
		var p0: Vector3 = c[q[0]]
		var p1: Vector3 = c[q[1]]
		var p2: Vector3 = c[q[2]]
		var p3: Vector3 = c[q[3]]
		var u_len := p0.distance_to(p1) * 0.25
		var v_len := p1.distance_to(p2) * 0.25
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
		st.set_uv(Vector2(u_len, 0.0)); st.add_vertex(p1)
		st.set_uv(Vector2(u_len, v_len)); st.add_vertex(p2)
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
		st.set_uv(Vector2(u_len, v_len)); st.add_vertex(p2)
		st.set_uv(Vector2(0.0, v_len)); st.add_vertex(p3)


static func _append_oriented_box(st: SurfaceTool, center: Vector3, basis: Basis, w: float, h: float, d: float) -> void:
	var hw := w * 0.5
	var hh := h * 0.5
	var hd := d * 0.5
	var c := [
		center + basis * Vector3(-hw, -hh, -hd),
		center + basis * Vector3(hw, -hh, -hd),
		center + basis * Vector3(hw, -hh, hd),
		center + basis * Vector3(-hw, -hh, hd),
		center + basis * Vector3(-hw, hh, -hd),
		center + basis * Vector3(hw, hh, -hd),
		center + basis * Vector3(hw, hh, hd),
		center + basis * Vector3(-hw, hh, hd),
	]
	for q: Array in [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7], [4, 5, 6, 7], [3, 2, 1, 0]]:
		var p0: Vector3 = c[q[0]]
		var p1: Vector3 = c[q[1]]
		var p2: Vector3 = c[q[2]]
		var p3: Vector3 = c[q[3]]
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
		st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p1)
		st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p2)
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
		st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p2)
		st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p3)
