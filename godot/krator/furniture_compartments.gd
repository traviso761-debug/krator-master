class_name KratorFurnitureCompartments
extends Node
## Multi-compartment articulated furniture & chest controller (`[E]` interact + inventory sync).
##
## Discovers individually operable compartments (`Slide_Drawer*`, `Pivot_Lid*`, `Pivot_DoorL*`,
## `Pivot_DoorR*`, `Pivot_DropFront*`) on articulated furniture GLBs (and upgrades legacy single-mesh
## chests with an articulated hinged lid cap when registered via `attach_chest_store`).
##
## Each compartment owns:
##   - Its own independent `KInventory` (so top drawer, bottom drawer, left door, right door, and
##     writing lid each hold separate items).
##   - Its own world-space AABB for individual raycast/aim targeting (looking at or walking up to a
##     specific drawer/door/lid targets that compartment alone).
##   - Smooth spring-eased opening/closing animation synced automatically with `InventoryWindow`:
##       * `drawer`     -> slides out along local `+Z` (`+0.26..0.38 m`)
##       * `lid`        -> hinges open upward around local `-X` (`-89 deg`)
##       * `door_left`  -> swings open around local `-Y` (`-102 deg`)
##       * `door_right` -> swings open around local `+Y` (`+102 deg`)
##       * `drop_front` -> hinges forward around local `+X` (`+86 deg`)

const KInventory := preload("res://krator/items/kinventory.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")

signal compartment_opened(comp: Dictionary, actor: Node3D)
signal compartment_closed(comp: Dictionary)

const OPEN_SPEED := 7.2
const LID_OPEN_RAD := -1.55          # ~-89 deg upward around rear +X hinge axis
const DOOR_OPEN_RAD := 1.78          # ~102 deg swing
const DROP_OPEN_RAD := 1.50          # ~86 deg forward writing leaf

var compartments: Dictionary = {}    # comp_id -> Dictionary
var pieces: Dictionary = {}          # piece_id -> {root, label, comp_ids}
var _active_id: String = ""          # currently inspected compartment id
var _seq: int = 0


func _next_id(prefix: String) -> String:
	_seq += 1
	return "%s_%d" % [prefix, _seq]


static func _classify_node(n: Node3D) -> Dictionary:
	var nm := n.name
	var low := nm.to_lower()
	if low.begins_with("slide_drawer") or low.contains("drawer"):
		var pretty := _pretty_compartment_name(nm, "Drawer")
		return {"kind": "drawer", "name": pretty, "places": 10}
	if low.begins_with("pivot_lid") or low.ends_with("_lid") or low == "lid":
		var pretty := _pretty_compartment_name(nm, "Lid")
		return {"kind": "lid", "name": pretty, "places": 16}
	if low.begins_with("pivot_doorl") or low.contains("door_l") or low.contains("doorl"):
		return {"kind": "door_left", "name": "Left Door", "places": 16}
	if low.begins_with("pivot_doorr") or low.contains("door_r") or low.contains("doorr"):
		return {"kind": "door_right", "name": "Right Door", "places": 16}
	if low.begins_with("pivot_dropfront") or low.contains("drop_front") or low.contains("dropfront"):
		return {"kind": "drop_front", "name": "Drop-Front Desk", "places": 12}
	return {}


static func _pretty_compartment_name(node_name: String, fallback: String) -> String:
	var low := node_name.to_lower()
	if low.contains("top") or low.contains("upper"):
		return "Top " + fallback
	if low.contains("mid") or low.contains("center") or low.contains("middle"):
		return "Middle " + fallback
	if low.contains("bot") or low.contains("lower"):
		return "Bottom " + fallback
	if low.contains("left"):
		return "Left " + fallback
	if low.contains("right"):
		return "Right " + fallback
	return fallback


static func _local_bounds_of(node: Node3D) -> AABB:
	var bb := KItemThumbs.bounds(node)
	if bb.size.length() < 0.01:
		return AABB(Vector3(-0.22, -0.08, -0.22), Vector3(0.44, 0.16, 0.44))
	return bb


