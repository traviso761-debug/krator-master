# Interactive 3D door rig for all 51 Krator building kits and exported `krator-doors` worlds.
# Built directly on `KDoor` (`res://krator/kdoor.gd`), supporting all 7 door kinds (`swing`, `slide`,
# `lift`, `tilt`, `fold`, `iris`, `hatch`), single & double (`pair`) leaves, culture-appropriate timber/iron/lumen
# materials, clear glass vision panes (`KDoor.glass_material("clear")`), brass/iron hardware, smooth eased
# animation, and per-leaf physics colliders that block passage when shut and swing clear when opened.
class_name KratorKitDoors
extends RefCounted

const OPEN_SPEED := 2.3      # of its swing in a second: out of the way in 0.43 s, for people who walk 1.43 m/s

const MODERN_LUMEN_KITS := {
	"ancients": true,
	"metropolis": true,
	"port": true,
	"arcoforte": true,
	"ancient-transit": true,
}

const INDUSTRIAL_METAL_KITS := {
	"sw-arcology": true,
	"cascade": true,
	"locus": true,
	"eastern-abyssal": true,
	"abyss-salvage": true,
	"post-apoc": true,
	"voth-scrap": true,
}

static var _unit_box: BoxMesh = null
static var _pane_mesh: BoxMesh = null
static var _plate_mesh: BoxMesh = null
static var _handle_mesh: BoxMesh = null
static var _mat_cache: Dictionary = {}


static func _ensure_meshes() -> void:
	if _unit_box != null:
		return
	_pane_mesh = BoxMesh.new()
	_pane_mesh.size = Vector3(0.68, 0.40, 1.18)
	_plate_mesh = BoxMesh.new()
	_plate_mesh.size = Vector3(0.88, 0.045, 1.24)
	_handle_mesh = BoxMesh.new()
	_handle_mesh.size = Vector3(0.06, 0.16, 1.55)
	# last: it says the others are there (a town's worker may make them: warm)
	var ub := BoxMesh.new()
	ub.size = Vector3.ONE
	_unit_box = ub


## the materials a rig's doors will want, their wood and brass read ahead on the town's worker: the first doors made in the
## open world held the frame 0.18 s for them
static func warm(rig: Dictionary) -> void:
	_ensure_meshes()
	for me: Mesh in [_unit_box, _pane_mesh, _plate_mesh, _handle_mesh]:
		me.get_rid()
	var seen := {}
	for e_v: Variant in (rig.get("doors", []) as Array):
		var e: Dictionary = e_v
		var kit := str(e.get("kit_id", ""))
		var style := str((e["rec"] as Dictionary).get("style", ""))
		if seen.has(kit + "|" + style):
			continue
		seen[kit + "|" + style] = true
		_door_leaf_material(kit, style).get_rid()
		_hardware_material(kit).get_rid()
	if not seen.is_empty():
		KDoor.glass_material("clear").get_rid()


static var _mx := Mutex.new()      # the caches': a town's worker warms them while the main thread makes another town's doors


static func _cached(cache: Dictionary, k: String) -> Variant:
	_mx.lock()
	var v: Variant = cache.get(k)
	_mx.unlock()
	return v


## kept under k, or the one another thread kept there first
static func _keep(cache: Dictionary, k: String, v: Variant) -> Variant:
	_mx.lock()
	if cache.get(k) != null:
		v = cache[k]
	else:
		cache[k] = v
	_mx.unlock()
	return v


static var _tex_cache: Dictionary = {}

static func _load_pack_tex(fam: String, kind: String) -> Texture2D:
	var ck := fam + "|" + kind
	_mx.lock()
	var had := _tex_cache.has(ck)
	var got := _tex_cache.get(ck) as Texture2D
	_mx.unlock()
	if had:
		return got
	var ext_kind := "rough" if kind == "roughness" else kind
	var p := ProjectSettings.globalize_path("res://").path_join("../settlements/iziz/tex/%s.%s.webp" % [fam, ext_kind])
	var t: Texture2D = null
	if FileAccess.file_exists(p):
		if KratorKmat.vram_mode() != "none" and OS.get_environment("KRATOR_GLB_VRAM_PACK") != "0":
			var role := "normal" if kind == "normal" else ("data" if kind == "roughness" else "albedo")
			t = KratorCook.texture_file(p, role)
		if t == null:
			var img := Image.load_from_file(p)
			if img != null and not img.is_empty():
				img.generate_mipmaps()
				t = ImageTexture.create_from_image(img)
	_mx.lock()
	_tex_cache[ck] = t
	_mx.unlock()
	return t


static func _apply_lib_pbr(m: StandardMaterial3D, lib_id: String, uv_scale := Vector3.ONE, normal_str := 1.0, pack_fam := "woodV") -> void:
	var alb := KProcMesh.tex(lib_id, "albedo")
	if alb == null and pack_fam != "":
		alb = _load_pack_tex(pack_fam, "albedo")
	if alb != null:
		m.albedo_texture = alb
	var nrm := KProcMesh.tex(lib_id, "normal")
	if nrm == null and pack_fam != "":
		nrm = _load_pack_tex(pack_fam, "normal")
	if nrm != null:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = normal_str
	var rgh := KProcMesh.tex(lib_id, "roughness")
	if rgh == null and pack_fam != "":
		rgh = _load_pack_tex(pack_fam, "roughness")
	if rgh != null:
		m.roughness_texture = rgh
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.uv1_scale = uv_scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


