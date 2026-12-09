# Headless checks for the Rift war's tack and carts (settlements/marches/RIFT-WAR-PROPS-SCOPE.md 3.5):
#   godot/tools/build_rift_war_fauna_tack.py  (Slot_Tack_XanaduRiding, Slot_Tack_XanaduCataphract on the horse;
#                                              Slot_Tack_LizWarSledgeDraught and HitchSocket_SledgeTrace on the hexapod)
#   godot/tools/build_rift_war_carts.py       (xw_gun_limber, lzw_war_sledge in rift_war_carts.glb)
# Each tack slot is a skinned mesh bound to its species' skeleton; each cart rests at min_y = 0 with its wheels,
# hitch, sockets and colliders; the presets draw them (the gun limber by a pair on its pole); the manifest and the
# vehicles loader list them.
#   godot --headless --path godot --script res://tests/rift_war_fauna_test.gd
extends SceneTree

const Spawner := preload("res://krator/caravan_spawner.gd")
const LoaderScript := preload("res://krator/vehicles_loader.gd")

var fails := 0


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if not pass_:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


var _frame := 0


## the checks run on the first frame: the root is in the tree then, so global transforms hold
func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 1:
		_run()
		return false
	print("rift_war_fauna_test: %s (%d failures)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails > 0 else 0)
	return true


func _run() -> void:
	var sp := Spawner.make()
	root.add_child(sp)
	_check_tack(sp, "horse", ["Slot_Tack_XanaduRiding", "Slot_Tack_XanaduCataphract"])
	_check_tack(sp, "rift-pack-hexapod", ["Slot_Tack_LizWarSledgeDraught"])
	_check_trace_socket(sp)
	_check_cart(sp, "xw_gun_limber", ["Slot_Draught_Pole"], 2,
		["HitchSocket_PoleTip", "HitchSocket_Shafts", "Socket_DraughtPair_L", "Socket_DraughtPair_R", "Socket_GunPintle", "Pivot_ChestLid"])
	_check_cart(sp, "xw_gun_limber", ["Slot_Draught_Shafts"], 2, ["Socket_DraughtShafts"])
	_check_cart(sp, "lzw_war_sledge", [], 0, ["Pivot_SledgeDrawbar", "HitchSocket", "Socket_RelicMount", "Socket_DriverStand"])
	_check_rigs(sp)
	_check_manifest()
	sp.free()
	Spawner.clear_cache()


func _check_tack(sp: Node, species: String, slots: Array) -> void:
	var spec: Dictionary = Spawner.FAUNA_SPECS[species]
	for slot: String in slots:
		ok("%s lists %s" % [species, slot], (spec["tack_slots"] as Array).has(slot))
		var f: Dictionary = sp.spawn_fauna(species, [slot])
		var r := f.get("root") as Node3D
		if r == null:
			ok("%s spawns with %s" % [species, slot], false)
			continue
		var mi := r.find_child(slot, true, false) as MeshInstance3D
		var skel: Skeleton3D = null
		if mi != null and mi.skin != null:
			skel = mi.get_node_or_null(mi.skeleton) as Skeleton3D
		var bound := 0
		if skel != null:
			for b in mi.skin.get_bind_count():
				var bn := mi.skin.get_bind_name(b)
				if bn != "" and skel.find_bone(bn) >= 0:
					bound += 1
				elif bn == "" and mi.skin.get_bind_bone(b) >= 0 and mi.skin.get_bind_bone(b) < skel.get_bone_count():
					bound += 1
		ok("%s %s is a skinned mesh bound to the species skeleton" % [species, slot],
			mi != null and mi.mesh != null and skel != null and bound == mi.skin.get_bind_count() and bound > 0,
			"binds=%d skeleton=%s" % [bound, str(skel.name) if skel != null else "none"])
		ok("%s %s is shown alone" % [species, slot], mi != null and mi.visible and _others_hidden(r, slot))
		# the mesh deforms: posed in the walk, its skinned bounds move with the body
		r.free()


func _others_hidden(r: Node3D, slot: String) -> bool:
	for n: Node in r.find_children("Slot_*", "Node3D", true, false):
		if n.name != slot and (n as Node3D).visible:
			return false
	return true


func _check_trace_socket(sp: Node) -> void:
	var f: Dictionary = sp.spawn_fauna("rift-pack-hexapod", ["Slot_Tack_LizWarSledgeDraught"])
	var r := f["root"] as Node3D
	var s := r.find_child("HitchSocket_SledgeTrace", true, false) as Node3D
	var ba: BoneAttachment3D = null
	var p := s.get_parent() if s != null else null
	while p != null and p != r:
		if p is BoneAttachment3D:
			ba = p as BoneAttachment3D
			break
		p = p.get_parent()
	ok("hexapod HitchSocket_SledgeTrace rides the Pelvis bone", s != null and ba != null and ba.bone_name == "Pelvis",
		"attachment=%s" % (ba.bone_name if ba != null else "none"))
	r.free()


func _check_cart(sp: Node, key: String, slots: Array, wheels: int, nodes: Array) -> void:
	var t: Dictionary = sp.spawn_trailer(key, slots)
	var r := t.get("root") as Node3D
	if r == null:
		ok("%s spawns" % key, false)
		return
	root.add_child(r)
	var lo := INF
	var raw := 0
	for n: Node in r.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if String(mi.name).to_lower().ends_with("-convcolonly"):
			raw += 1
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var bb := mi.global_transform * mi.get_aabb()
		lo = minf(lo, bb.position.y)
	ok("%s %s rests at min_y = 0" % [key, str(slots)], absf(lo) < 0.002, "min_y=%.4f" % lo)
	ok("%s has %d wheels, a hitch and its colliders" % [key, wheels],
		(t["wheels"] as Array).size() == wheels and t["hitch_node"] != null and int(t["collider_count"]) >= 1 and raw == 0,
		"wheels=%d colliders=%d raw=%d" % [(t["wheels"] as Array).size(), int(t["collider_count"]), raw])
	var missing := PackedStringArray()
	for nm: String in nodes:
		if r.find_child(nm, true, false) == null:
			missing.append(nm)
	ok("%s carries its sockets and pivots" % key, missing.is_empty(), "missing=%s" % str(missing))
	r.free()


func _check_rigs(sp: Node) -> void:
	var track := PackedVector3Array([Vector3(0, 0, -20), Vector3(0, 0, 30), Vector3(20, 0, 60)])
	for pk: String in ["lizardmen_war_sledge", "xanadu_gun_limber", "xanadu_cataphract_horse"]:
		var rig: Dictionary = sp.spawn_hitched_rig(pk)
		ok("preset %s spawns" % pk, not rig.is_empty())
		if rig.is_empty():
			continue
		for k in 120:
			sp.pose_along_polyline(rig, track, 20.0 + k * 0.03, 1.8, 1.0 / 60.0)
		var trl: Dictionary = rig["trailer"]
		if rig.has("beast2"):
			_check_pair(sp, rig, track)
		elif not trl.is_empty():
			var bh := (rig["beast"] as Dictionary)["hitch_socket"] as Node3D
			var th := trl["hitch_node"] as Node3D
			var gap := Vector2(bh.global_position.x - th.global_position.x, bh.global_position.z - th.global_position.z).length()
			ok("preset %s: the trailer's hitch follows the beast's (%s)" % [pk, bh.name], gap < 0.35, "gap=%.3f m" % gap)
		if pk == "lizardmen_war_sledge":
			ok("war sledge draws from the harness's spreader", str(((rig["beast"] as Dictionary)["hitch_socket"] as Node).name) == "HitchSocket_SledgeTrace")
		(rig["container"] as Node).free()
		sp.active_rigs.erase(rig)


## the limber's pole pair (caravan_spawner.gd _hitch_pair): two horses, one on each of the pole's beast-root sockets, the pole's
## tip between them; on the straight each stands on its socket, through the turn they stay abreast and the tip stays between
func _check_pair(sp: Node, rig: Dictionary, track: PackedVector3Array) -> void:
	var trl: Dictionary = rig["trailer"]
	var tr := rig["trailer_root"] as Node3D
	var a := rig["beast_root"] as Node3D
	var b := rig["beast2_root"] as Node3D
	ok("xanadu_gun_limber is drawn by a pair on the pole", b != null and str((trl["hitch_node"] as Node).name) == "HitchSocket_PoleTip"
		and (tr.find_child("Slot_Draught_Pole", true, false) as Node3D).visible and not (tr.find_child("Slot_Draught_Shafts", true, false) as Node3D).visible)
	ok("both pair horses wear the riding tack", _slot_on(a, "Slot_Tack_XanaduRiding") and _slot_on(b, "Slot_Tack_XanaduRiding"))
	# on the straight (the first leg runs +z): settle there, then each horse stands on its socket
	for k in 240:
		sp.pose_along_polyline(rig, track, 10.0 + k * 0.03, 1.8, 1.0 / 60.0)
	var worst := 0.0
	for pr: Array in [[a, "Socket_DraughtPair_L"], [b, "Socket_DraughtPair_R"]]:
		var sock := tr.find_child(str(pr[1]), true, false) as Node3D
		var h := pr[0] as Node3D
		worst = maxf(worst, Vector2(h.global_position.x - sock.global_position.x, h.global_position.z - sock.global_position.z).length())
	ok("on the straight each pair horse stands on its pole socket", worst < 0.15, "worst %.3f m" % worst)
	var sep := Vector2(a.global_position.x - b.global_position.x, a.global_position.z - b.global_position.z).length()
	ok("the pair stands abreast, 1.24 m apart (no overlap: a horse is 0.72 m wide)", absf(sep - 1.24) < 0.02, "%.3f m" % sep)
	# through the bend: the pole's tip stays between the horses' heads' line, the limber behind
	var worst_tip := 0.0
	for k in 600:
		sp.pose_along_polyline(rig, track, 17.2 + k * 0.11, 6.6, 1.0 / 60.0)
		var mid := (a.global_position + b.global_position) * 0.5
		var fwd := a.global_transform.basis.z
		var tip := (trl["hitch_node"] as Node3D).global_position
		var want: Vector3 = mid + a.global_transform.basis * (rig["pair_hitch"] as Vector3)
		worst_tip = maxf(worst_tip, Vector2(tip.x - want.x, tip.z - want.z).length())
		if fwd.dot(Vector3.UP) > 0.5:
			worst_tip = 99.0
	ok("through the bend the pole's tip follows the point between the pair", worst_tip < 0.35, "worst %.3f m" % worst_tip)


func _slot_on(r: Node3D, slot: String) -> bool:
	var n := r.find_child(slot, true, false) as Node3D
	return n != null and n.visible and _others_hidden(r, slot)


func _check_manifest() -> void:
	var mf: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/vehicles/vehicles-manifest.json"))
	var col: Dictionary = (mf.get("collections", {}) as Dictionary).get("rift_war_carts", {})
	var pieces: Dictionary = col.get("pieces", {})
	ok("vehicles-manifest lists rift_war_carts beside carts-sleds",
		str(col.get("glbFile", "")) == "rift_war_carts.glb" and str(col.get("siblingOf", "")) == "carts-sleds"
		and pieces.has("xw_gun_limber") and pieces.has("lzw_war_sledge"))
	var ld := LoaderScript.new("res://data/vehicles")
	for k: String in ["xw_gun_limber", "lzw_war_sledge"]:
		var P: Dictionary = ld.get_proto("rift_war_carts", k, 0)
		ok("vehicles loader draws %s for the inspector" % k, not P.is_empty() and (P.get("surfaces", []) as Array).size() > 0,
			"surfaces=%d" % (P.get("surfaces", []) as Array).size())