## Discover and register every articulated compartment on a multi-node furniture root.
## Returns an Array of compartment IDs in deterministic top-to-bottom / left-to-right order.
func register_furniture(root: Node3D, piece_label: String, default_places: int = 0) -> Array:
	var piece_id := _next_id("furn")
	var found: Array = []
	_walk_nodes(root, found)
	var ids: Array = []
	for item_v: Variant in found:
		var rec: Dictionary = item_v
		var n: Node3D = rec["node"]
		var info: Dictionary = rec["info"]
		var cid := _next_id("comp")
		var bb := _local_bounds_of(n)
		var kind := str(info["kind"])
		var places := default_places if default_places > 0 else int(info.get("places", 12))
		var inv := KInventory.new(0.0)
		inv.body.resize(places)
		var slide_m := clampf(bb.size.z * 0.68, 0.24, 0.40) if kind == "drawer" else 0.0
		var comp_title := "%s — %s" % [str(info["name"]), piece_label]
		compartments[cid] = {
			"id": cid,
			"piece_id": piece_id,
			"piece_label": piece_label,
			"part_name": str(info["name"]),
			"label": comp_title,
			"kind": kind,
			"root": root,
			"node": n,
			"rest_pos": n.position,
			"rest_rot": n.rotation,
			"local_bb": bb,
			"slide_m": slide_m,
			"inv": inv,
			"open": 0.0,
			"target": 0.0,
			"thing_id": "",
		}
		ids.append(cid)
	pieces[piece_id] = {"id": piece_id, "root": root, "label": piece_label, "comp_ids": ids}
	return ids


func _walk_nodes(cur: Node, out: Array) -> void:
	for ch in cur.get_children():
		if ch is Node3D:
			var n3 := ch as Node3D
			var info := _classify_node(n3)
			if not info.is_empty():
				out.append({"node": n3, "info": info})
			else:
				_walk_nodes(n3, out)


## Attach an existing `KParty` chest/store (`thing_dict`) so opening its inventory hinges its lid open
## and closing its inventory smoothly shuts the lid. If the chest GLB has no `Pivot_Lid` node, synthesizes
## a matching bevelled hardwood/iron hinged lid flap seated flush on top of the chest.
func attach_party_store(thing_id: String, thing: Dictionary) -> String:
	var root: Node3D = thing.get("node") as Node3D
	if root == null or not is_instance_valid(root):
		return ""
	var existing: Array = []
	_walk_nodes(root, existing)
	var lid_node: Node3D = null
	var kind := "lid"
	var part_name := "Lid"
	if not existing.is_empty():
		var first: Dictionary = existing[0]
		lid_node = first["node"] as Node3D
		kind = str((first["info"] as Dictionary).get("kind", "lid"))
		part_name = str((first["info"] as Dictionary).get("name", "Lid"))
	else:
		# Synthesize a grounded hinged lid cap aligned to the chest's top rear edge (-Z)
		var bb := _local_bounds_of(root)
		var pivot := Node3D.new()
		pivot.name = "Pivot_Lid"
		pivot.position = Vector3(bb.get_center().x, bb.end.y - 0.012, bb.position.z + 0.02)
		var mi := MeshInstance3D.new()
		mi.name = "Mesh_SynthLid"
		var bm := BoxMesh.new()
		var lw := maxf(bb.size.x * 0.96, 0.28)
		var ld := maxf(bb.size.z * 0.96, 0.22)
		bm.size = Vector3(lw, 0.036, ld)
		mi.mesh = bm
		mi.position = Vector3(0.0, 0.018, ld * 0.5 - 0.01)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.28, 0.19, 0.12)
		mat.roughness = 0.62
		mat.metallic = 0.08
		mi.material_override = mat
		pivot.add_child(mi)
		root.add_child(pivot)
		lid_node = pivot

	var cid := _next_id("store_comp")
	var bb2 := _local_bounds_of(lid_node)
	var lbl := str(thing.get("label", "Chest"))
	compartments[cid] = {
		"id": cid,
		"piece_id": thing_id,
		"piece_label": lbl,
		"part_name": part_name,
		"label": lbl,
		"kind": kind,
		"root": root,
		"node": lid_node,
		"rest_pos": lid_node.position,
		"rest_rot": lid_node.rotation,
		"local_bb": bb2,
		"slide_m": clampf(bb2.size.z * 0.68, 0.24, 0.40) if kind == "drawer" else 0.0,
		"inv": thing.get("inv"),
		"open": 0.0,
		"target": 0.0,
		"thing_id": thing_id,
	}
	thing["comp_id"] = cid
	return cid