static func _door_leaf_material(kit_id: String, style_str: String) -> StandardMaterial3D:
	var mkey := "%s|%s" % [kit_id, style_str]
	var got: Variant = _cached(_mat_cache, mkey)
	if got != null:
		return got as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.resource_name = "kdoor_leaf:" + kit_id
	if MODERN_LUMEN_KITS.has(kit_id):
		m.albedo_color = Color(0.76, 0.80, 0.86)
		m.metallic = 0.52
		m.roughness = 0.42
		_apply_lib_pbr(m, "metal.steel.brushed", Vector3(1.0, 1.0, 1.0), 0.75, "cityBronze")
	elif INDUSTRIAL_METAL_KITS.has(kit_id) or style_str in ["iron", "steel", "blast", "bulkhead", "roller"]:
		m.albedo_color = Color(0.80, 0.82, 0.80)
		m.metallic = 0.58
		m.roughness = 0.54
		_apply_lib_pbr(m, "metal.door.blast", Vector3(1.0, 1.0, 1.0), 1.0, "cityRust")
	elif kit_id in ["xanadu-atitlan"]:
		m.albedo_color = Color(0.84, 0.36, 0.28)
		m.metallic = 0.28
		m.roughness = 0.56
		_apply_lib_pbr(m, "wood.wooden_gate", Vector3(1.0, 1.0, 1.0), 1.05, "woodV")
	elif kit_id in ["qiblai", "xanadu", "xanadu-garden", "xanadu-temples", "xanadu-citadel", "azure-dream", "flashing-eye", "thalaba", "marches", "iziz-vernacular", "pylon", "talia", "marr", "voth", "highlands-republican", "eternian", "yuni", "dilihan", "chichani", "dasri", "shumari", "zeijani"]:
		m.albedo_color = Color(0.88, 0.78, 0.68) if kit_id in ["qiblai", "xanadu", "xanadu-garden", "xanadu-temples", "xanadu-citadel", "azure-dream", "flashing-eye", "thalaba", "marches"] else Color(0.82, 0.70, 0.58)
		m.metallic = 0.03
		m.roughness = 0.78
		_apply_lib_pbr(m, "wood.wooden_gate", Vector3(1.0, 1.0, 1.0), 1.05, "woodV")
	else:
		m.albedo_color = Color(0.90, 0.82, 0.72)
		m.metallic = 0.02
		m.roughness = 0.82
		_apply_lib_pbr(m, "wood.weathered_brown_planks", Vector3(1.0, 1.0, 1.0), 1.0, "timber")
	return _keep(_mat_cache, mkey, m) as StandardMaterial3D


static func _hardware_material(kit_id: String) -> StandardMaterial3D:
	var hkey := "hw|" + kit_id
	var got: Variant = _cached(_mat_cache, hkey)
	if got != null:
		return got as StandardMaterial3D
	var m := StandardMaterial3D.new()
	if MODERN_LUMEN_KITS.has(kit_id) or kit_id in ["iziz-vernacular", "talia", "marr", "highlands-republican", "eternian", "qiblai", "xanadu"]:
		m.albedo_color = Color(0.96, 0.86, 0.62)
		m.metallic = 0.86
		m.roughness = 0.34
		_apply_lib_pbr(m, "metal.brass.burnished", Vector3(1.0, 1.0, 1.0), 0.7, "cityBrass")
	else:
		m.albedo_color = Color(0.55, 0.53, 0.52)
		m.metallic = 0.76
		m.roughness = 0.52
		_apply_lib_pbr(m, "metal.iron.pitted", Vector3(1.0, 1.0, 1.0), 0.8, "cityRust")
	return _keep(_mat_cache, hkey, m) as StandardMaterial3D


static func create_rig(parent: Node3D, rig_name := "KitDoors") -> Dictionary:
	_ensure_meshes()
	var root := Node3D.new()
	root.name = rig_name
	parent.add_child(root)
	var rig := {
		"root": root,
		"doors": [],
		"active": [],
		"open_all": false,
	}
	root.set_meta("krator_door_rig", rig)
	return rig


static func clear_rig(rig: Dictionary) -> void:
	if rig.is_empty():
		return
	var doors_arr: Array = rig.get("doors", [])
	doors_arr.clear()
	if rig.has("active") and rig["active"] is Array:
		(rig["active"] as Array).clear()
	var root: Node3D = rig.get("root") as Node3D
	if root != null and is_instance_valid(root):
		for ch: Node in root.get_children():
			ch.queue_free()


