# KLodgedProjectiles: Shared Krator-wide lifecycle manager for projectiles lodged in targets
# or embedded in world surfaces (`res://krator/combat/klodged_projectiles.gd`).
#
# Applies uniformly to harpoons, arrows, javelins, bolts, darts, throwing knives, and spears:
#   - Attaches lodged visuals onto the exact struck limb bone via `BoneAttachment3D` (when a
#     `Skeleton3D` exists) or locally onto non-skeletal `Node3D`s so they move with the target.
#   - Automatically extracts & frees lodged projectiles when the target is healed (explicit
#     `on_healed(...)` from Tend/medkit/rest OR automatic limb-HP / `KCombatWounds` detection
#     inside `tick(...)`).
#   - Automatically despawns & frees both target-lodged and world-lodged projectiles after
#     1/2 an in-game day (`12.0` game hours = `KGamePace.DAY_REAL_MIN * 30.0` real seconds,
#     i.e. `2160.0 s` at canonical `72 min/day`) to keep scenes clutter-free.
class_name KLodgedProjectiles
extends RefCounted

const HALF_DAY_GAME_HOURS := 12.0
const KINDS := ["harpoon", "arrow", "javelin", "bolt", "dart", "throwing_knife", "spear"]
const MAX_PER_TARGET := 8
const MAX_WORLD := 24

# Default tip offset along local +Z when `proj_node` does not carry `proj_tip_z` metadata
const DEFAULT_TIP_Z_BY_KIND := {
	"harpoon": 0.50,
	"arrow": 0.38,
	"javelin": 0.80,
	"bolt": 0.25,
	"dart": 0.16,
	"throwing_knife": 0.18,
	"spear": 0.90,
}

# Bone lookup priority per 7-limb zone (MPFB2 Humanoid -> generic/MakeHuman -> Stalker/Mech)
const IMPALE_BONE_CANDIDATES := {
	"chest": ["Spine2", "Spine1", "spine03", "spine02", "UpperChest", "Chest", "chest", "torso", "Torso"],
	"stomach": ["Spine", "Spine1", "Hips", "spine01", "pelvis", "Pelvis", "body"],
	"head": ["Head", "head", "Neck", "neck"],
	"left_arm": ["LeftArm", "LeftForeArm", "LeftShoulder", "upperarm_L", "arm_l_sh", "arm_l_el"],
	"right_arm": ["RightArm", "RightForeArm", "RightShoulder", "upperarm_R", "arm_r_sh", "arm_r_el"],
	"left_leg": ["LeftUpLeg", "LeftLeg", "LeftDigiThigh", "thigh_L", "leg_l_hip", "leg_l_knee"],
	"right_leg": ["RightUpLeg", "RightLeg", "RightDigiThigh", "thigh_R", "leg_r_hip", "leg_r_knee"],
}

static var _target_entries: Array[Dictionary] = []
static var _world_entries: Array[Dictionary] = []
static var _seq: int = 0


## Canonical real/world seconds equal to 1/2 an in-game day (12.0 game hours).
## At canonical KGamePace.DAY_REAL_MIN = 72.0 min/day -> 2160.0 s.
static func half_day_real_seconds() -> float:
	return KGamePace.DAY_REAL_MIN * 30.0


static func _world_xform(n: Node3D) -> Transform3D:
	if n == null:
		return Transform3D.IDENTITY
	if n.is_inside_tree():
		return n.global_transform
	var acc := n.transform
	var cur := n.get_parent()
	while cur != null and cur is Node3D:
		acc = (cur as Node3D).transform * acc
		cur = cur.get_parent()
	return acc


static func _basis_along_z(dir: Vector3) -> Basis:
	var z := dir.normalized()
	if z.length_squared() < 1e-6:
		z = Vector3(0.0, 0.0, 1.0)
	var up_ref := Vector3.UP if absf(z.dot(Vector3.UP)) < 0.96 else Vector3.RIGHT
	var x := up_ref.cross(z).normalized()
	var y := z.cross(x).normalized()
	return Basis(x, y, z)