## World-space center of a compartment's interactive front face (for proximity & ray targeting).
func compartment_world_center(cid: String) -> Vector3:
	if not compartments.has(cid):
		return Vector3.ZERO
	var c: Dictionary = compartments[cid]
	var n: Node3D = c["node"] as Node3D
	if n == null or not is_instance_valid(n):
		return Vector3.ZERO
	var bb: AABB = c["local_bb"]
	return n.to_global(bb.get_center())


## World-space AABB of a compartment (approximated from its 8 corners in world space).
func compartment_world_aabb(cid: String) -> AABB:
	if not compartments.has(cid):
		return AABB()
	var c: Dictionary = compartments[cid]
	var n: Node3D = c["node"] as Node3D
	if n == null or not is_instance_valid(n):
		return AABB()
	var bb: AABB = c["local_bb"]
	var p0 := n.to_global(bb.position)
	var out := AABB(p0, Vector3.ZERO)
	for ix in [0.0, 1.0]:
		for iy in [0.0, 1.0]:
			for iz in [0.0, 1.0]:
				var corner := bb.position + Vector3(bb.size.x * ix, bb.size.y * iy, bb.size.z * iz)
				out = out.expand(n.to_global(corner))
	return out.grow(0.035)


## Find the best individual compartment targeted by a camera/head ray (if provided) or nearest to `actor_pos`.
func find_target(actor_pos: Vector3, ray_origin: Vector3 = Vector3.ZERO, ray_dir: Vector3 = Vector3.ZERO, max_dist: float = 2.65) -> Dictionary:
	var has_ray := ray_dir.length() > 0.1
	var rd := ray_dir.normalized() if has_ray else Vector3.ZERO
	var best_id := ""
	var best_score := 1e9

	# Pass 1: Direct ray-AABB hit within reach (pinpoints exact top vs bottom drawer or left vs right door!)
	if has_ray:
		for cid_v: Variant in compartments.keys():
			var cid := str(cid_v)
			var ctr := compartment_world_center(cid)
			var dist_actor := Vector2(ctr.x - actor_pos.x, ctr.z - actor_pos.z).length()
			if dist_actor > max_dist:
				continue
			var wbb := compartment_world_aabb(cid)
			var hit: Variant = wbb.intersects_ray(ray_origin, rd)
			if hit != null:
				var hit_d := ray_origin.distance_to(hit as Vector3)
				if hit_d < best_score:
					best_score = hit_d
					best_id = cid
		if best_id != "":
			return compartments[best_id] as Dictionary

	# Pass 2: Closest compartment weighted by look direction (if any) + vertical/horizontal proximity
	for cid_v: Variant in compartments.keys():
		var cid := str(cid_v)
		var ctr := compartment_world_center(cid)
		var d_xz := Vector2(ctr.x - actor_pos.x, ctr.z - actor_pos.z).length()
		if d_xz > max_dist:
			continue
		var score := d_xz
		if has_ray:
			var to_c := ctr - ray_origin
			var proj := to_c.dot(rd)
			if proj < -0.15:
				continue
			var perp := (to_c - rd * proj).length()
			score = perp * 2.4 + d_xz * 0.35
		if score < best_score:
			best_score = score
			best_id = cid
	return (compartments[best_id] as Dictionary) if best_id != "" else {}


func prompt_for(comp: Dictionary) -> String:
	if comp.is_empty():
		return ""
	var is_open := float(comp.get("target", 0.0)) > 0.5
	var verb := "Close" if is_open else "Open"
	var part := str(comp.get("part_name", ""))
	var piece := str(comp.get("piece_label", ""))
	if part != "" and piece != "" and part != piece:
		return "[E] %s %s (%s)" % [verb, part, piece]
	return "[E] %s %s" % [verb, str(comp.get("label", "Container"))]