static func _portal_to_door_record(pd: Dictionary, lot_xf: Transform3D, door_id: String, default_open: float) -> Dictionary:
	var pa: Array = pd.get("pos", [0.0, 0.0, 0.0]) if pd.get("pos") is Array else [0.0, 0.0, 0.0]
	if pa.size() < 3:
		return {}
	var p_loc := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
	var sx := maxf(0.1, lot_xf.basis.x.length())
	var sy := maxf(0.1, lot_xf.basis.y.length())
	var dw := clampf(float(pd.get("w", 1.15)) * sx, 0.65, 8.0)
	var dh := clampf(float(pd.get("h", 2.15)) * sy, 1.20, 8.0)
	var dt := clampf(float(pd.get("t", 0.075)), 0.05, 0.24)

	var yaw_loc := 0.0
	if pd.get("yaw") != null:
		yaw_loc = float(pd["yaw"])
	else:
		var out_guess := Vector3(p_loc.x, 0.0, p_loc.z)
		if out_guess.length() > 0.15:
			yaw_loc = atan2(out_guess.x, out_guess.z)
		else:
			yaw_loc = 0.0

	var out_w := lot_xf.basis * Vector3(sin(yaw_loc), 0.0, cos(yaw_loc))
	var yaw_w := atan2(out_w.x, out_w.z) if Vector2(out_w.x, out_w.z).length() > 1e-4 else 0.0
	var at_w := lot_xf * p_loc
	var dkind := str(pd.get("doorKind", pd.get("kind_door", "swing")))
	if not (dkind in ["swing", "slide", "lift", "tilt", "fold", "iris", "hatch"]):
		dkind = "swing"
	var is_pair := bool(pd.get("pair", dw >= 1.75 and dkind in ["swing", "slide"]))
	var dsign := float(pd.get("sign", 1.0)) if pd.get("sign") != null else 1.0

	var hg_w: Vector3
	if pd.get("hinge") is Array and (pd["hinge"] as Array).size() >= 3:
		var ha: Array = pd["hinge"]
		hg_w = lot_xf * Vector3(float(ha[0]), float(ha[1]), float(ha[2]))
	else:
		var u_w := Vector3(cos(yaw_w), 0.0, -sin(yaw_w))
		var side_j := 1.0 if dsign < 0.0 else -1.0
		hg_w = at_w + u_w * (dw * 0.5 * side_j)

	var style_v: Variant = pd.get("style", null)
	var rec := {
		"id": door_id,
		"kind": dkind,
		"pair": is_pair,
		"sign": dsign,
		"at": [at_w.x, at_w.y, at_w.z],
		"p0": [at_w.x, at_w.y + dh * 0.5, at_w.z],
		"hinge": [hg_w.x, at_w.y + dh * 0.5, hg_w.z],
		"yaw": yaw_w,
		"w": dw,
		"h": dh,
		"t": dt,
		"open": default_open,
	}
	if pd.get("swing") != null:
		rec["swing"] = float(pd["swing"])
	if pd.get("roll") != null:
		rec["roll"] = bool(pd["roll"])
	if pd.get("drop") != null:
		rec["drop"] = bool(pd["drop"])
	if pd.get("rise") != null:
		rec["rise"] = float(pd["rise"]) * sy
	if style_v != null and str(style_v) != "":
		rec["style"] = str(style_v)
	# a locked door (the pack writes `locked` only when the kit's record has it): it stands shut, and toggle_entry and
	# set_all_open leave it so until set_locked(entry, false) (the owner, 2026-12-05: doors lock and unlock)
	if bool(pd.get("locked", false)):
		rec["locked"] = true
		rec["open"] = 0.0
	return rec