static func _find_target_skeleton(target_node: Node3D) -> Skeleton3D:
	if target_node == null or not is_instance_valid(target_node):
		return null
	if target_node is Skeleton3D:
		return target_node as Skeleton3D
	if target_node is KCharFigure and (target_node as KCharFigure).skeleton != null:
		return (target_node as KCharFigure).skeleton
	if target_node is KFightBody:
		var fb := target_node as KFightBody
		if fb.fig != null and fb.fig.skeleton != null:
			return fb.fig.skeleton
	if target_node is KCombatStalker and (target_node as KCombatStalker).skeleton != null:
		return (target_node as KCombatStalker).skeleton
	if target_node is KMechBody:
		var mb := target_node as KMechBody
		if mb.mech != null and mb.mech.skeleton != null:
			return mb.mech.skeleton
	var found := target_node.find_children("*", "Skeleton3D", true, false)
	if not found.is_empty():
		return found[0] as Skeleton3D
	return null


static func _find_bone_for_zone(skel: Skeleton3D, hit_zone: String) -> int:
	if skel == null or skel.get_bone_count() <= 0:
		return -1
	var cands: Array = IMPALE_BONE_CANDIDATES.get(hit_zone, IMPALE_BONE_CANDIDATES["chest"])
	for bn in cands:
		var idx := skel.find_bone(String(bn))
		if idx >= 0:
			return idx
	for bn in IMPALE_BONE_CANDIDATES["chest"]:
		var idx := skel.find_bone(String(bn))
		if idx >= 0:
			return idx
	return 0


static func _hide_flight_trail(proj_node: Node3D) -> void:
	if proj_node == null or not is_instance_valid(proj_node):
		return
	var trail := proj_node.find_child("FlightTrail", true, false) as Node3D
	if trail != null:
		trail.visible = false


static func _resolve_tip_z(proj_node: Node3D, kind: String) -> float:
	if proj_node != null and proj_node.has_meta("proj_tip_z"):
		return float(proj_node.get_meta("proj_tip_z"))
	return float(DEFAULT_TIP_Z_BY_KIND.get(kind, 0.50))


static func _free_entry(e: Dictionary) -> void:
	var att: Node = e.get("bone_attach", null) as Node
	var node: Node = e.get("node", null) as Node
	if att != null and is_instance_valid(att):
		if att.get_parent() != null:
			att.get_parent().remove_child(att)
		att.free()
	if node != null and is_instance_valid(node):
		if node.get_parent() != null:
			node.get_parent().remove_child(node)
		node.free()


static func _sync_target_meta(target_node: Node3D) -> void:
	if target_node == null or not is_instance_valid(target_node):
		return
	var all_nodes: Array = []
	var harpoons: Array = []
	for e in _target_entries:
		if e.get("target_node") == target_node:
			var n: Node3D = e.get("node", null) as Node3D
			if n != null and is_instance_valid(n):
				all_nodes.append(n)
				if String(e.get("kind", "")) == "harpoon":
					harpoons.append(n)
	target_node.set_meta("stuck_projectiles", all_nodes)
	target_node.set_meta("stuck_harpoons", harpoons)


static func _is_expired(e: Dictionary, clock_s: float, game_hours: float) -> bool:
	var s_gh := float(e.get("spawn_game_hours", NAN))
	if not is_nan(game_hours) and not is_nan(s_gh):
		if (game_hours - s_gh) >= HALF_DAY_GAME_HOURS - 1e-6:
			return true
	var s_clk := float(e.get("spawn_clock_s", 0.0))
	if (clock_s - s_clk) >= half_day_real_seconds() - 1e-6:
		return true
	return false