func open_compartment(cid: String, actor: Node3D = null) -> Dictionary:
	if not compartments.has(cid):
		return {}
	# Close previously inspected compartment cleanly if switching to a different one
	if _active_id != "" and _active_id != cid and compartments.has(_active_id):
		close_compartment(_active_id)
	var c: Dictionary = compartments[cid]
	c["target"] = 1.0
	_active_id = cid
	compartment_opened.emit(c, actor)
	return c


func close_compartment(cid: String = "") -> bool:
	var tid := cid if cid != "" else _active_id
	if tid == "" or not compartments.has(tid):
		return false
	var c: Dictionary = compartments[tid]
	var was_open := float(c.get("target", 0.0)) > 0.5 or _active_id == tid
	c["target"] = 0.0
	if _active_id == tid:
		_active_id = ""
	if was_open:
		compartment_closed.emit(c)
	return was_open


## Open or close the compartment attached to a `KParty` store thing dict (called on `store_opened` / `store_closed`).
func sync_party_store(thing: Dictionary, is_open: bool, actor: Node3D = null) -> void:
	var cid := str(thing.get("comp_id", ""))
	if cid == "" or not compartments.has(cid):
		return
	if is_open:
		open_compartment(cid, actor)
	else:
		close_compartment(cid)


## Primary `[E]` key handler:
##   - If a compartment is already open for inspection AND player aims at that same compartment (or nowhere else), closes it.
##   - If aiming at / near another compartment, switches open to that compartment immediately!
##   - Returns `{handled: bool, opened: bool, comp: Dictionary}`.
func interact_e(actor_pos: Vector3, actor: Node3D = null, ray_origin: Vector3 = Vector3.ZERO, ray_dir: Vector3 = Vector3.ZERO, max_dist: float = 2.65) -> Dictionary:
	var tgt := find_target(actor_pos, ray_origin, ray_dir, max_dist)
	if not tgt.is_empty():
		var cid := str(tgt["id"])
		if _active_id == cid and float(tgt.get("target", 0.0)) > 0.5:
			close_compartment(cid)
			return {"handled": true, "opened": false, "comp": tgt}
		open_compartment(cid, actor)
		return {"handled": true, "opened": true, "comp": tgt}
	if _active_id != "":
		var prev: Dictionary = compartments.get(_active_id, {})
		close_compartment(_active_id)
		return {"handled": true, "opened": false, "comp": prev}
	return {"handled": false, "opened": false, "comp": {}}


func active_compartment() -> Dictionary:
	return (compartments[_active_id] as Dictionary) if (_active_id != "" and compartments.has(_active_id)) else {}


func _apply_pose(c: Dictionary) -> void:
	var n: Node3D = c["node"] as Node3D
	if n == null or not is_instance_valid(n):
		return
	var u := clampf(float(c["open"]), 0.0, 1.0)
	# Smooth cubic ease-out for natural wooden drawer glide & brass hinge swing
	var e := 1.0 - pow(1.0 - u, 3.0)
	var rest_p: Vector3 = c["rest_pos"]
	var rest_r: Vector3 = c["rest_rot"]
	match str(c["kind"]):
		"drawer":
			n.position = rest_p + Vector3(0.0, 0.0, float(c["slide_m"]) * e)
			n.rotation = rest_r
		"lid":
			n.position = rest_p
			n.rotation = rest_r + Vector3(LID_OPEN_RAD * e, 0.0, 0.0)
		"door_left":
			n.position = rest_p
			n.rotation = rest_r + Vector3(0.0, -DOOR_OPEN_RAD * e, 0.0)
		"door_right":
			n.position = rest_p
			n.rotation = rest_r + Vector3(0.0, DOOR_OPEN_RAD * e, 0.0)
		"drop_front":
			n.position = rest_p
			n.rotation = rest_r + Vector3(DROP_OPEN_RAD * e, 0.0, 0.0)


func step(dt: float) -> void:
	var step_u := clampf(dt * OPEN_SPEED, 0.0, 1.0)
	for cid_v: Variant in compartments.keys():
		var c: Dictionary = compartments[cid_v]
		var cur := float(c["open"])
		var tgt := float(c["target"])
		if absf(cur - tgt) > 0.0005:
			cur = move_toward(cur, tgt, step_u)
			c["open"] = cur
			_apply_pose(c)


func _process(dt: float) -> void:
	step(dt)