static func _spawn_door_node(rig: Dictionary, rec: Dictionary, meta_info: Dictionary, with_collision: bool) -> Dictionary:
	_ensure_meshes()
	var root: Node3D = rig.get("root") as Node3D
	if root == null or not is_instance_valid(root):
		return {}

	var kit_id := str(meta_info.get("kit_id", ""))
	var style_str := str(rec.get("style", ""))
	var dw := float(rec.get("w", 1.1))
	var is_glazed := (style_str in KDoor.GLAZED) or MODERN_LUMEN_KITS.has(kit_id) or (INDUSTRIAL_METAL_KITS.has(kit_id) and dw >= 1.0) or (dw >= 1.65 and kit_id in ["iziz-vernacular", "talia", "marr", "highlands-republican", "eternian", "xanadu", "yuni"])
	var has_hw := (style_str in KDoor.HARDWARE) or style_str.contains("+") or true

	var dn := Node3D.new()
	dn.name = ("Door_" + str(rec.get("id", "d"))).validate_node_name()
	dn.set_meta("krator", rec)
	dn.set_meta("swing", float(rec.get("swing", KDoor.SWING)))

	var leaf_mat := _door_leaf_material(kit_id, style_str)
	var hw_mat := _hardware_material(kit_id)
	var glass_mat := KDoor.glass_material("clear")

	var n_leaves := KDoor.leaf_count(rec)
	var leaf_nodes: Array[MeshInstance3D] = []
	for i: int in n_leaves:
		var mi := MeshInstance3D.new()
		mi.name = "leaf_%d" % i
		mi.layers = 3
		mi.mesh = _unit_box
		mi.material_override = leaf_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.visibility_range_end = 340.0
		mi.visibility_range_end_margin = 24.0
		if is_glazed:
			var g := MeshInstance3D.new()
			g.name = "glass"
			g.layers = 3
			g.mesh = _pane_mesh
			g.position = Vector3(0.0, 0.20, 0.0)
			g.material_override = glass_mat
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			g.visibility_range_end = 125.0
			g.visibility_range_end_margin = 12.0
			mi.add_child(g)
		if has_hw:
			var hw := MeshInstance3D.new()
			hw.name = "hardware"
			hw.layers = 3
			hw.mesh = _plate_mesh
			hw.position = Vector3(0.0, -0.28, 0.0)
			hw.material_override = hw_mat
			hw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			hw.visibility_range_end = 55.0
			hw.visibility_range_end_margin = 8.0
			mi.add_child(hw)
			var hnd := MeshInstance3D.new()
			hnd.name = "handle"
			hnd.layers = 3
			hnd.mesh = _handle_mesh
			var latch_x := 0.36 if (i == 0 and float(rec.get("sign", 1.0)) >= 0.0) else (-0.36 if i == 0 else 0.36)
			if bool(rec.get("pair", false)):
				latch_x = 0.38 if i == 0 else -0.38
			hnd.position = Vector3(latch_x, -0.04, 0.0)
			hnd.material_override = hw_mat
			hnd.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			hnd.visibility_range_end = 55.0
			hnd.visibility_range_end_margin = 8.0
			mi.add_child(hnd)
		dn.add_child(mi)
		leaf_nodes.append(mi)

	var col_shapes: Array[CollisionShape3D] = []
	var sb: StaticBody3D = null
	if with_collision:
		sb = StaticBody3D.new()
		sb.name = "DoorBody"
		for i_c: int in n_leaves:
			var cs := CollisionShape3D.new()
			cs.name = "col_%d" % i_c
			var bsh := BoxShape3D.new()
			bsh.size = KDoor.leaf_size(rec)
			cs.shape = bsh
			sb.add_child(cs)
			col_shapes.append(cs)
		dn.add_child(sb)

	var init_open := clampf(float(rec.get("open", 0.0)), 0.0, 1.0)
	if not rig.has("active"):
		rig["active"] = []
	var entry := {
		"id": str(rec.get("id", "")),
		"node": dn,
		"leaf_nodes": leaf_nodes,
		"body": sb,
		"col_shapes": col_shapes,
		"rec": rec,
		"open": init_open,
		"target": init_open,
		"dir": 1.0,
		"kit_id": kit_id,
		"culture": str(meta_info.get("culture", "")),
		"piece_key": str(meta_info.get("piece_key", "")),
		"building_name": str(meta_info.get("building_name", meta_info.get("piece_key", ""))),
		"glazed": is_glazed,
		"pass_open": not bool(rec.get("locked", false)),
		"active_list": rig["active"],
		"_in_active": false,
	}
	dn.set_meta("krator_door_entry", entry)
	if sb != null:
		sb.set_meta("krator_door_entry", entry)
	root.add_child(dn)
	_pose_entry(entry)
	(rig["doors"] as Array).append(entry)
	return entry


static func add_building_doors(rig: Dictionary, info: Dictionary, with_collision := true) -> Array:
	var added: Array = []
	if rig.is_empty():
		return added
	var lmeta: Dictionary = info.get("lighting", {}) if info.get("lighting") is Dictionary else {}
	var portals: Array = lmeta.get("portals", []) if lmeta.get("portals") is Array else []
	if portals.is_empty():
		return added
	var lot_xf: Transform3D = info.get("transform", Transform3D.IDENTITY)
	var b_id := str(info.get("id", info.get("piece_key", "bldg")))
	var def_open := 1.0 if bool(rig.get("open_all", false)) else 0.0
	var d_idx := 0
	for prt: Variant in portals:
		if not (prt is Dictionary):
			continue
		var pd := prt as Dictionary
		if str(pd.get("kind", "")) != "door":
			continue
		if bool(pd.get("archway", false)):
			continue
		var door_id := "%s_d%d" % [b_id, d_idx]
		var rec := _portal_to_door_record(pd, lot_xf, door_id, def_open)
		if rec.is_empty():
			continue
		var ent := _lazy_door_entry(rig, rec, info, with_collision) if bool(rig.get("lazy", false)) else _spawn_door_node(rig, rec, info, with_collision)
		if not ent.is_empty():
			added.append(ent)
			d_idx += 1
	return added