## Attach a struck projectile (`harpoon`, `arrow`, `javelin`, `bolt`, etc.) persistently onto
## `target_node`'s limb bone (`BoneAttachment3D` if `Skeleton3D` exists) or local transform.
static func attach_to_target(
	proj_node: Node3D,
	kind: String,
	target_node: Node3D,
	target_stats: KCombatStats,
	hit_zone: String,
	world_pos: Vector3,
	flight_dir: Vector3,
	bury_m: float = 0.24,
	clock_s: float = 0.0,
	game_hours: float = NAN
) -> Dictionary:
	if proj_node == null or not is_instance_valid(proj_node) or target_node == null or not is_instance_valid(target_node):
		return {}
	_hide_flight_trail(proj_node)

	_seq += 1
	var clean_kind := kind.strip_edges().to_lower()
	if clean_kind == "":
		clean_kind = "harpoon"
	var zone := hit_zone if hit_zone != "" else "chest"

	var dir := flight_dir.normalized() if flight_dir.length_squared() > 1e-6 else Vector3(0.0, 0.0, 1.0)
	var tip_z := _resolve_tip_z(proj_node, clean_kind)
	var tip_world := world_pos + dir * bury_m
	var lodged_origin := tip_world - dir * tip_z
	var lodged_world_xf := Transform3D(_basis_along_z(dir), lodged_origin)

	if proj_node.get_parent() != null:
		proj_node.get_parent().remove_child(proj_node)

	proj_node.name = "Lodged_%s_%s_%d" % [clean_kind.capitalize(), zone, _seq]
	var skel := _find_target_skeleton(target_node)
	var bone_idx := _find_bone_for_zone(skel, zone) if skel != null else -1
	var bone_attach: BoneAttachment3D = null
	var attached_bone_name := ""

	if skel != null and bone_idx >= 0:
		bone_attach = BoneAttachment3D.new()
		bone_attach.name = "LodgedAttach_%s_%s_%d" % [clean_kind, zone, _seq]
		skel.add_child(bone_attach)
		bone_attach.bone_idx = bone_idx
		attached_bone_name = skel.get_bone_name(bone_idx)
		bone_attach.bone_name = attached_bone_name

		var bone_pose := skel.get_bone_global_pose(bone_idx)
		# Sync attachment transform immediately so world coordinates are exact on the same frame
		bone_attach.transform = bone_pose
		var bone_world_xf := _world_xform(skel) * bone_pose
		proj_node.transform = bone_world_xf.affine_inverse() * lodged_world_xf
		bone_attach.add_child(proj_node)
	else:
		var tgt_xf := _world_xform(target_node)
		proj_node.transform = tgt_xf.affine_inverse() * lodged_world_xf
		target_node.add_child(proj_node)

	proj_node.set_meta("impale_kind", clean_kind)
	proj_node.set_meta("impale_zone", zone)
	proj_node.set_meta("impale_bone", attached_bone_name)
	proj_node.set_meta("impale_depth_m", bury_m)
	proj_node.set_meta("impale_attachment", bone_attach)
	if skel != null:
		proj_node.set_meta("impale_skeleton", skel)

	# Enforce MAX_PER_TARGET = 8 per target (evicting oldest cleanly)
	var target_indices: Array[int] = []
	for idx in range(_target_entries.size()):
		if _target_entries[idx].get("target_node") == target_node:
			target_indices.append(idx)
	while target_indices.size() >= MAX_PER_TARGET:
		var drop_idx: int = int(target_indices.pop_front())
		var old_e: Dictionary = _target_entries[drop_idx]
		_free_entry(old_e)
		_target_entries.remove_at(drop_idx)
		for k in range(target_indices.size()):
			target_indices[k] -= 1

	var snap_hp := target_stats.get_limb_hp(zone) if target_stats != null else NAN
	var snap_untreated := KCombatWounds.open_untreated(target_stats) if target_stats != null else 0

	var entry := {
		"id": _seq,
		"node": proj_node,
		"bone_attach": bone_attach,
		"bone_name": attached_bone_name,
		"kind": clean_kind,
		"target_node": target_node,
		"target_stats": target_stats,
		"hit_zone": zone,
		"spawn_clock_s": clock_s,
		"spawn_game_hours": game_hours,
		"snap_hp": snap_hp,
		"snap_untreated": snap_untreated,
	}
	_target_entries.append(entry)
	_sync_target_meta(target_node)
	return entry