## LAZY DOOR RIGS (perf pass 2026-12-11; rig["lazy"] = true): a door is its record and its state (open, target, lock) only;
## its leaf meshes and collider are made by stream() when the eye comes within the rig's radius and freed past 1.5 times it.
## Erehwon City's 6,655 doors were 42,000 nodes made up front
static func _lazy_door_entry(rig: Dictionary, rec: Dictionary, meta_info: Dictionary, with_collision: bool) -> Dictionary:
	if not rig.has("active"):
		rig["active"] = []
	var init_open := clampf(float(rec.get("open", 0.0)), 0.0, 1.0)
	var entry := {
		"id": str(rec.get("id", "")),
		"node": null,
		"leaf_nodes": [],
		"body": null,
		"col_shapes": [],
		"rec": rec,
		"open": init_open,
		"target": init_open,
		"dir": 1.0,
		"kit_id": str(meta_info.get("kit_id", "")),
		"culture": str(meta_info.get("culture", "")),
		"piece_key": str(meta_info.get("piece_key", "")),
		"building_name": str(meta_info.get("building_name", meta_info.get("piece_key", ""))),
		"glazed": false,
		"pass_open": not bool(rec.get("locked", false)),
		"active_list": rig["active"],
		"_in_active": false,
		"rig_root": rig.get("root"),
		"lazy_meta": {"kit_id": str(meta_info.get("kit_id", "")), "culture": str(meta_info.get("culture", "")),
			"piece_key": str(meta_info.get("piece_key", "")), "building_name": str(meta_info.get("building_name", ""))},
		"lazy_collision": with_collision,
	}
	(rig["doors"] as Array).append(entry)
	return entry


## a lazy rig's doors near `eye_local` (the rig root's frame) made, far ones freed; returns the doors standing.
## (perf, 2026-12-14: walking Erehwon's 6,655 doors at every 4 Hz tick was 6 ms of the main thread, the gate's 15 ms spikes
## with the lighting rig.) The doors are put once in a grid of cells as wide as the freeing radius, so a tick reads the 3 x 3
## cells round the eye and the doors standing now (rig["_live"]); a door is made and freed exactly as before
## `budget_ms` (>= 0): the making stops once spent (one door at least a call), rig["_waiting"] the doors in reach still to make
static func stream(rig: Dictionary, eye_local: Vector3, radius := 60.0, budget_ms := -1.0) -> int:
	if rig.is_empty() or not bool(rig.get("lazy", false)):
		return 0
	var r2_in := radius * radius
	var r_out := radius * 1.5
	var r2_out := r_out * r_out
	var doors: Array = rig.get("doors", [])
	if int(rig.get("_grid_n", -1)) != doors.size() or float(rig.get("_grid_cell", 0.0)) != r_out:
		var grid := {}
		var live0: Array = []
		for e0_v: Variant in doors:
			var e0: Dictionary = e0_v
			var q := KDoor.p0_of(e0["rec"])
			e0["_p0"] = q
			(grid.get_or_add(Vector2i(floori(q.x / r_out), floori(q.z / r_out)), []) as Array).append(e0)
			var dn0: Variant = e0.get("node")
			if dn0 != null and is_instance_valid(dn0):
				live0.append(e0)
		rig["_grid"] = grid
		rig["_grid_n"] = doors.size()
		rig["_grid_cell"] = r_out
		rig["_live"] = live0
	var G: Dictionary = rig["_grid"]
	var live_now: Array = []
	# the standing doors: kept, or freed past the outer radius
	for e1_v: Variant in (rig["_live"] as Array):
		var e1: Dictionary = e1_v
		var dn1: Variant = e1.get("node")
		if dn1 == null or not is_instance_valid(dn1):
			continue
		if (e1["_p0"] as Vector3).distance_squared_to(eye_local) > r2_out:
			(dn1 as Node).queue_free()
			e1["node"] = null
			e1["leaf_nodes"] = []
			e1["body"] = null
			e1["col_shapes"] = []
			continue
		live_now.append(e1)
	# the near cells: a door within the inner radius made
	var t_make := Time.get_ticks_usec()
	var made := 0
	var waiting := 0
	var cx := floori(eye_local.x / r_out)
	var cz := floori(eye_local.z / r_out)
	for gx in range(cx - 1, cx + 2):
		for gz in range(cz - 1, cz + 2):
			for e_v: Variant in (G.get(Vector2i(gx, gz), []) as Array):
				var ent: Dictionary = e_v
				var dn: Variant = ent.get("node")
				if dn != null and is_instance_valid(dn):
					continue
				if (ent["_p0"] as Vector3).distance_squared_to(eye_local) >= r2_in:
					continue
				if budget_ms >= 0.0 and made > 0 and Time.get_ticks_usec() - t_make > int(budget_ms * 1000.0):
					waiting += 1
					continue
				made += 1
				var built := _spawn_door_node({"root": rig.get("root"), "doors": [], "active": rig.get("active", [])}, ent["rec"], ent.get("lazy_meta", {}), bool(ent.get("lazy_collision", true)))
				if built.is_empty():
					continue
				for k: String in ["node", "leaf_nodes", "body", "col_shapes", "glazed"]:
					ent[k] = built[k]
				(built["node"] as Node3D).set_meta("krator_door_entry", ent)
				if built["body"] != null:
					(built["body"] as Node3D).set_meta("krator_door_entry", ent)
				_pose_entry(ent)
				live_now.append(ent)
	rig["_live"] = live_now
	rig["_waiting"] = waiting
	return live_now.size()


## the old walk over every door (kept for the A/B and the doors test's comparison)
static func stream_all(rig: Dictionary, eye_local: Vector3, radius := 60.0) -> int:
	if rig.is_empty() or not bool(rig.get("lazy", false)):
		return 0
	var r2_in := radius * radius
	var r2_out := (radius * 1.5) * (radius * 1.5)
	var n := 0
	for e_v: Variant in (rig.get("doors", []) as Array):
		var ent: Dictionary = e_v
		var p0 := KDoor.p0_of(ent["rec"])
		var d2 := p0.distance_squared_to(eye_local)
		var dn: Variant = ent.get("node")
		var live := dn != null and is_instance_valid(dn)
		if not live and d2 < r2_in:
			var built := _spawn_door_node({"root": rig.get("root"), "doors": [], "active": rig.get("active", [])}, ent["rec"], ent.get("lazy_meta", {}), bool(ent.get("lazy_collision", true)))
			if built.is_empty():
				continue
			for k: String in ["node", "leaf_nodes", "body", "col_shapes", "glazed"]:
				ent[k] = built[k]
			(built["node"] as Node3D).set_meta("krator_door_entry", ent)
			if built["body"] != null:
				(built["body"] as Node3D).set_meta("krator_door_entry", ent)
			_pose_entry(ent)
			live = true
		elif live and d2 > r2_out:
			(dn as Node).queue_free()
			ent["node"] = null
			ent["leaf_nodes"] = []
			ent["body"] = null
			ent["col_shapes"] = []
			live = false
		if live:
			n += 1
	return n


static func add_world_doors(rig: Dictionary, world_root: Node3D, with_collision := true) -> int:
	if rig.is_empty() or world_root == null:
		return 0
	var count := 0
	var wmeta: Dictionary = world_root.get_meta("world", {}) if world_root.has_meta("world") and world_root.get_meta("world") is Dictionary else {}
	var dsec: Variant = wmeta.get("doors", null)
	var page_frame := world_root.get_node_or_null("PageFrame") as Node3D
	var xform := page_frame.transform if page_frame != null else Transform3D.IDENTITY
	if dsec is Dictionary and (dsec as Dictionary).get("doors") is Array:
		var def_open := 1.0 if bool(rig.get("open_all", false)) else 0.0
		for d_raw: Variant in (dsec as Dictionary)["doors"]:
			if not (d_raw is Dictionary):
				continue
			var src := (d_raw as Dictionary).duplicate(true)
			if xform != Transform3D.IDENTITY:
				if src.get("at") is Array and (src["at"] as Array).size() >= 3:
					var a0 := Vector3(float(src["at"][0]), float(src["at"][1]), float(src["at"][2]))
					var aw := xform * a0
					src["at"] = [aw.x, aw.y, aw.z]
				if src.get("p0") is Array and (src["p0"] as Array).size() >= 3:
					var p0 := Vector3(float(src["p0"][0]), float(src["p0"][1]), float(src["p0"][2]))
					var pw := xform * p0
					src["p0"] = [pw.x, pw.y, pw.z]
				if src.get("hinge") is Array and (src["hinge"] as Array).size() >= 3:
					var h0 := Vector3(float(src["hinge"][0]), float(src["hinge"][1]), float(src["hinge"][2]))
					var hw := xform * h0
					src["hinge"] = [hw.x, hw.y, hw.z]
			if bool(src.get("locked", false)):
				src["open"] = 0.0
			elif def_open > 0.5:
				src["open"] = def_open
			var ent := _spawn_door_node(rig, src, {"kit_id": str(src.get("kit", "")), "building_name": str(src.get("parent", src.get("id", "door")))}, with_collision)
			if not ent.is_empty():
				count += 1
	return count