## Embed a missed projectile (`harpoon`, `arrow`, `javelin`, `bolt`, etc.) in world terrain or masonry
## with automatic 1/2 in-game day clutter despawn and MAX_WORLD = 24 cap.
static func attach_to_world(
	proj_node: Node3D,
	kind: String,
	parent: Node3D,
	world_pos: Vector3,
	flight_dir: Vector3,
	bury_m: float = 0.18,
	clock_s: float = 0.0,
	game_hours: float = NAN
) -> Dictionary:
	if proj_node == null or not is_instance_valid(proj_node):
		return {}
	_hide_flight_trail(proj_node)

	_seq += 1
	var clean_kind := kind.strip_edges().to_lower()
	if clean_kind == "":
		clean_kind = "harpoon"

	var dir := flight_dir.normalized() if flight_dir.length_squared() > 1e-6 else Vector3(0.0, -0.35, 0.94).normalized()
	var tip_z := _resolve_tip_z(proj_node, clean_kind)
	var tip_world := world_pos + dir * bury_m
	var lodged_origin := tip_world - dir * tip_z
	var lodged_world_xf := Transform3D(_basis_along_z(dir), lodged_origin)

	if parent != null and is_instance_valid(parent) and proj_node.get_parent() != parent:
		if proj_node.get_parent() != null:
			proj_node.get_parent().remove_child(proj_node)
		parent.add_child(proj_node)

	var par := proj_node.get_parent() as Node3D
	if proj_node.is_inside_tree():
		proj_node.global_transform = lodged_world_xf
	elif par != null:
		proj_node.transform = _world_xform(par).affine_inverse() * lodged_world_xf
	else:
		proj_node.transform = lodged_world_xf

	proj_node.name = "WorldLodged_%s_%d" % [clean_kind.capitalize(), _seq]
	proj_node.set_meta("impale_kind", clean_kind)
	proj_node.set_meta("impale_depth_m", bury_m)

	# Prune dead world entries & enforce MAX_WORLD = 24
	for i in range(_world_entries.size() - 1, -1, -1):
		var wn: Node = _world_entries[i].get("node", null) as Node
		if wn == null or not is_instance_valid(wn):
			_world_entries.remove_at(i)
	while _world_entries.size() >= MAX_WORLD:
		var oldest: Dictionary = _world_entries.pop_front()
		_free_entry(oldest)

	var entry := {
		"id": _seq,
		"node": proj_node,
		"bone_attach": null,
		"kind": clean_kind,
		"parent": par,
		"pos": world_pos,
		"dir": dir,
		"spawn_clock_s": clock_s,
		"spawn_game_hours": game_hours,
	}
	_world_entries.append(entry)
	return entry


## Immediately extract & free all lodged projectiles (`harpoon`, `arrow`, `javelin`, etc.) on
## `target_node` (or matching `target_stats`), optionally scoped to a single `limb` when non-empty.
static func on_healed(target_node: Node3D, target_stats: KCombatStats = null, limb: String = "") -> int:
	if target_node == null and target_stats == null:
		return 0
	var removed := 0
	var dirty_targets: Array[Node3D] = []
	for i in range(_target_entries.size() - 1, -1, -1):
		var e: Dictionary = _target_entries[i]
		var enode: Node3D = e.get("target_node", null) as Node3D
		var estats: KCombatStats = e.get("target_stats", null) as KCombatStats
		var match_node := (target_node != null and enode == target_node)
		var match_stats := (target_stats != null and estats == target_stats)
		if not (match_node or match_stats):
			continue
		if limb != "" and String(e.get("hit_zone", "")) != limb:
			continue
		_free_entry(e)
		_target_entries.remove_at(i)
		removed += 1
		if enode != null and is_instance_valid(enode) and not dirty_targets.has(enode):
			dirty_targets.append(enode)
	for tn in dirty_targets:
		_sync_target_meta(tn)
	if target_node != null and is_instance_valid(target_node) and not dirty_targets.has(target_node):
		_sync_target_meta(target_node)
	return removed