static func _pose_entry(entry: Dictionary) -> void:
	var dn: Node3D = entry.get("node") as Node3D
	if dn == null or not is_instance_valid(dn):
		return
	var rec: Dictionary = entry["rec"]
	var op := clampf(float(entry.get("open", 0.0)), 0.0, 1.0)
	var dir_v := float(entry.get("dir", 1.0))
	var sw := float(dn.get_meta("swing", KDoor.SWING))
	var LL := KDoor.leaves(rec, op, dir_v, sw)
	var leaf_nodes: Array = entry.get("leaf_nodes", [])
	for i: int in mini(LL.size(), leaf_nodes.size()):
		var ln := leaf_nodes[i] as Node3D
		if ln != null:
			ln.transform = KDoor.leaf_transform(rec, LL[i])

	var col_shapes: Array = entry.get("col_shapes", [])
	var dkind := str(rec.get("kind", "swing"))
	var q0 := Basis(Vector3.UP, float(rec.get("yaw", 0.0)))
	if dkind == "hatch":
		q0 = q0 * Basis(Vector3.RIGHT, PI * 0.5)
	for j: int in mini(LL.size(), col_shapes.size()):
		var cs := col_shapes[j] as CollisionShape3D
		if cs == null:
			continue
		var L: Dictionary = LL[j]
		var ax: Vector3 = L["ax"]
		var ang := float(L["ang"])
		var b := (Basis(ax.normalized(), ang) * q0) if absf(ang) > 1e-6 else q0
		var sz: Vector3 = L["size"]
		var s: Vector3 = L["s"]
		var p: Vector3 = L["p"]
		cs.transform = Transform3D(b, p)
		var bsh := cs.shape as BoxShape3D
		if bsh != null:
			bsh.size = Vector3(maxf(0.06, sz.x * s.x), maxf(0.06, sz.y * s.y), maxf(0.11, sz.z * s.z))
		if dkind in ["iris", "lift"] and op > 0.65 and (s.x < 0.25 or s.y < 0.25):
			cs.disabled = true
		elif bool(entry.get("pass_open", false)) and op > 0.5:
			# a leaf that stands open against its jamb is no obstacle (a village house's room, krator/hamlet_rooms.gd: its
			# leaf swung into the passage would stop the walk the room's placer laid from the door)
			cs.disabled = true
		else:
			cs.disabled = false


static func door_world_pos(entry: Dictionary) -> Vector3:
	var dn: Node3D = entry.get("node") as Node3D if is_instance_valid(entry.get("node")) else null
	var rec: Dictionary = entry.get("rec", {})
	var p0 := KDoor.p0_of(rec)
	if dn != null and dn.is_inside_tree():
		return dn.to_global(p0)
	var rr: Variant = entry.get("rig_root")
	if rr != null and is_instance_valid(rr) and (rr as Node3D).is_inside_tree():
		return (rr as Node3D).to_global(p0)
	return p0


static func toggle_entry(entry: Dictionary, viewer_world_pos: Variant = null) -> bool:
	if entry.is_empty():
		return false
	var rec: Dictionary = entry.get("rec", {})
	if bool(rec.get("locked", false)):
		return false
	var cur_t := float(entry.get("target", entry.get("open", 0.0)))
	var next_t := 0.0 if cur_t > 0.5 else 1.0
	if next_t > 0.5 and viewer_world_pos is Vector3 and bool(rec.get("doubleActing", false)):
		var dn: Node3D = entry.get("node") as Node3D
		var yaw := float(rec.get("yaw", 0.0))
		var n_loc := Vector3(sin(yaw), 0.0, cos(yaw))
		var n_w := dn.global_transform.basis * n_loc if (dn != null and dn.is_inside_tree()) else n_loc
		var to_viewer := (viewer_world_pos as Vector3) - door_world_pos(entry)
		entry["dir"] = -1.0 if to_viewer.dot(n_w) > 0.0 else 1.0
	entry["target"] = next_t
	if not bool(entry.get("_in_active", false)) and entry.get("active_list") is Array:
		entry["_in_active"] = true
		(entry["active_list"] as Array).append(entry)
	return next_t > 0.5


static func find_nearest(rig: Dictionary, viewer_world_pos: Vector3, max_dist := 4.6, aim_origin: Variant = null, aim_dir: Variant = null) -> Dictionary:
	if rig.is_empty():
		return {}
	var doors_arr: Array = rig.get("doors", [])
	var best_entry: Dictionary = {}
	var best_score := INF

	# 1. Prefer a door directly aimed at within aim_cap
	var aim_cap := 8.5 if max_dist <= 0.01 else maxf(max_dist + 1.4, 5.2)
	if aim_origin is Vector3 and aim_dir is Vector3:
		var ro := aim_origin as Vector3
		var rd := (aim_dir as Vector3).normalized()
		for e_v: Variant in doors_arr:
			var ent := e_v as Dictionary
			var dp := door_world_pos(ent)
			var to_d := dp - ro
			var t := to_d.dot(rd)
			if t > 0.15 and t <= aim_cap and (max_dist <= 0.01 or viewer_world_pos.distance_to(dp) <= maxf(max_dist + 1.2, 5.0)):
				var perp := (ro + rd * t).distance_to(dp)
				var rec: Dictionary = ent["rec"]
				var hit_r := maxf(0.85, maxf(float(rec.get("w", 1.1)), float(rec.get("h", 2.1))) * 0.58)
				if perp <= hit_r and (t + perp * 1.5) < best_score:
					best_score = t + perp * 1.5
					best_entry = ent

	# 2. Otherwise pick nearest door to viewer within max_dist
	if best_entry.is_empty():
		var best_d := max_dist
		for e_v2: Variant in doors_arr:
			var ent2 := e_v2 as Dictionary
			var d := viewer_world_pos.distance_to(door_world_pos(ent2))
			if d < best_d:
				best_d = d
				best_entry = ent2
	return best_entry