## Tick lodged-projectile cleanup:
##  1. Frees orphaned entries whose target node was freed.
##  2. Automatically detects healing (struck limb HP increased > +0.5 OR open untreated wounds fell)
##     and extracts all lodged projectiles from that healed target.
##  3. Automatically despawns both target-lodged and world-lodged projectiles after 1/2 an in-game day
##     (`HALF_DAY_GAME_HOURS = 12.0` game hours / `half_day_real_seconds()`).
static func tick(clock_s: float, game_hours: float = NAN) -> int:
	var removed := 0
	var healed_nodes: Array[Node3D] = []
	var healed_stats: Array[KCombatStats] = []
	var dirty_targets: Array[Node3D] = []

	# Pass 1: Detect healing on any target and prune invalid / expired target entries
	for i in range(_target_entries.size() - 1, -1, -1):
		var e: Dictionary = _target_entries[i]
		var pnode: Node = e.get("node", null) as Node
		var tnode: Node3D = e.get("target_node", null) as Node3D
		if pnode == null or not is_instance_valid(pnode) or tnode == null or not is_instance_valid(tnode):
			_free_entry(e)
			_target_entries.remove_at(i)
			removed += 1
			if tnode != null and is_instance_valid(tnode) and not dirty_targets.has(tnode):
				dirty_targets.append(tnode)
			continue

		if _is_expired(e, clock_s, game_hours):
			_free_entry(e)
			_target_entries.remove_at(i)
			removed += 1
			if not dirty_targets.has(tnode):
				dirty_targets.append(tnode)
			continue

		var st: KCombatStats = e.get("target_stats", null) as KCombatStats
		if st != null:
			var zone := String(e.get("hit_zone", "chest"))
			var cur_hp := st.get_limb_hp(zone)
			var snap_hp := float(e.get("snap_hp", NAN))
			var cur_untreated := KCombatWounds.open_untreated(st)
			var snap_untreated := int(e.get("snap_untreated", 0))
			var hp_healed := (not is_nan(snap_hp) and cur_hp > snap_hp + 0.5)
			var wound_dressed := (snap_untreated > 0 and cur_untreated < snap_untreated)
			if hp_healed or wound_dressed:
				if not healed_nodes.has(tnode):
					healed_nodes.append(tnode)
				if not healed_stats.has(st):
					healed_stats.append(st)
			else:
				# Track worsening damage/wounds downward so later healing still triggers removal
				if not is_nan(snap_hp) and cur_hp < snap_hp:
					e["snap_hp"] = cur_hp
				if cur_untreated > snap_untreated:
					e["snap_untreated"] = cur_untreated

	# Pass 2: Extract all lodged projectiles from any automatically detected healed targets
	for hn in healed_nodes:
		removed += on_healed(hn, null)
	for hs in healed_stats:
		removed += on_healed(null, hs)

	for tn in dirty_targets:
		_sync_target_meta(tn)

	# Pass 3: Prune invalid & 1/2-day expired world-lodged projectiles
	for j in range(_world_entries.size() - 1, -1, -1):
		var we: Dictionary = _world_entries[j]
		var wn: Node = we.get("node", null) as Node
		if wn == null or not is_instance_valid(wn):
			_world_entries.remove_at(j)
			removed += 1
			continue
		if _is_expired(we, clock_s, game_hours):
			_free_entry(we)
			_world_entries.remove_at(j)
			removed += 1

	return removed


static func get_for_target(target_node: Node, kind: String = "") -> Array[Node3D]:
	var out: Array[Node3D] = []
	if target_node == null or not is_instance_valid(target_node):
		return out
	var want_kind := kind.strip_edges().to_lower()
	for e in _target_entries:
		if e.get("target_node") == target_node:
			if want_kind != "" and String(e.get("kind", "")) != want_kind:
				continue
			var n: Node3D = e.get("node", null) as Node3D
			if n != null and is_instance_valid(n):
				out.append(n)
	return out


static func get_world_lodged(kind: String = "") -> Array[Node3D]:
	var out: Array[Node3D] = []
	var want_kind := kind.strip_edges().to_lower()
	for e in _world_entries:
		if want_kind != "" and String(e.get("kind", "")) != want_kind:
			continue
		var n: Node3D = e.get("node", null) as Node3D
		if n != null and is_instance_valid(n):
			out.append(n)
	return out


static func target_count(target_node: Node = null, kind: String = "") -> int:
	if target_node != null:
		return get_for_target(target_node, kind).size()
	var want_kind := kind.strip_edges().to_lower()
	var n := 0
	for e in _target_entries:
		var node: Node = e.get("node", null) as Node
		if node != null and is_instance_valid(node):
			if want_kind == "" or String(e.get("kind", "")) == want_kind:
				n += 1
	return n


static func world_count(kind: String = "") -> int:
	return get_world_lodged(kind).size()


static func total_count() -> int:
	return target_count() + world_count()


static func clear_all() -> void:
	var dirty_targets: Array[Node3D] = []
	for e in _target_entries:
		var tn: Node3D = e.get("target_node", null) as Node3D
		if tn != null and is_instance_valid(tn) and not dirty_targets.has(tn):
			dirty_targets.append(tn)
		_free_entry(e)
	_target_entries.clear()
	for tn in dirty_targets:
		_sync_target_meta(tn)
	for we in _world_entries:
		_free_entry(we)
	_world_entries.clear()