static func toggle_nearest(rig: Dictionary, viewer_world_pos: Vector3, max_dist := 4.6, aim_origin: Variant = null, aim_dir: Variant = null) -> Dictionary:
	var best_entry := find_nearest(rig, viewer_world_pos, max_dist, aim_origin, aim_dir)
	if not best_entry.is_empty():
		toggle_entry(best_entry, viewer_world_pos)
	return best_entry


static func set_all_open(rig: Dictionary, open_target: float, instant := false) -> int:
	if rig.is_empty():
		return 0
	var tgt := clampf(open_target, 0.0, 1.0)
	rig["open_all"] = tgt > 0.5
	var doors_arr: Array = rig.get("doors", [])
	var act_arr: Array = rig.get("active", []) if rig.get("active") is Array else []
	if instant:
		act_arr.clear()
	for e_v: Variant in doors_arr:
		var ent := e_v as Dictionary
		if tgt > 0.5 and is_locked(ent):
			continue
		ent["target"] = tgt
		if instant:
			ent["open"] = tgt
			ent["_in_active"] = false
			_pose_entry(ent)
		elif not bool(ent.get("_in_active", false)):
			ent["_in_active"] = true
			act_arr.append(ent)
	return doors_arr.size()


static func is_locked(entry: Dictionary) -> bool:
	var rec: Dictionary = entry.get("rec", {}) if entry.get("rec") is Dictionary else {}
	return bool(rec.get("locked", false))


## Lock or unlock a door (a quest, a key, an NPC's house at night). Locking shuts it: it swings to, and toggle_entry and
## set_all_open leave it shut until it is unlocked. Returns the door's lock as it now stands.
static func set_locked(entry: Dictionary, on: bool) -> bool:
	if entry.is_empty() or not (entry.get("rec") is Dictionary):
		return false
	var rec: Dictionary = entry["rec"]
	rec["locked"] = on
	if on:
		entry["target"] = 0.0
		if not bool(entry.get("_in_active", false)) and entry.get("active_list") is Array:
			entry["_in_active"] = true
			(entry["active_list"] as Array).append(entry)
	return on


static func tick(rig: Dictionary, dt: float) -> int:
	if rig.is_empty():
		return 0
	if rig.get("active") is Array:
		var act: Array = rig["active"]
		if act.is_empty():
			return 0
		var moving := 0
		var step := clampf(dt * OPEN_SPEED, 0.0, 1.0)
		for idx in range(act.size() - 1, -1, -1):
			var ent := act[idx] as Dictionary
			var cur := float(ent.get("open", 0.0))
			var tgt := float(ent.get("target", 0.0))
			if absf(tgt - cur) > 1e-4:
				if absf(tgt - cur) <= step:
					cur = tgt
				else:
					cur += step if tgt > cur else -step
				_cross(rig, ent, float(ent.get("open", 0.0)), cur)
				ent["open"] = cur
				_pose_entry(ent)
				moving += 1
				if absf(tgt - cur) <= 1e-4:
					ent["_in_active"] = false
					act.remove_at(idx)
			else:
				ent["_in_active"] = false
				act.remove_at(idx)
		return moving
	var moving_fb := 0
	var step_fb := clampf(dt * OPEN_SPEED, 0.0, 1.0)
	var doors_arr: Array = rig.get("doors", [])
	for e_v: Variant in doors_arr:
		var ent2 := e_v as Dictionary
		var cur2 := float(ent2.get("open", 0.0))
		var tgt2 := float(ent2.get("target", 0.0))
		if absf(tgt2 - cur2) > 1e-4:
			var was2 := cur2
			cur2 = tgt2 if absf(tgt2 - cur2) <= step_fb else (cur2 + (step_fb if tgt2 > cur2 else -step_fb))
			_cross(rig, ent2, was2, cur2)
			ent2["open"] = cur2
			_pose_entry(ent2)
			moving_fb += 1
	return moving_fb


## the audio events (the audio design's vocabulary): `door.opened` as a door leaves shut, `door.closed` as it comes to
## shut; sent to rig["on_event"], a Callable(name: String, door_id: String, at: Vector3), when a host sets one (off else)
const SHUT := 0.001


static func _cross(rig: Dictionary, ent: Dictionary, was: float, now: float) -> void:
	var cb: Variant = rig.get("on_event")
	if not (cb is Callable) or not (cb as Callable).is_valid():
		return
	var ev := ""
	if was <= SHUT and now > SHUT:
		ev = "door.opened"
	elif was > SHUT and now <= SHUT:
		ev = "door.closed"
	if ev == "":
		return
	# (the doorway's place in the world, as the record has it)
	var a: Array = (ent.get("rec", {}) as Dictionary).get("at", [0.0, 0.0, 0.0])
	var at := Vector3(float(a[0]), float(a[1]), float(a[2]))
	(cb as Callable).call(ev, String(ent.get("id", "")), at)


static func count_open(rig: Dictionary) -> int:
	if rig.is_empty():
		return 0
	var n := 0
	for e_v: Variant in (rig.get("doors", []) as Array):
		var ent := e_v as Dictionary
		if float(ent.get("target", ent.get("open", 0.0))) > 0.5:
			n += 1
	return n
